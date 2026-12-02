// =============================================================================
// ChunkedAudioSource : Osound télécharge LUI-MÊME l'audio, par morceaux.
//
// Pourquoi ? Avec une simple URL, c'est le lecteur natif (ExoPlayer / AVPlayer)
// qui contacte les serveurs vidéo de YouTube, avec une seule requête ouverte
// ("Range: bytes=0-"). Les serveurs de YouTube brident ou coupent ce type de
// requête, et le lecteur reste alors en chargement sans jamais renvoyer
// d'erreur : c'est le "chargement infini".
//
// Ici, on fait comme les téléchargeurs qui fonctionnent (NewPipe, yt-dlp) :
//  - des requêtes Range de taille bornée (512 Ko), enchaînées ;
//  - un délai max par morceau, et 3 nouvelles tentatives par morceau ;
//  - chaque étape (code HTTP, octets reçus) est notée dans le diagnostic ;
//  - une erreur bloquante est remontée au handler via [onFatalError], au
//    lieu de disparaître dans le lecteur natif.
//
// Le lecteur lit ces octets via le petit proxy local de just_audio
// (127.0.0.1, autorisé dans network_security_config.xml).
// =============================================================================

// StreamAudioSource est marqué "expérimental" par just_audio, mais son API
// est stable depuis des années ; on l'épingle via pubspec.lock.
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

  /// Appelé quand le téléchargement échoue définitivement (403, plus de
  /// réseau…). Le handler arrête alors le chargement et affiche l'erreur.
  final void Function(Object error) onFatalError;

  /// Taille d'un morceau. 512 Ko ≈ 30 s d'audio à 128 kbit/s : peu de
  /// requêtes (batterie), mais assez petit pour ne pas être bridé.
  static const chunkSize = 512 * 1024;

  static const _connectTimeout = Duration(seconds: 10);

  /// Délai max sans recevoir un seul octet pendant un morceau.
  static const _idleTimeout = Duration(seconds: 15);

  static const _maxRetriesPerChunk = 3;

  static final HttpClient _http = HttpClient()
    ..connectionTimeout = _connectTimeout
    ..idleTimeout = const Duration(seconds: 30)
    ..autoUncompress = false;

  int? _length;

  /// Octets reçus depuis la création (lu par le handler pour savoir si le
  /// téléchargement avance).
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
    // Taille inconnue : on la lit dans Content-Range d'une requête de 2 octets.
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
    try {
      final total = await _totalLength();
      final from = start ?? 0;
      final to = (end ?? total).clamp(from, total); // exclusif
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

  /// Enchaîne les morceaux [from, to[ et les renvoie au fur et à mesure.
  Stream<List<int>> _read(int from, int to) async* {
    var position = from;
    while (position < to) {
      final chunkEnd = (position + chunkSize).clamp(position, to); // exclusif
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
          // Les octets déjà envoyés au lecteur sont gardés : on reprend là.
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

  /// Ouvre une requête GET Range [start, endInclusive].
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
