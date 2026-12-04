// =============================================================================
// ChunkedAudioSource: Osound downloads the audio ITSELF, in chunks.
//
// Why? With a plain URL, the native player (ExoPlayer / AVPlayer) contacts
// YouTube's video servers itself, with a single open-ended request
// ("Range: bytes=0-"). YouTube's servers throttle or cut that kind of
// request, and the player then stays loading without ever reporting an
// error: that's the "endless loading".
//
// Here we do what working downloaders do (NewPipe, yt-dlp):
//  - bounded-size Range requests (512 KB), chained;
//  - a max delay per chunk, and 3 retries per chunk;
//  - each step (HTTP status, bytes received) is recorded in the diagnostics;
//  - a blocking error is reported to the handler through [onFatalError],
//    instead of vanishing inside the native player.
//
// The player reads these bytes through just_audio's small local proxy
// (127.0.0.1, allowed in network_security_config.xml).
//
// Disk cache: the bytes received from the start of the file are also
// written to `<id>.m4a.part` ([CacheTarget]). Data already on disk is
// served from there (replay, seeking back, a head prefetched for the next
// track), and once the whole file is there it becomes a cached track:
// the next plays use no network at all.
// =============================================================================

// StreamAudioSource is marked "experimental" by just_audio, but its API has
// been stable for years; it is pinned through pubspec.lock.
// ignore_for_file: experimental_member_use

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:just_audio/just_audio.dart';

import '../core/diagnostics.dart';
import '../core/errors.dart';
import '../core/http.dart';
import '../data/sources/music_source.dart';
import 'audio_quality.dart';
import 'media_signature.dart';

/// Where a source stores what it downloads.
class CacheTarget {
  const CacheTarget({
    required this.part,
    required this.meta,
    required this.complete,
    required this.onComplete,
  });

  /// Bytes received so far, contiguous from the start of the file.
  final File part;

  /// Total size the [part] belongs to (a part from another format is
  /// thrown away).
  final File meta;

  /// Final cached file, once [part] is complete.
  final File complete;

  /// Called once the whole file is on disk.
  final void Function() onComplete;
}

class ChunkedAudioSource extends StreamAudioSource {
  ChunkedAudioSource(
    this.stream, {
    required this.onFatalError,
    this.cache,
    this.downloadWholeTrack = true,
    super.tag,
  });

  /// With a [cache]: download the whole track to disk in one go, at network
  /// speed, as soon as playback starts. The phone's radio then works for a
  /// few seconds and sleeps for the rest of the track, instead of waking up
  /// every minute or two to refill the player's buffer.
  final bool downloadWholeTrack;

  final ResolvedStream stream;

  /// Disk cache of this track (null: network only).
  final CacheTarget? cache;

  /// Called when the download fails for good (403, no more network…).
  /// The handler then stops loading and shows the error.
  final void Function(Object error) onFatalError;

  /// First chunk size. 512 KB ≈ 30 s of audio at 128 kbit/s: arrives fast
  /// for a quick start, small enough not to be throttled.
  static const chunkSize = 512 * 1024;

  /// Following chunks: 1 MB, half as many requests for the rest of the file.
  static const nextChunkSize = 1024 * 1024;

  static const _connectTimeout = Duration(seconds: 10);

  /// Max delay without receiving a single byte during a chunk.
  static const _idleTimeout = Duration(seconds: 15);

  static const _maxRetriesPerChunk = 3;

  /// Shared with the URL checks (core/http.dart): the connection opened to
  /// check the URL is reused for the first chunk.
  static HttpClient get _http => sharedHttpClient;

  int? _length;

  /// Bytes received since creation (read by the handler to know whether the
  /// download is progressing).
  int bytesReceived = 0;

  bool _firstChunkLogged = false;

  String get _contentType {
    final mime = stream.mimeType?.split(';').first.trim();
    if (mime != null && mime.isNotEmpty) return mime;
    return 'audio/mp4';
  }

  Future<int> _totalLength() async {
    if (_length != null) return _length!;
    if (stream.contentLength != null && stream.contentLength! > 0) {
      return _length = stream.contentLength!;
    }
    // Unknown size: read it from Content-Range of a 2-byte request.
    final opened = await _open(0, 1);
    final response = opened.response;
    final int? total;
    if (opened.rangeIgnored) {
      // The whole file is coming: read its size, don't download it here.
      total = response.contentLength > 0 ? response.contentLength : null;
      await response.listen(null).cancel().catchError((_) {});
    } else {
      await response.drain<void>();
      total = int.tryParse(
          (response.headers.value('content-range') ?? '').split('/').last.trim());
    }
    if (total == null || total <= 0) {
      throw const StreamUnavailableException('taille du flux inconnue');
    }
    diag.log('Taille du flux : ${(total / 1024).round()} Ko');
    return _length = total;
  }

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    diag.log('Le lecteur demande les données '
        '(à partir de ${((start ?? 0) / 1024).round()} Ko)');
    try {
      final total = await _totalLength();
      _openCache(total);
      if (downloadWholeTrack) _startFiller(total);
      // The player may probe past the end: clamp both bounds into the file
      // (num.clamp throws if lower > upper).
      final from = (start ?? 0).clamp(0, total);
      final to = (end ?? total).clamp(from, total); // exclusive
      return StreamAudioResponse(
        sourceLength: total,
        contentLength: to - from,
        offset: from,
        contentType: _contentType,
        rangeRequestsSupported: true,
        stream: _readFrom(from, to, total),
      );
    } catch (e) {
      _fail(e);
      rethrow;
    }
  }

  /// Serves [from, to[: what is already on disk first, then what the
  /// whole-track download brings, or the network directly.
  Stream<List<int>> _readFrom(int from, int to, int total) async* {
    var position = from;
    var loggedDisk = false;
    while (position < to) {
      final onDisk = min(_written, to);
      if (position < onDisk) {
        if (!loggedDisk && position == 0 && _filler == null) {
          diag.log('Lecture depuis le disque jusqu\'à ${(onDisk / 1024).round()} Ko');
        }
        loggedDisk = true;
        final file = _completeFile ?? cache!.part;
        await for (final data in file.openRead(position, onDisk)) {
          position += data.length;
          bytesReceived += data.length;
          yield data;
        }
        continue;
      }
      // Not on disk yet. The whole-track download is about to bring it:
      // wait for it rather than downloading the same bytes twice.
      if (_filler != null && position - _written <= nextChunkSize) {
        await (_progress ??= Completer<void>()).future;
        continue;
      }
      // No download in progress, or the player jumped far ahead: network.
      yield* _read(position, to, total, store: _filler == null);
      return;
    }
  }

  /// Chains the chunks [from, to[ and yields them as they arrive.
  ///
  /// Servers don't all behave like YouTube's. Handled here (1.9.0):
  ///  - a server that ignores Range answers "200 OK" with the file from its
  ///    first byte: the bytes before [from] are skipped instead of being
  ///    taken for the requested ones (that used to corrupt the track and the
  ///    disk cache), and the body is read on past the chunk end;
  ///  - a short answer (the server closes the connection early) is kept and
  ///    the next request continues from where it stopped; only answers that
  ///    bring nothing new count as failed attempts;
  ///  - a web page or text instead of audio stops right away
  ///    ([NotAudioResponseException]): retrying the same server is useless.
  Stream<List<int>> _read(int from, int to, int total, {bool store = true}) async* {
    var position = from;
    var attempt = 0;
    while (position < to) {
      final size = position == 0 ? chunkSize : nextChunkSize;
      final chunkEnd = (position + size).clamp(position, to); // exclusive
      final before = position;
      final timer = Stopwatch()..start();
      try {
        final opened = await _open(position, chunkEnd - 1);
        final response = opened.response;
        // Where the body starts in the file: the start of Content-Range on a
        // 206, the first byte of the file on a 200 (Range ignored).
        var bodyAt = opened.offset;
        if (bodyAt > position) {
          throw StreamUnavailableException(
              'le serveur a envoyé la mauvaise partie du fichier '
              '(à partir de ${(bodyAt / 1024).round()} Ko au lieu de ${(position / 1024).round()} Ko)');
        }
        // Range ignored: read on to the end of what was asked, not just the
        // chunk (the server sends everything anyway).
        final limit = opened.rangeIgnored ? to : chunkEnd;
        if (opened.rangeIgnored && !_rangeIgnoredLogged) {
          _rangeIgnoredLogged = true;
          diag.log('Le serveur ignore les demandes partielles (HTTP 200) : '
              'lecture du fichier depuis le début');
        }
        await for (var data in response.timeout(_idleTimeout)) {
          // Skip what comes before the position (200 answers only).
          if (bodyAt < position) {
            final skip = position - bodyAt;
            if (data.length <= skip) {
              bodyAt += data.length;
              continue;
            }
            data = data.sublist(skip);
            bodyAt = position;
          }
          if (position == 0 && looksLikeAudio(data) == false) {
            throw const NotAudioResponseException(
                'le serveur envoie une page web au lieu de l\'audio');
          }
          if (position + data.length > limit) data = data.sublist(0, limit - position);
          if (store) _store(position, data, total);
          position += data.length;
          bodyAt = position;
          bytesReceived += data.length;
          yield data;
          if (position >= limit) break;
        }
        // Download speed, for the Automatic audio quality.
        NetworkSpeed.instance.record(position - before, timer.elapsed);
        if (!_firstChunkLogged && position > before) {
          _firstChunkLogged = true;
          diag.log('Premier morceau reçu (${(bytesReceived / 1024).round()} Ko) : '
              'le téléchargement fonctionne');
        }
        if (position < chunkEnd) {
          final got = position - before;
          if (got >= _minUsefulProgress) {
            // Short answer, but it brought something: keep it and continue.
            attempt = 0;
            if (!_shortLogged) {
              _shortLogged = true;
              diag.log('Le serveur envoie des morceaux plus courts que demandé '
                  '(${(got / 1024).round()} Ko) : suite demandée à partir de '
                  '${(position / 1024).round()} Ko');
            }
            continue;
          }
          throw StreamUnavailableException(
              'morceau incomplet ($got octets sur ${chunkEnd - before})');
        }
        attempt = 0;
      } catch (e) {
        // Bytes already sent to the player are kept: resume from there.
        // A connection cut after bringing real progress is not held against
        // the server as much as one that brings nothing.
        attempt = position - before >= _minUsefulProgress ? 1 : attempt + 1;
        final fatal = e is NotAudioResponseException ||
            (e is _HttpStatusException && e.status >= 400 && e.status < 500);
        if (fatal || attempt > _maxRetriesPerChunk) {
          diag.error('Téléchargement abandonné à ${(position / 1024).round()} Ko : $e');
          _fail(e);
          throw e is SourceException
              ? e
              : StreamUnavailableException('téléchargement interrompu : $e');
        }
        diag.error('Morceau à ${(position / 1024).round()} Ko : $e, nouvel essai $attempt');
        await Future<void>.delayed(Duration(milliseconds: 500 * attempt));
      }
    }
  }

  /// A short answer that brings at least this much is progress, not a
  /// failed attempt.
  static const _minUsefulProgress = 16 * 1024;

  bool _rangeIgnoredLogged = false;
  bool _shortLogged = false;

  /// Opens a GET Range request [start, endInclusive].
  Future<({HttpClientResponse response, int offset, bool rangeIgnored})> _open(
      int start, int endInclusive) async {
    final request = await _http.getUrl(stream.url).timeout(_connectTimeout);
    stream.headers.forEach(request.headers.set);
    request.headers
      ..set(HttpHeaders.rangeHeader, 'bytes=$start-$endInclusive')
      ..set(HttpHeaders.acceptEncodingHeader, 'identity');
    final response = await request.close().timeout(_idleTimeout);
    if (response.statusCode != HttpStatus.partialContent &&
        response.statusCode != HttpStatus.ok) {
      await response.drain<void>().catchError((_) {});
      throw _HttpStatusException(response.statusCode);
    }
    if (start == 0 && !_firstChunkLogged) {
      diag.log('Serveur audio : HTTP ${response.statusCode} (${hostOf(stream.url)})');
    }
    final type = response.headers.value(HttpHeaders.contentTypeHeader);
    if (isNonAudioContentType(type)) {
      // Don't download the page: close the connection.
      unawaited(response.listen(null).cancel().catchError((_) {}));
      throw NotAudioResponseException(
          'le serveur envoie « ${type!.split(';').first} » au lieu de l\'audio');
    }
    if (response.statusCode == HttpStatus.ok) {
      return (response: response, offset: 0, rangeIgnored: true);
    }
    final range = RegExp(r'bytes\s+(\d+)-')
        .firstMatch(response.headers.value('content-range') ?? '');
    final offset = int.tryParse(range?.group(1) ?? '') ?? start;
    return (response: response, offset: offset, rangeIgnored: false);
  }

  // ---------------------------------------------------------------------------
  // Disk cache
  // ---------------------------------------------------------------------------

  /// Parts currently written by a source: a second source for the same
  /// track (head prefetch + playback) only reads them.
  static final _writers = <String>{};

  /// Bytes on disk, contiguous from the start of the file.
  int _written = 0;
  RandomAccessFile? _raf;
  bool _cacheOpened = false;
  bool _owner = false;
  File? _completeFile;

  void _openCache(int total) {
    final target = cache;
    if (_cacheOpened || target == null) return;
    _cacheOpened = true;
    try {
      if (target.complete.existsSync() && target.complete.lengthSync() == total) {
        if (fileLooksLikeAudio(target.complete)) {
          _completeFile = target.complete;
          _written = total;
          return;
        }
        diag.error('Fichier en cache illisible (pas de l\'audio) : supprimé');
        target.complete.deleteSync();
      }
      final stored = target.meta.existsSync()
          ? int.tryParse(target.meta.readAsStringSync().trim())
          : null;
      var reusable = stored == total && target.part.existsSync();
      // A part that doesn't start like audio (a web page saved by an older
      // version) is thrown away instead of being played.
      if (reusable && target.part.lengthSync() >= 12 && !fileLooksLikeAudio(target.part)) {
        diag.error('Début du titre en cache illisible (pas de l\'audio) : supprimé');
        reusable = false;
      }
      if (!_writers.add(target.part.path)) {
        // Another source is writing this part: read what is there, no writes.
        _written = reusable ? min(target.part.lengthSync(), total) : 0;
        return;
      }
      _owner = true;
      if (reusable) {
        _written = min(target.part.lengthSync(), total);
      } else {
        if (target.part.existsSync()) target.part.deleteSync();
        target.meta.writeAsStringSync('$total', flush: true);
        _written = 0;
      }
      _raf = target.part.openSync(mode: FileMode.append);
      if (_written >= total) _finishCache(total);
    } catch (e) {
      _disableCache(e);
    }
  }

  /// Appends [data] (received at [at]) to the part file if it continues it.
  void _store(int at, List<int> data, int total) {
    final raf = _raf;
    if (raf == null || at != _written) return;
    try {
      raf.writeFromSync(data);
      _written += data.length;
      if (_written >= total) _finishCache(total);
    } catch (e) {
      _disableCache(e);
    }
    _signalProgress();
  }

  // ---------------------------------------------------------------------------
  // Whole-track download
  // ---------------------------------------------------------------------------

  StreamSubscription<List<int>>? _filler;

  /// Completed when more bytes reach the disk, or the download stops.
  Completer<void>? _progress;

  void _signalProgress() {
    final waiting = _progress;
    _progress = null;
    waiting?.complete();
  }

  void _startFiller(int total) {
    if (_filler != null || _raf == null || _written >= total) return;
    _filler = _read(_written, total, total).listen(
      (_) {},
      onError: (Object _) => _stopFiller(),
      onDone: () {
        _stopFiller();
      },
      cancelOnError: true,
    );
  }

  void _stopFiller() {
    _filler = null;
    _signalProgress();
  }

  void _finishCache(int total) {
    final target = cache!;
    try {
      _raf?.closeSync();
      _raf = null;
      if (target.part.lengthSync() != total) {
        throw StateError('taille ${target.part.lengthSync()} au lieu de $total');
      }
      target.part.renameSync(target.complete.path);
      if (target.meta.existsSync()) target.meta.deleteSync();
      _completeFile = target.complete;
      _releaseWriter();
      diag.log('Titre complet enregistré sur le disque : '
          'les prochaines écoutes n\'utiliseront pas le réseau');
      target.onComplete();
    } catch (e) {
      _disableCache(e);
    }
  }

  void _disableCache(Object error) {
    diag.error('Cache disque désactivé pour ce titre : $error');
    // Nothing can be stored any more: the player reads from the network.
    _filler?.cancel().ignore();
    _filler = null;
    try {
      _raf?.closeSync();
    } catch (_) {}
    _raf = null;
    if (_completeFile == null) _written = 0;
    _releaseWriter();
    _signalProgress();
  }

  void _releaseWriter() {
    if (_owner) _writers.remove(cache!.part.path);
    _owner = false;
  }

  /// Stops writing to disk (the source is no longer used). What was written
  /// stays, and will be reused by the next source for this track.
  void closeCache() {
    _filler?.cancel().ignore();
    _stopFiller();
    try {
      _raf?.closeSync();
    } catch (_) {}
    _raf = null;
    _releaseWriter();
  }

  /// Downloads the first chunk to disk without playing it, so that this
  /// track starts instantly when its turn comes. Network only once.
  Future<void> prefetchHead() async {
    try {
      final total = await _totalLength();
      _openCache(total);
      if (!_owner) return;
      final end = min(chunkSize, total);
      if (_written >= end) return;
      await _read(_written, end, total).drain<void>();
      diag.log('Début du titre suivant préchargé (${(end / 1024).round()} Ko)');
    } catch (_) {
      // Best effort: playback will download it anyway.
    } finally {
      closeCache();
    }
  }

  bool _failed = false;

  void _fail(Object error) {
    if (_failed) return;
    _failed = true;
    onFatalError(error);
  }
}

class _HttpStatusException implements Exception {
  const _HttpStatusException(this.status);

  final int status;

  @override
  String toString() => 'HTTP $status${status == 403 ? ' (accès refusé par YouTube)' : ''}';
}
