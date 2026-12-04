// =============================================================================
// InnerTube-based MusicSource implementation.
//
//  - search()        : YouTube Music (WEB_REMIX), "Songs" filter.
//  - related()       : YouTube Music radio (playlist "RDAMVM<videoId>").
//  - resolveStream() : fallback chain, from fastest to most robust:
//       1. in-memory cache of still-valid URLs (0 requests);
//       2. /player with the ANDROID_VR client (1 request, direct URL);
//       3. /player with the IOS client;
//       4. youtube_explode_dart (slower but actively maintained, handles
//          the cases where YouTube requires signature deciphering).
//
// ⚠️ Reminder: extracting YouTube streams goes against their terms of
// service and breaks regularly. This class is isolated behind MusicSource
// so it can be replaced without touching the rest of the app.
// =============================================================================

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yte;

import '../../../audio/audio_quality.dart';
import '../../../audio/media_signature.dart';
import '../../../core/diagnostics.dart';
import '../../../core/errors.dart';
import '../../../core/in_flight.dart';
import '../../models/track.dart';
import '../music_source.dart';
import '../pipepipe/pipepipe_source.dart';
import '../../cache/stream_url_store.dart';
import '../../settings/app_settings.dart';
import '../stream_server/instance_directory.dart';
import '../stream_server/instance_health.dart';
import '../stream_server/stream_server_client.dart';
import 'innertube_client.dart';
import 'innertube_parser.dart';

/// "params" of the search endpoint = YouTube Music "Songs" filter.
const _songsFilterParams = 'EgWKAQIIAWoKEAkQBRAKEAMQBA%3D%3D';

class InnerTubeMusicSource implements MusicSource {
  InnerTubeMusicSource({
    InnerTubeClient? client,
    AppSettings? settings,
    StreamServerClient? streamServer,
    this._pipePipeSource,
    this._urlStore,
    FormatChoice Function()? formatChoice,
  })  : _formatChoice = formatChoice ?? (() => kDefaultFormatChoice),
        _client = client ??
            InnerTubeClient(persistSession: settings?.rememberYouTubeSession ?? true),
        _settings = settings,
        _streamServer = streamServer ?? StreamServerClient(),
        _directory = settings == null ? null : InstanceDirectory(settings);

  final InnerTubeClient _client;

  /// Audio format to pick, read at each resolution (Settings > Audio
  /// quality; Automatic follows the measured speed).
  final FormatChoice Function() _formatChoice;

  /// Resolved URLs kept across app restarts (null in tests).
  final StreamUrlStore? _urlStore;

  /// User settings: holds the audio source mode and the optional Invidious server.
  final AppSettings? _settings;
  final StreamServerClient _streamServer;
  final PipePipeSource? _pipePipeSource;
  final InstanceDirectory? _directory;

  /// How public instances behaved this session (which to try first).
  final instanceHealth = InstanceHealth();

  /// Public instances tried per track (each one costs up to a few seconds).
  static const _maxInstancesPerTrack = 3;

  /// When every instance tried for a track turned out to be down (not just
  /// unable to play this song), a few more healthy ones are tried before
  /// giving up, so one song can reach past a run of dead instances.
  static const _maxInstancesWhenDown = 6;

  static const _publicLabel = 'instances publiques';
  static const _pipePipeLabel = 'pipepipe';

  /// youtube_explode created lazily: its cost is only paid when falling
  /// back.
  yte.YoutubeExplode? _explode;

  /// LRU cache of resolved URLs (avoids a new request when going back to a
  /// track, or when prefetching the next one).
  // A Map literal in Dart is a LinkedHashMap (insertion order).
  final _streamCache = <String, ResolvedStream>{};
  static const _streamCacheSize = 50;

  /// Resolutions in flight: if the UI and the prefetch ask for the same
  /// track at the same time, only one request goes out.
  final _inFlight = InFlight<String, ResolvedStream>();

  /// Background (prefetch) resolutions in flight, kept apart: a failed
  /// prefetch must not make the real start of the track fail too.
  final _prefetching = InFlight<String, ResolvedStream>();

  @override
  String get name => 'YouTube Music (InnerTube)';

  // ---------------------------------------------------------------------------
  // Search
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
  // Public playlist (import from a link)
  // ---------------------------------------------------------------------------

  /// Pages of ~100 songs read at most (bounds the network use).
  static const _maxPlaylistPages = 20;

  @override
  Future<({String name, List<Track> tracks})> playlist(String playlistId) async {
    final browseId = playlistId.startsWith('VL') ? playlistId : 'VL$playlistId';
    var page = await _client.post(
      client: InnerTubeClientProfile.webRemix,
      endpoint: 'browse',
      body: {'browseId': browseId},
      parser: parsePlaylistBrowseResponse,
    );
    final name = page.name ?? '';
    final tracks = <Track>[...page.tracks];
    final ids = {for (final t in tracks) t.id};
    for (var i = 1; i < _maxPlaylistPages && page.continuation != null; i++) {
      page = await _client.post(
        client: InnerTubeClientProfile.webRemix,
        endpoint: 'browse',
        body: {'continuation': page.continuation},
        parser: parsePlaylistBrowseResponse,
      );
      final fresh = page.tracks.where((t) => ids.add(t.id)).toList();
      // A page with nothing new: the end (or a suggestions shelf).
      if (fresh.isEmpty) break;
      tracks.addAll(fresh);
    }
    return (name: name, tracks: tracks);
  }

  // ---------------------------------------------------------------------------
  // Radio / recommendations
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
    // The radio starts with the seed track: remove it.
    return tracks.where((t) => t.id != trackId).toList(growable: false);
  }

  // ---------------------------------------------------------------------------
  // Audio stream resolution
  // ---------------------------------------------------------------------------

  /// TOTAL max delay to find a playable stream. Past that, a clear error is
  /// thrown instead of leaving the user in front of a spinner.
  static const resolveTimeout = Duration(seconds: 50);

  @override
  Future<ResolvedStream> resolveStream(String trackId, {bool prefetch = false}) {
    final cached = _streamCache[trackId];
    if (cached != null && !cached.isExpired) {
      // Re-insertion = mark as "recently used" (LRU).
      _streamCache
        ..remove(trackId)
        ..[trackId] = cached;
      return SynchronousFuture(cached);
    }
    // Resolved during a previous run and still valid: no request at all.
    final stored = _urlStore?.get(trackId);
    if (stored != null) {
      diag.log('Adresse du flux réutilisée (déjà trouvée récemment)');
      _streamCache[trackId] = stored;
      return SynchronousFuture(stored);
    }
    if (prefetch) {
      // The real start is already looking for it: nothing to do.
      final running = _inFlight.current(trackId);
      if (running != null) return running;
      return _prefetching.run(
        trackId,
        () => _resolveUncached(trackId, prefetch: true).timeout(resolveTimeout,
            onTimeout: () => throw const StreamUnavailableException(
                'délai dépassé pour trouver un flux')),
      );
    }
    return _inFlight.run(trackId, () => _resolveForPlayback(trackId));
  }

  /// Full resolution, for a track that is starting. If the background
  /// prefetch of this track is still running, its result is reused; if it
  /// failed, the full search runs (the prefetch only tried one strategy).
  Future<ResolvedStream> _resolveForPlayback(String trackId) async {
    final prefetch = _prefetching.current(trackId);
    if (prefetch != null) {
      diag.log('Préchargement de ce titre en cours : attente de son résultat');
      try {
        return await prefetch;
      } catch (_) {
        diag.log('Le préchargement n\'a rien trouvé : recherche complète');
      }
    }
    return _resolveUncached(trackId).timeout(resolveTimeout,
        onTimeout: () => throw const StreamUnavailableException(
            'délai dépassé pour trouver un flux'));
  }

  /// Strategies that, for a given track, produced a stream the player could
  /// not play: they go last on the next resolution.
  final _failedStrategies = <String, Set<String>>{};

  /// Tries several strategies in order, and VERIFIES each URL obtained
  /// (2-byte probe) before handing it to the player. The first URL that
  /// answers 200/206 wins.
  ///
  /// Order, after the source chosen in the settings (PipePipe on Android,
  /// tried twice, then the public Invidious instances; or the public
  /// instances only; or the user's own server), fastest to slowest:
  ///  1. direct /player, ANDROID_VR client (1 request);
  ///  2. youtube_explode, ANDROID_VR client (handles visitorData, watch page…);
  ///  3. youtube_explode, default client (androidSdkless);
  ///  4. direct /player, IOS client;
  ///  5. youtube_explode, IOS client (slowest: 7 to 10 s).
  /// youtube_explode's TV and ANDROID_MUSIC clients were tried in 0.1.5 and
  /// removed: with version 3.1.0 the TV client returns URLs with no host
  /// (signature deciphering fails) and ANDROID_MUSIC is refused outright.
  /// Direct requests carry a persistent visitor session (visitorData +
  /// YouTube's visitor cookies), see [InnerTubeClient.ensureVisitorData].
  /// IOS clients increasingly require a PoToken: they come last.
  ///
  /// [prefetch]: only the first strategy is tried (see [resolveStream]).
  Future<ResolvedStream> _resolveUncached(String trackId, {bool prefetch = false}) async {
    final failures = <String>[];
    var publicDown = false;
    final choice = _formatChoice();
    if (!prefetch) diag.log('Qualité audio : ${choice.quality.name}');

    final mode = _settings?.streamServerMode ?? StreamServerMode.off;
    final server = _settings?.streamServer;
    final canUsePipePipe = !kIsWeb && Platform.isAndroid && _pipePipeSource != null;

    final all = <(String, Future<ResolvedStream> Function())>[
      // PipePipe first (Android): the public Invidious instances are only
      // tried once PipePipe failed twice for this track.
      if (mode == StreamServerMode.pipepipe && canUsePipePipe)
        (_pipePipeLabel, () => _resolveWithPipePipe(trackId, prefetch: prefetch)),
      if (mode == StreamServerMode.manual && server != null)
        ('serveur ${server.host}', () => _resolveWithServer(server, trackId, choice)),
      // Public Invidious instances: they deal with YouTube's protections on
      // their side.
      if ((mode == StreamServerMode.auto || mode == StreamServerMode.pipepipe) &&
          _directory != null)
        (_publicLabel,
            () => _resolveWithPublicInstances(trackId, choice, prefetch: prefetch)),
      ('direct ANDROID_VR',
          () => _resolveDirect(trackId, InnerTubeClientProfile.androidVr, choice)),
      ('explode ANDROID_VR',
          () => _resolveWithExplode(trackId, [yte.YoutubeApiClient.androidVr], choice)),
      ('explode défaut', () => _resolveWithExplode(trackId, null, choice)),
      ('direct IOS', () => _resolveDirect(trackId, InnerTubeClientProfile.ios, choice)),
      ('explode IOS',
          () => _resolveWithExplode(trackId, [yte.YoutubeApiClient.ios], choice)),
    ];

    final skipped = all.where((s) => _isBlocked(s.$1)).toList();
    final usable = skipped.length < all.length
        ? all.where((s) => !_isBlocked(s.$1)).toList()
        : all;
    if (!prefetch && skipped.isNotEmpty && usable.length < all.length) {
      final minutes = _blockedSince(skipped.first.$1);
      diag.log('Ignorées : ${skipped.map((s) => s.$1).join(', ')} '
          '(bloquées par YouTube il y a $minutes min, nouvel essai dans '
          '${_youtubeBlockCooldown.inMinutes - minutes} min)');
    }

    final failed = _failedStrategies[trackId] ?? const <String>{};
    final strategies = [
      ...usable.where((s) => !failed.contains(s.$1)),
      ...usable.where((s) => failed.contains(s.$1)),
    ].take(prefetch ? 1 : usable.length);

    for (final (label, run) in strategies) {
      final watch = Stopwatch()..start();
      diag.log('Recherche du flux : $label…');
      try {
        final candidate = await run();
        final verified = (label == _publicLabel || label == _pipePipeLabel)
            ? candidate
            : await _verify(candidate);
        if (verified != null) {
          final result = verified.copyWith(
            strategy: label,
            origin: label == _pipePipeLabel ? _pipePipeLabel : verified.origin,
          );
          diag.log('Flux trouvé via $label en ${watch.elapsedMilliseconds} ms '
              '(${result.mimeType ?? '?'}, ${_kbps(result.bitrate)}, '
              '${_kb(result.contentLength)}, ${hostOf(result.url)})');
          _blockedAt.remove(label);
          return _remember(trackId, result);
        }
        failures.add('$label: URL refusée par le serveur');
        _noteBlock(label, failures.last);
      } on NetworkException catch (e) {
        diag.error('$label : réseau indisponible (${e.message})');
        rethrow;
      } catch (e) {
        if (e is _InstancesDown) publicDown = true;
        failures.add('$label: ${_short(e)}');
        _noteBlock(label, failures.last);
      }
      diag.error('${failures.last} (${watch.elapsedMilliseconds} ms)');
    }

    if (prefetch) {
      diag.log('Pas de flux trouvé à l\'avance : la recherche complète se fera '
          'au lancement du titre');
      throw StreamUnavailableException(failures.join(' | '));
    }

    bool isBlock(String f) =>
        f.contains('not a bot') ||
        f.contains('refusée') ||
        f.contains('403') ||
        f.contains('unplayable');
    final youtube = failures
        .where((f) => !f.startsWith(_publicLabel) && !f.startsWith(_pipePipeLabel))
        .toList();
    final blocked = youtube.isNotEmpty ? youtube.every(isBlock) : failures.every(isBlock);
    final text = [
      if (blocked) 'YouTube bloque la lecture (protection anti-robot)',
      ...failures,
    ].join(' | ');
    if (publicDown && youtube.every(isBlock)) {
      diag.error('Aucun serveur de lecture disponible pour le moment');
      throw NoServerAvailableException(text);
    }
    throw StreamUnavailableException(text);
  }

  /// When each YouTube strategy (direct / explode) was last blocked by
  /// YouTube's protections, this session.
  final _blockedAt = <String, DateTime>{};

  /// How long a blocked strategy is skipped before being tried again.
  static const _youtubeBlockCooldown = Duration(minutes: 20);

  bool _isBlocked(String label) {
    final at = _blockedAt[label];
    return at != null && DateTime.now().difference(at) < _youtubeBlockCooldown;
  }

  int _blockedSince(String label) {
    final at = _blockedAt[label];
    return at == null ? 0 : DateTime.now().difference(at).inMinutes;
  }

  /// Remembers that YouTube blocked [label] if [failure] says so (bot check,
  /// "unplayable", stream cut after the first MB, 403). Only the YouTube
  /// strategies: an instance's error says nothing about the next track.
  void _noteBlock(String label, String failure) {
    if (!label.startsWith('direct') && !label.startsWith('explode')) return;
    final text = failure.toLowerCase();
    if (text.contains('not a bot') ||
        text.contains('unplayable') ||
        text.contains('refusée') ||
        text.contains('403') ||
        text.contains('login_required') ||
        text.contains('sign in')) {
      _blockedAt[label] = DateTime.now();
    }
  }

  static String _kb(int? bytes) =>
      bytes == null ? 'taille inconnue' : '${(bytes / 1024).round()} Ko';

  static String _kbps(int? bitrate) =>
      bitrate == null || bitrate <= 0 ? '? kbit/s' : '${(bitrate / 1000).round()} kbit/s';

  static String _short(Object e) {
    final text = e.toString().split('\n').first;
    return text.length > 160 ? '${text.substring(0, 160)}…' : text;
  }

  /// Tests the URL without headers, then with the client's User-Agent if the
  /// server requires it. Also fills in the file size along the way.
  Future<ResolvedStream?> _verify(ResolvedStream stream) async {
    bool ok(int? code) => code == 200 || code == 206;

    final known = stream.contentLength;
    final endCheck = known != null ? _endReachable(stream.url, known) : null;

    final bare = await _client.probe(stream.url);
    diag.log('Test de l\'URL : HTTP ${bare.status ?? 'aucune réponse'}');
    _checkAudioType(bare.contentType);
    if (ok(bare.status)) {
      final length = known ?? bare.totalLength;
      if (!await (endCheck ?? _endReachable(stream.url, length))) return null;
      return stream.copyWith(headers: const {}, contentLength: length);
    }
    if (bare.status == null) {
      return stream;
    }
    if (stream.headers.isNotEmpty) {
      final withHeaders = await _client.probe(stream.url, headers: stream.headers);
      diag.log('Test avec User-Agent du client : HTTP ${withHeaders.status ?? 'aucune réponse'}');
      if (ok(withHeaders.status)) {
        final length = stream.contentLength ?? withHeaders.totalLength;
        if (!await _endReachable(stream.url, length, headers: stream.headers)) {
          return null;
        }
        return stream.copyWith(contentLength: length);
      }
    }
    return null;
  }

  /// A web page or text where the audio should be (bot-protection page,
  /// error page answered with "200 OK"): the server is unusable for now.
  static void _checkAudioType(String? contentType) {
    if (isNonAudioContentType(contentType)) {
      diag.error('Le serveur répond par une page « ${contentType!.split(';').first} » '
          'au lieu de l\'audio');
      throw const NotAudioResponseException('page web au lieu de l\'audio');
    }
  }

  /// Some streams only serve their first ~1 MB, then answer 403 (YouTube
  /// requires a "PoToken" for the rest). Probing the last bytes of the file
  /// detects this before playback starts, so the next strategy is tried
  /// right away instead of failing a few seconds into the track.
  Future<bool> _endReachable(Uri url, int? length,
      {Map<String, String> headers = const {}}) async {
    const limit = 1024 * 1024;
    if (length == null || length <= limit + 2) return true;
    final end = await _client.probe(url,
        headers: headers, range: 'bytes=${length - 2}-${length - 1}');
    diag.log('Test de la fin du fichier : HTTP ${end.status ?? 'aucune réponse'}');
    if (end.status == 403) {
      diag.error('Flux limité au premier Mo par YouTube (jeton « PoToken » exigé)');
      return false;
    }
    return true;
  }

  Future<ResolvedStream> _resolveDirect(
      String trackId, InnerTubeClientProfile profile, FormatChoice choice) async {
    await _client.ensureVisitorData();
    final result = await _client.post(
      client: profile,
      endpoint: 'player',
      body: {
        'videoId': trackId,
        'contentCheckOk': true,
        'racyCheckOk': true,
      },
      parser: playerParserFor(choice),
      maxRetries: 0,
    );
    _client.adoptVisitorData(result.visitorData);
    final format = result.format;
    if (format == null) {
      throw StreamUnavailableException(result.failureReason ?? 'aucun format');
    }
    final url = Uri.parse(format.url);
    return ResolvedStream(
      url: url,
      contentLength: int.tryParse(url.queryParameters['clen'] ?? ''),
      headers: {'User-Agent': profile.userAgent},
      mimeType: format.mimeType,
      bitrate: format.bitrate,
      expiresAt: format.expiresAt,
      loudnessDb: format.loudnessDb,
    );
  }

  /// Attempts at PipePipe for one track before falling back to the public
  /// Invidious instances.
  static const _pipePipeAttempts = 2;

  /// Asks PipePipe (NewPipe extractor, Android) for the stream, up to
  /// [_pipePipeAttempts] times. A background prefetch only tries once.
  Future<ResolvedStream> _resolveWithPipePipe(String trackId, {bool prefetch = false}) async {
    final attempts = prefetch ? 1 : _pipePipeAttempts;
    Object? lastError;
    for (var i = 1; i <= attempts; i++) {
      try {
        return await _pipePipeSource!.resolveStream(trackId, prefetch: prefetch);
      } catch (e) {
        lastError = e;
        if (i < attempts) {
          diag.error('PipePipe, essai $i sur $attempts : ${_short(e)}');
        }
      }
    }
    final message = lastError is PlatformException
        ? (lastError.message ?? lastError.code)
        : '$lastError';
    throw StreamUnavailableException(
        'PipePipe indisponible après $attempts essai${attempts > 1 ? 's' : ''} : $message');
  }

  /// Tries up to [_maxInstancesPerTrack] public instances (the last one
  /// that worked first, see [InstanceHealth.order]) and returns the first
  /// stream that passes [_verify].
  ///
  /// [prefetch]: a failure during a background prefetch only sets an
  /// instance aside if the instance itself is down; a track-specific error
  /// (often temporary, like an HTTP 500) is not remembered, so the real
  /// start of the track tries the same instance again.
  Future<ResolvedStream> _resolveWithPublicInstances(
      String trackId, FormatChoice choice, {bool prefetch = false}) async {
    final all = await _directory!.instances();
    if (all.isEmpty) {
      throw const StreamUnavailableException('aucune instance publique disponible');
    }
    final ordered = instanceHealth.order(all, trackId);
    final tried = ordered.take(_maxInstancesPerTrack).toList();
    final benched = all.where(instanceHealth.isBenched).length;
    diag.log('Instances essayées : ${tried.map((u) => Uri.parse(u).host).join(', ')}'
        '${benched > 0 ? ' ($benched sur ${all.length} mises de côté)' : ''}');
    final errors = <String>[];
    var allDown = true;
    for (var i = 0; i < tried.length; i++) {
      final url = tried[i];
      final base = Uri.parse(url);
      Object error;
      try {
        final candidate = await _resolveWithServer(base, trackId, choice)
            .timeout(const Duration(seconds: 10));
        final verified = await _verify(candidate);
        if (verified != null) {
          instanceHealth.recordSuccess(url, trackId);
          if (_settings!.lastWorkingInstance != url) {
            await _settings.setLastWorkingInstance(url);
          }
          diag.log('Instance utilisée : ${base.host}');
          return verified.copyWith(origin: url);
        }
        error = const StreamUnavailableException('URL refusée');
        errors.add('${base.host}: URL refusée');
      } catch (e) {
        error = e;
        errors.add('${base.host}: ${_short(e)}');
      }
      final bench = instanceHealth.recordFailure(url, trackId, error,
          rememberForTrack: !prefetch);
      diag.error('Instance ${errors.last}');
      diag.log(bench != null
          ? '${base.host} semble hors service : mise de côté ${_duration(bench)}'
          : '${base.host} : erreur propre à ce titre, l\'instance reste prioritaire '
              'pour les autres titres');
      if (bench == null) allDown = false;
      if (i == tried.length - 1 && allDown && !prefetch &&
          tried.length < _maxInstancesWhenDown) {
        final more = instanceHealth
            .order(all, trackId)
            .where((u) => !tried.contains(u) && !instanceHealth.isBenched(u))
            .take(_maxInstancesWhenDown - tried.length)
            .toList();
        if (more.isNotEmpty) {
          diag.log('Instances hors service : essai de '
              '${more.map((u) => Uri.parse(u).host).join(', ')}');
          tried.addAll(more);
        }
      }
    }
    final message = errors.join(' ; ');
    throw allDown ? _InstancesDown(message) : StreamUnavailableException(message);
  }

  static String _duration(Duration d) =>
      d.inMinutes >= 1 ? '${d.inMinutes} min' : '${d.inSeconds} s';

  Future<ResolvedStream> _resolveWithServer(
      Uri server, String trackId, FormatChoice choice) async {
    try {
      return await _streamServer.resolve(server, trackId, choice: choice);
    } on NetworkException catch (e) {
      throw StreamUnavailableException(e.message, e);
    }
  }

  Future<ResolvedStream> _resolveWithExplode(
      String trackId, List<yte.YoutubeApiClient>? clients, FormatChoice choice) async {
    final explode = _explode ??= yte.YoutubeExplode();
    final manifest = await explode.videos.streams
        .getManifest(trackId, ytClients: clients)
        .timeout(const Duration(seconds: 12));

    final audio = manifest.audioOnly;
    if (audio.isEmpty) {
      throw const StreamUnavailableException('aucun flux audio (explode)');
    }
    final best = pickAudioFormat(
      audio.toList(),
      mime: (s) => s.codec.mimeType,
      bitrate: (s) => s.bitrate.bitsPerSecond,
      quality: choice.quality,
      allowWebm: choice.allowWebm,
    );
    final expire = int.tryParse(best.url.queryParameters['expire'] ?? '');
    return ResolvedStream(
      url: best.url,
      mimeType: best.codec.mimeType,
      bitrate: best.bitrate.bitsPerSecond,
      contentLength: best.size.totalBytes,
      expiresAt: expire != null
          ? DateTime.fromMillisecondsSinceEpoch(expire * 1000)
          : DateTime.now().add(const Duration(hours: 5)),
    );
  }

  ResolvedStream _remember(String id, ResolvedStream stream) {
    _urlStore?.put(id, stream);
    _streamCache
      ..remove(id)
      ..[id] = stream;
    while (_streamCache.length > _streamCacheSize) {
      _streamCache.remove(_streamCache.keys.first);
    }
    return stream;
  }

  @override
  void invalidate(String trackId,
      {String? failedStrategy, ResolvedStream? failed, Object? error}) {
    _streamCache.remove(trackId);
    _urlStore?.remove(trackId);
    if (failed?.origin == _pipePipeLabel) {
      _pipePipeSource?.invalidate(
        trackId,
        failedStrategy: failedStrategy,
        failed: failed,
        error: error,
      );
    }
    final origin = failed?.origin;
    if (origin != null && origin != _pipePipeLabel) {
      final bench = instanceHealth.recordFailure(origin, trackId,
          error ?? const StreamUnavailableException('flux illisible'));
      final host = Uri.tryParse(origin)?.host ?? origin;
      diag.log(bench != null
          ? '$host mise de côté ${_duration(bench)} (flux illisible)'
          : '$host passe en dernier pour ce titre (flux illisible)');
    }
    if (failedStrategy != null && failedStrategy.isNotEmpty) {
      (_failedStrategies[trackId] ??= {}).add(failedStrategy);
      if (_failedStrategies.length > 100) {
        _failedStrategies.remove(_failedStrategies.keys.first);
      }
    }
  }

  @override
  int get workingServers => switch (_settings?.streamServerMode ?? StreamServerMode.off) {
        StreamServerMode.pipepipe || StreamServerMode.auto =>
          instanceHealth.workingInstances(),
        StreamServerMode.manual => 1,
        StreamServerMode.off => 0,
      };

  @override
  Future<void> forgetResolvedStreams() async {
    _streamCache.clear();
    await Future.wait([
      if (_urlStore != null) _urlStore.clear(),
      if (_pipePipeSource != null) _pipePipeSource.forgetResolvedStreams(),
    ]);
  }

  /// Settings: keep (or not) the YouTube visitor session across launches.
  /// Turning it off also deletes the stored one.
  Future<void> setRememberSession(bool value) async {
    _client.persistSession = value;
    if (!value) await InnerTubeClient.clearStoredSession();
  }

  /// Settings > "Your data": forget the YouTube visitor session now.
  Future<void> forgetSession() => _client.forgetSession();

  @override
  void dispose() {
    _client.close();
    _streamServer.close();
    _pipePipeSource?.dispose();
    _directory?.close();
    _explode?.close();
  }
}

/// Every public instance tried for a track was down (set aside), none just
/// unable to play that song.
class _InstancesDown extends StreamUnavailableException {
  const _InstancesDown(super.message);
}
