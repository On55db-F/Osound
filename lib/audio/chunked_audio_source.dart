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
// =============================================================================

// StreamAudioSource is marked "experimental" by just_audio, but its API has
// been stable for years; it is pinned through pubspec.lock.
// ignore_for_file: experimental_member_use

import 'dart:async';
import 'dart:io';

import 'package:just_audio/just_audio.dart';

import '../core/diagnostics.dart';
import '../core/errors.dart';
import '../data/sources/music_source.dart';

class ChunkedAudioSource extends StreamAudioSource {
  ChunkedAudioSource(
    this.stream, {
    required this.onFatalError,
    super.tag,
  });

  final ResolvedStream stream;

  /// Called when the download fails for good (403, no more network…).
  /// The handler then stops loading and shows the error.
  final void Function(Object error) onFatalError;

  /// Chunk size. 512 KB ≈ 30 s of audio at 128 kbit/s: few requests
  /// (battery), but small enough not to be throttled.
  static const chunkSize = 512 * 1024;

  static const _connectTimeout = Duration(seconds: 10);

  /// Max delay without receiving a single byte during a chunk.
  static const _idleTimeout = Duration(seconds: 15);

  static const _maxRetriesPerChunk = 3;

  static final HttpClient _http = HttpClient()
    ..connectionTimeout = _connectTimeout
    ..idleTimeout = const Duration(seconds: 30)
    ..autoUncompress = false;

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
    final response = await _open(0, 1);
    await response.drain<void>();
    final total = int.tryParse(
        (response.headers.value('content-range') ?? '').split('/').last.trim());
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
        stream: _read(from, to),
      );
    } catch (e) {
      _fail(e);
      rethrow;
    }
  }

  /// Chains the chunks [from, to[ and yields them as they arrive.
  Stream<List<int>> _read(int from, int to) async* {
    var position = from;
    while (position < to) {
      final chunkEnd = (position + chunkSize).clamp(position, to); // exclusive
      var attempt = 0;
      while (true) {
        final before = position;
        try {
          final response = await _open(position, chunkEnd - 1);
          await for (final data in response.timeout(_idleTimeout)) {
            position += data.length;
            bytesReceived += data.length;
            yield data;
          }
          if (!_firstChunkLogged) {
            _firstChunkLogged = true;
            diag.log('Premier morceau reçu (${(bytesReceived / 1024).round()} Ko) : '
                'le téléchargement fonctionne');
          }
          if (position < chunkEnd) {
            throw StreamUnavailableException(
                'morceau incomplet (${position - before} octets sur ${chunkEnd - before})');
          }
          break;
        } catch (e) {
          // Bytes already sent to the player are kept: resume from there.
          attempt++;
          final fatal = e is _HttpStatusException && e.status >= 400 && e.status < 500;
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
  }

  /// Opens a GET Range request [start, endInclusive].
  Future<HttpClientResponse> _open(int start, int endInclusive) async {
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
    return response;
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
