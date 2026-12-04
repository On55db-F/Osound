import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../models/track.dart';
import '../music_source.dart';

class PipePipeSource implements MusicSource {
  PipePipeSource({
    MethodChannel? channel,
    this.cacheTtl = const Duration(hours: 5, minutes: 50),
  }) : _channel = channel ?? const MethodChannel('osound/extractor');

  final MethodChannel _channel;
  final Duration cacheTtl;

  /// Cache mémoire des flux résolus par `trackId`.
  final Map<String, ResolvedStream> _streamCache = {};

  /// Stratégies / clients ayant échoué récemment par `trackId`.
  final Map<String, Set<String>> _failedStrategiesByTrack = {};

  /// Compteur de serveurs/stratégies jugés fonctionnels.
  int _workingServers = 1;

  bool get _isAndroidSupported => !kIsWeb && Platform.isAndroid;

  @override
  String get name => 'PipePipe (PoToken)';

  @override
  int get workingServers => _workingServers;

  @override
  Future<List<Track>> search(String query) async {
    if (!_isAndroidSupported || query.trim().isEmpty) {
      return const [];
    }

    final raw = await _channel.invokeMethod<List<dynamic>>(
      'search',
      {'query': query},
    );

    if (raw == null) return const [];
    return raw
        .whereType>()
        .map((item) => _mapToTrack(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Future<ResolvedStream> resolveStream(
    String trackId, {
    bool prefetch = false,
  }) async {
    if (!_isAndroidSupported) {
      throw UnsupportedError(
        'PipePipeSource via MethodChannel n\'est disponible que sur Android.',
      );
    }

    final cached = _streamCache[trackId];
    if (cached != null && !cached.isExpired) {
      return cached;
    }

    final excludedStrategies =
        (_failedStrategiesByTrack[trackId] ?? const <String>{}).toList();

    Map<dynamic, dynamic>? payload;
    try {
      payload = await _channel.invokeMethod>(
        'resolveStream',
        {
          'trackId': trackId,
          'prefetch': prefetch,
          'excludedStrategies': excludedStrategies,
        },
      );
    } on PlatformException catch (e) {
      // Si le PoToken est rejeté ou expiré, on tente un refresh unique puis un nouvel essai.
      if (_looksLikeTokenError(e)) {
        await refreshPoToken(force: true);
        payload = await _channel.invokeMethod>(
          'resolveStream',
          {
            'trackId': trackId,
            'prefetch': prefetch,
            'excludedStrategies': excludedStrategies,
          },
        );
      } else {
        rethrow;
      }
    }

    if (payload == null) {
      throw StateError('Réponse vide de l\'extracteur PipePipe pour $trackId');
    }

    final map = Map<String, dynamic>.from(payload);
    final urlString = map['url'] as String?;
    if (urlString == null || urlString.isEmpty) {
      throw StateError('Aucune URL audio retournée pour $trackId');
    }

    final expiresAtMs = map['expiresAtMs'] as int?;
    final resolved = ResolvedStream(
      url: Uri.parse(urlString),
      headers: _mapHeaders(map['headers']),
      mimeType: map['mimeType'] as String?,
      bitrate: map['bitrate'] as int?,
      expiresAt: expiresAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(expiresAtMs)
          : DateTime.now().add(cacheTtl),
      contentLength: map['contentLength'] as int?,
      strategy: (map['strategy'] as String?) ?? 'pipepipe_potoken',
      loudnessDb: (map['loudnessDb'] as num?)?.toDouble(),
      origin: map['origin'] as String?,
    );

    _streamCache[trackId] = resolved;
    _workingServers = (map['workingServers'] as int?) ?? 1;
    return resolved;
  }

  @override
  Future<({String name, List<Track> tracks})> playlist(String playlistId) async {
    if (!_isAndroidSupported) {
      return (name: playlistId, tracks: const <Track>[]);
    }

    final raw = await _channel.invokeMethod>(
      'playlist',
      {'playlistId': playlistId},
    );

    if (raw == null) {
      return (name: playlistId, tracks: const <Track>[]);
    }

    final playlistName = (raw['name'] as String?) ?? playlistId;
    final rawTracks = (raw['tracks'] as List<dynamic>?) ?? const [];
    final tracks = rawTracks
        .whereType>()
        .map((item) => _mapToTrack(Map<String, dynamic>.from(item)))
        .toList();

    return (name: playlistName, tracks: tracks);
  }

  @override
  Future<List<Track>> related(String trackId) async {
    if (!_isAndroidSupported) {
      return const [];
    }

    final raw = await _channel.invokeMethod<List<dynamic>>(
      'related',
      {'trackId': trackId},
    );

    if (raw == null) return const [];
    return raw
        .whereType>()
        .map((item) => _mapToTrack(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  void invalidate(
    String trackId, {
    String? failedStrategy,
    ResolvedStream? failed,
    Object? error,
  }) {
    _streamCache.remove(trackId);

    final strategyToSkip = failedStrategy ?? failed?.strategy;
    if (strategyToSkip != null && strategyToSkip.isNotEmpty) {
      _failedStrategiesByTrack
          .putIfAbsent(trackId, () => <String>{})
          .add(strategyToSkip);
    }

    if (error != null && _workingServers > 1) {
      _workingServers -= 1;
    }
  }

  @override
  Future<void> forgetResolvedStreams() async {
    _streamCache.clear();
    _failedStrategiesByTrack.clear();
  }

  @override
  void dispose() {
    _streamCache.clear();
    _failedStrategiesByTrack.clear();
  }

  Future<void> refreshPoToken({bool force = true}) async {
    if (!_isAndroidSupported) return;
    await _channel.invokeMethod<void>('refreshPoToken', {'force': force});
  }

  bool _looksLikeTokenError(PlatformException e) {
    final msg = '${e.code} ${e.message ?? ''}'.toLowerCase();
    return msg.contains('403') ||
        msg.contains('token') ||
        msg.contains('potoken') ||
        msg.contains('botguard');
  }

  Map<String, String> _mapHeaders(dynamic rawHeaders) {
    if (rawHeaders is! Map) return const {};
    final result = <String, String>{};
    rawHeaders.forEach((key, value) {
      if (key != null && value != null) {
        result[key.toString()] = value.toString();
      }
    });
    return result;
  }

  Track _mapToTrack(Map<String, dynamic> json) {
    // Adaptez ce mapping selon le constructeur exact de votre modèle `Track`
    // dans `lib/models/track.dart`.
    return Track.fromJson(json);
  }
}
