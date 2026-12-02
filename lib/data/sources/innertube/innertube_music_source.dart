// =============================================================================
// Implémentation de MusicSource basée sur InnerTube.
//
//  - search()        : YouTube Music (WEB_REMIX), filtre "Titres".
//  - related()       : radio YouTube Music (playlist "RDAMVM<videoId>").
//  - resolveStream() : chaîne de repli, du plus rapide au plus robuste :
//       1. cache mémoire des URLs encore valides (0 requête) ;
//       2. /player avec le client ANDROID_VR (1 requête, URL directe) ;
//       3. /player avec le client IOS ;
//       4. youtube_explode_dart (plus lent mais maintenu activement, gère
//          les cas où YouTube impose un déchiffrement de signature).
//
// ⚠️ Rappel : extraire les flux YouTube est contraire à leurs conditions
// d'utilisation et casse régulièrement. Cette classe est isolée derrière
// MusicSource pour pouvoir être remplacée sans toucher au reste de l'app.
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yte;

import '../../../core/errors.dart';
import '../../models/track.dart';
import '../music_source.dart';
import 'innertube_client.dart';
import 'innertube_parser.dart';

/// Paramètre "params" du endpoint search = filtre "Titres" de YouTube Music.
const _songsFilterParams = 'EgWKAQIIAWoKEAkQBRAKEAMQBA%3D%3D';

class InnerTubeMusicSource implements MusicSource {
  InnerTubeMusicSource({InnerTubeClient? client})
      : _client = client ?? InnerTubeClient();

  final InnerTubeClient _client;

  /// youtube_explode créé paresseusement : on ne paie son coût qu'en cas de
  /// repli.
  yte.YoutubeExplode? _explode;

  /// Cache LRU des URLs résolues (évite de refaire une requête quand on
  /// revient sur un titre, ou quand on précharge le suivant).
  // Un littéral de Map en Dart est un LinkedHashMap (ordre d'insertion).
  final _streamCache = <String, ResolvedStream>{};
  static const _streamCacheSize = 50;

  /// Résolutions en cours : si l'UI et le préchargement demandent la même
  /// piste en même temps, une seule requête part.
  final _inFlight = <String, Future<ResolvedStream>>{};

  @override
  String get name => 'YouTube Music (InnerTube)';

  // ---------------------------------------------------------------------------
  // Recherche
  // ---------------------------------------------------------------------------

  @override
  Future<List<Track>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final result = await _client.post(
      client: InnerTubeClientProfile.webRemix,
      endpoint: 'search',
      body: {'query': q, 'params': Uri.decodeComponent(_songsFilterParams)},
      parser: parseSearchResponse,
    );
    return result;
  }

  // ---------------------------------------------------------------------------
  // Radio / recommandations
  // ---------------------------------------------------------------------------

  @override
  Future<List<Track>> related(String trackId) async {
    final tracks = await _client.post(
      client: InnerTubeClientProfile.webRemix,
      endpoint: 'next',
      body: {
        'videoId': trackId,
        'playlistId': 'RDAMVM$trackId',
        'isAudioOnly': true,
        'enablePersistentPlaylistPanel': true,
        'tunerSettingValue': 'AUTOMIX_SETTING_NORMAL',
      },
      parser: parseNextResponse,
    );
    // La radio commence par la piste de départ : on la retire.
    return tracks.where((t) => t.id != trackId).toList(growable: false);
  }

  // ---------------------------------------------------------------------------
  // Résolution du flux audio
  // ---------------------------------------------------------------------------

  @override
  Future<ResolvedStream> resolveStream(String trackId) {
    final cached = _streamCache[trackId];
    if (cached != null && !cached.isExpired) {
      // Ré-insertion = marquer comme "récemment utilisé" (LRU).
      _streamCache
        ..remove(trackId)
        ..[trackId] = cached;
      return SynchronousFuture(cached);
    }
    return _inFlight[trackId] ??=
        _resolveUncached(trackId).whenComplete(() => _inFlight.remove(trackId));
  }

  Future<ResolvedStream> _resolveUncached(String trackId) async {
    final failures = <String>[];
    SourceException? lastNetworkError;

    // Étapes 2 et 3 : appels directs à /player.
    for (final profile in const [
      InnerTubeClientProfile.androidVr,
      InnerTubeClientProfile.ios,
    ]) {
      try {
        final result = await _client.post(
          client: profile,
          endpoint: 'player',
          body: {
            'videoId': trackId,
            'contentCheckOk': true,
            'racyCheckOk': true,
          },
          parser: parsePlayerResponse,
        );
        if (result.visitorData != null) {
          _client.visitorData ??= result.visitorData;
        }
        final format = result.format;
        if (format != null) {
          return _remember(
            trackId,
            ResolvedStream(
              url: Uri.parse(format.url),
              // Le serveur vidéo vérifie la cohérence avec le client.
              headers: {'User-Agent': profile.userAgent},
              mimeType: format.mimeType,
              bitrate: format.bitrate,
              expiresAt: format.expiresAt,
            ),
          );
        }
        failures.add('${profile.clientName}: ${result.failureReason}');
      } on NetworkException catch (e) {
        // Pas de réseau : inutile d'essayer les autres clients.
        lastNetworkError = e;
        break;
      } on SourceException catch (e) {
        failures.add('${profile.clientName}: $e');
      }
    }

    if (lastNetworkError != null) throw lastNetworkError;

    // Étape 4 : repli youtube_explode_dart.
    try {
      final stream = await _resolveWithExplode(trackId);
      return _remember(trackId, stream);
    } catch (e) {
      failures.add('youtube_explode: $e');
      debugPrint('[InnerTube] échec résolution $trackId → ${failures.join(' | ')}');
      if (e is SourceException) rethrow;
      throw StreamUnavailableException(failures.join(' | '), e);
    }
  }

  Future<ResolvedStream> _resolveWithExplode(String trackId) async {
    final explode = _explode ??= yte.YoutubeExplode();
    final manifest = await explode.videos.streams.getManifest(
      trackId,
      ytClients: [yte.YoutubeApiClient.androidVr, yte.YoutubeApiClient.ios],
    ).timeout(const Duration(seconds: 15));

    final audio = manifest.audioOnly;
    if (audio.isEmpty) {
      throw const StreamUnavailableException('Aucun flux audio (explode)');
    }
    // Même logique que le chemin direct : AAC/MP4 en priorité.
    final mp4 = audio.where((s) => s.container == yte.StreamContainer.mp4);
    final best = (mp4.isNotEmpty ? mp4 : audio)
        .reduce((a, b) => a.bitrate.bitsPerSecond >= b.bitrate.bitsPerSecond ? a : b);
    final expire = int.tryParse(best.url.queryParameters['expire'] ?? '');
    return ResolvedStream(
      url: best.url,
      mimeType: best.codec.mimeType,
      bitrate: best.bitrate.bitsPerSecond,
      expiresAt: expire != null
          ? DateTime.fromMillisecondsSinceEpoch(expire * 1000)
          : DateTime.now().add(const Duration(hours: 5)),
    );
  }

  ResolvedStream _remember(String id, ResolvedStream stream) {
    _streamCache
      ..remove(id)
      ..[id] = stream;
    while (_streamCache.length > _streamCacheSize) {
      _streamCache.remove(_streamCache.keys.first);
    }
    return stream;
  }

  @override
  void invalidate(String trackId) => _streamCache.remove(trackId);

  @override
  void dispose() {
    _client.close();
    _explode?.close();
  }
}
