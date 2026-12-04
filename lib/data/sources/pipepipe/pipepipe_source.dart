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

  /// Nombre de stratégies/serveurs jugés fonctionnels récemment.
  int _workingServers = 1;

  bool get _isAndroidSupported => !kIsWeb && Platform.isAndroid;

  @override
  String get name => 'PipePipe';

  @override
  int get workingServers => _workingServers;

  @override
  Future<List<Track>> search(String query) async {
    if (!_isAndroidSupported || query.trim().isEmpty) {
      return const [];
    }

    final raw = await _channel.invokeListMethod>(
      'search',
      {'query': query.trim()},
    );

    if (raw == null || raw.isEmpty) return const [];
    return _parseTrackList(raw);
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

    Map<String, dynamic>? payload;
    try {
      payload = await _channel.invokeMapMethod<String, dynamic>(
        'resolveStream',
        {
          'trackId': trackId,
          'prefetch': prefetch,
          'excludedStrategies': excludedStrategies,
        },
      );
    } on PlatformException catch (e) {
      // En préchargement (prefetch), on évite de forcer un renouvellement lourd
      // de PoToken : si la piste est jouée, une résolution complète aura lieu.
      if (!prefetch && _looksLikeTokenError(e)) {
        await refreshPoToken(force: true);
        payload = await _channel.invokeMapMethod<String, dynamic>(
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

    final urlString = (payload['url'] as String?)?.trim();
    if (urlString == null || urlString.isEmpty) {
      throw StateError('Aucune URL audio retournée pour $trackId');
    }

    final parsedUri = Uri.tryParse(urlString);
    if (parsedUri == null || !parsedUri.hasScheme) {
      throw StateError('URL audio invalide retournée pour $trackId : $urlString');
    }

    final expiresAtMs = _toInt(payload['expiresAtMs']);
    final resolved = ResolvedStream(
      url: parsedUri,
      headers: _mapHeaders(payload['headers']),
      mimeType: payload['mimeType'] as String?,
      bitrate: _toInt(payload['bitrate']),
      expiresAt: expiresAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(expiresAtMs)
          : DateTime.now().add(cacheTtl),
      contentLength: _toInt(payload['contentLength']),
      strategy: (payload['strategy'] as String?) ?? 'pipepipe_potoken',
      loudnessDb: (payload['loudnessDb'] as num?)?.toDouble(),
      origin: (payload['origin'] as String?) ?? 'pipepipe',
    );

    _streamCache[trackId] = resolved;
    _workingServers = (_toInt(payload['workingServers']) ?? 1).clamp(0, 99);
    return resolved;
  }

  @override
  Future<({String name, List<Track> tracks})> playlist(String playlistId) async {
    if (!_isAndroidSupported) {
      return (name: playlistId, tracks: const <Track>[]);
    }

    final raw = await _channel.invokeMapMethod<String, dynamic>(
      'playlist',
      {'playlistId': playlistId},
    );

    if (raw == null) {
      return (name: playlistId, tracks: const <Track>[]);
    }

    final playlistName = (raw['name'] as String?) ?? playlistId;
    final rawTracks = (raw['tracks'] as List<dynamic>?) ?? const [];
    final tracks = _parseTrackList(rawTracks);

    return (name: playlistName, tracks: tracks);
  }

  @override
  Future<List<Track>> related(String trackId) async {
    if (!_isAndroidSupported) {
      return const [];
    }

    final raw = await _channel.invokeListMethod>(
      'related',
      {'trackId': trackId},
    );

    if (raw == null || raw.isEmpty) return const [];
    return _parseTrackList(raw);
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
    if (strategyToSkip != null && strategyToSkip.trim().isNotEmpty) {
      _failedStrategiesByTrack
          .putIfAbsent(trackId, () => <String>{})
          .add(strategyToSkip.trim());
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

  Future<void> setManualPoToken({
    required String visitorData,
    required String poToken,
  }) async {
    if (!_isAndroidSupported) return;
    await _channel.invokeMethod<bool>('setManualPoToken', {
      'visitorData': visitorData,
      'poToken': poToken,
    });
    await forgetResolvedStreams();
  }

  bool _looksLikeTokenError(PlatformException e) {
    final msg = '${e.code} ${e.message ?? ''} ${e.details ?? ''}'.toLowerCase();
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

  List<Track> _parseTrackList(List<dynamic> rawList) {
    return rawList
        .whereType>()
        .map((item) => Map<String, dynamic>.from(item))
        .where((map) => (map['id'] as String?)?.trim().isNotEmpty == true)
        .map(_mapToTrack)
        .toList();
  }

  Track _mapToTrack(Map<String, dynamic> json) {
    final durationMs = _toInt(json['durationMs']) ?? _toInt(json['duration']);
    final normalized = <String, dynamic>{
      'id': (json['id'] as String).trim(),
      'title': (json['title'] as String?) ?? '',
      'artist': (json['artist'] as String?) ?? '',
      'album': json['album'] as String?,
      'thumbnailUrl': json['thumbnailUrl'] as String?,
      'durationMs': durationMs,
    };
    return Track.fromMap(normalized);
  }

  int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
