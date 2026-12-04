import '../../../audio/audio_quality.dart';
import '../../settings/app_settings.dart';
import '../music_source.dart';
import 'pipepipe_source.dart';
import '../stream_server/instance_directory.dart';
import '../stream_server/stream_server_client.dart';

class PipePipeStreamResolver {
  PipePipeStreamResolver({
    required this.settings,
    required this.pipePipeSource,
    InstanceDirectory? directory,
    StreamServerClient? serverClient,
  })  : _directory = directory ?? InstanceDirectory(settings),
        _serverClient = serverClient ?? StreamServerClient();

  final AppSettings settings;
  final PipePipeSource pipePipeSource;
  final InstanceDirectory _directory;
  final StreamServerClient _serverClient;

  /// Résout un flux audio en passant par PipePipe en priorité si le mode
  /// `StreamServerMode.pipepipe` est actif, puis en repli sur les instances
  /// publiques Invidious / Piped si PipePipe échoue.
  Future<ResolvedStream> resolveWithFallback(
    String videoId, {
    bool prefetch = false,
    FormatChoice choice = kDefaultFormatChoice,
    bool forceRefreshInstances = false,
  }) async {
    Object? lastError;

    if (settings.streamServerMode == StreamServerMode.pipepipe) {
      try {
        final stream = await pipePipeSource.resolveStream(
          videoId,
          prefetch: prefetch,
        );
        return stream.copyWith(
          strategy: stream.strategy.isEmpty ? 'pipepipe' : stream.strategy,
          origin: stream.origin ?? 'pipepipe',
        );
      } catch (e) {
        lastError = e;
      }
    }

    final instances =
        await _directory.instances(forceRefresh: forceRefreshInstances);
    for (final rawUrl in instances) {
      final base = Uri.tryParse(rawUrl);
      if (base == null) continue;
      try {
        final stream = await _serverClient.resolve(base, videoId, choice: choice);
        await settings.setLastWorkingInstance(rawUrl);
        return stream.copyWith(
          strategy: 'fallback_instance',
          origin: rawUrl,
        );
      } catch (e) {
        lastError = e;
      }
    }

    throw StateError(
      'Impossible de résoudre le flux pour $videoId (${lastError ?? 'aucune source disponible'})',
    );
  }

  void close() {
    _directory.close();
    _serverClient.close();
  }
}
