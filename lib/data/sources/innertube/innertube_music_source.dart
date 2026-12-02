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

  /// Délai maximal TOTAL pour trouver un flux lisible. Au-delà, on lève une
  /// erreur claire au lieu de laisser l'utilisateur devant un spinner.
  static const resolveTimeout = Duration(seconds: 25);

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
    return _inFlight[trackId] ??= _resolveUncached(trackId)
        .timeout(resolveTimeout,
            onTimeout: () => throw const StreamUnavailableException(
                'délai dépassé pour trouver un flux'))
        .whenComplete(() => _inFlight.remove(trackId));
  }

  /// Essaie plusieurs stratégies dans l'ordre, et VÉRIFIE chaque URL obtenue
  /// (probe de 2 octets) avant de la donner au lecteur. La première URL qui
  /// répond 200/206 gagne.
  ///
  /// Ordre (du plus rapide au plus lent) :
  ///  1. /player direct, client ANDROID_VR (1 requête) ;
  ///  2. youtube_explode, client ANDROID_VR (gère visitorData, page watch…) ;
  ///  3. youtube_explode, client par défaut (androidSdkless) ;
  ///  4. youtube_explode, client IOS ;
  ///  5. /player direct, client IOS.
  /// Les clients IOS exigent de plus en plus un PoToken : ils sont en dernier.
  Future<ResolvedStream> _resolveUncached(String trackId) async {
    final failures = <String>[];

    final strategies = <(String, Future<ResolvedStream> Function())>[
      ('direct ANDROID_VR', () => _resolveDirect(trackId, InnerTubeClientProfile.androidVr)),
      ('explode ANDROID_VR', () => _resolveWithExplode(trackId, [yte.YoutubeApiClient.androidVr])),
      ('explode défaut', () => _resolveWithExplode(trackId, null)),
      ('explode IOS', () => _resolveWithExplode(trackId, [yte.YoutubeApiClient.ios])),
      ('direct IOS', () => _resolveDirect(trackId, InnerTubeClientProfile.ios)),
    ];

    for (final (label, run) in strategies) {
      try {
        final candidate = await run();
        final verified = await _verify(candidate);
        if (verified != null) {
          debugPrint('[InnerTube] $trackId résolu via $label');
          return _remember(trackId, verified);
        }
        failures.add('$label: URL refusée par le serveur');
      } on NetworkException {
        // Pas de réseau : inutile d'essayer les autres stratégies.
        rethrow;
      } catch (e) {
        failures.add('$label: $e');
      }
      debugPrint('[InnerTube] $trackId : échec ${failures.last}');
    }

    throw StreamUnavailableException(failures.join(' | '));
  }

  /// Teste l'URL sans en-têtes (=> pas de proxy local côté lecteur), puis
  /// avec le User-Agent du client si le serveur l'exige.
  Future<ResolvedStream?> _verify(ResolvedStream stream) async {
    bool ok(int? code) => code == 200 || code == 206;

    final bare = await _client.probe(stream.url);
    if (ok(bare)) {
      return ResolvedStream(
        url: stream.url,
        mimeType: stream.mimeType,
        bitrate: stream.bitrate,
        expiresAt: stream.expiresAt,
      );
    }
    if (bare == null) {
      // Le probe lui-même a échoué (réseau instable) : on laisse sa chance
      // au lecteur plutôt que de rejeter une URL peut-être valide.
      return stream;
    }
    if (stream.headers.isNotEmpty) {
      final withHeaders = await _client.probe(stream.url, headers: stream.headers);
      if (ok(withHeaders)) return stream;
    }
    debugPrint('[InnerTube] probe HTTP $bare pour ${stream.url.host}');
    return null;
  }

  Future<ResolvedStream> _resolveDirect(String trackId, InnerTubeClientProfile profile) async {
    final result = await _client.post(
      client: profile,
      endpoint: 'player',
      body: {
        'videoId': trackId,
        'contentCheckOk': true,
        'racyCheckOk': true,
      },
      parser: parsePlayerResponse,
      // Pas de nouvelle tentative ici : la stratégie suivante prend le relais.
      maxRetries: 0,
    );
    if (result.visitorData != null) {
      _client.visitorData ??= result.visitorData;
    }
    final format = result.format;
    if (format == null) {
      throw StreamUnavailableException(result.failureReason ?? 'aucun format');
    }
    return ResolvedStream(
      url: Uri.parse(format.url),
      headers: {'User-Agent': profile.userAgent},
      mimeType: format.mimeType,
      bitrate: format.bitrate,
      expiresAt: format.expiresAt,
    );
  }

  Future<ResolvedStream> _resolveWithExplode(
      String trackId, List<yte.YoutubeApiClient>? clients) async {
    final explode = _explode ??= yte.YoutubeExplode();
    final manifest = await explode.videos.streams
        .getManifest(trackId, ytClients: clients)
        .timeout(const Duration(seconds: 12));

    final audio = manifest.audioOnly;
    if (audio.isEmpty) {
      throw const StreamUnavailableException('aucun flux audio (explode)');
    }
    // Même logique que le chemin direct : AAC/MP4 en priorité (lu partout,
    // y compris sur iOS, et décodé matériellement).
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
