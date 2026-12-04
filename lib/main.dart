// =============================================================================
// Osound entry point.
//
// The launch screen is drawn first (lib/ui/splash/splash_screen.dart):
// runApp is called right away with [OsoundBoot], and the setup below runs
// while the splash is on screen, then the app fades in.
//
// Setup order ([_start]):
//  1. Hive (local storage) + opening the boxes;
//  2. audio session ("music" category: handles incoming calls, other
//     apps, Siri/Assistant…);
//  3. on-disk audio cache;
//  4. music source (behind the MusicSource interface);
//  5. AudioService.init: creates THE single handler, wired to the Android
//     MediaSession / iOS Control Center / computer media controls;
//  6. ProviderScope with the injected singletons.
// =============================================================================

import 'dart:async';
import 'dart:io' show File, HttpException, Platform;

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'ui/splash/osound_logo.dart';
import 'ui/splash/splash_screen.dart';
import 'audio/audio_quality.dart';
import 'audio/osound_audio_handler.dart';
import 'core/desktop.dart';
import 'core/diagnostics.dart';
import 'core/security.dart';
import 'data/cache/audio_cache.dart';
import 'data/cache/loudness_store.dart';
import 'data/cache/stream_url_store.dart';
import 'data/local/local_library.dart';
import 'data/models/track.dart';
import 'data/repositories/library_repository.dart';
import 'data/settings/app_settings.dart';
import 'data/sources/innertube/innertube_music_source.dart';
import 'data/sources/music_source.dart';
import 'data/sources/pipepipe/pipepipe_source.dart';
import 'l10n/l10n.dart';
import 'providers/core_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Release builds: debugPrint does nothing (no logcat writes, no
  // throttling timer). The 🐞 log is unaffected.
  if (kReleaseMode) debugPrint = (String? message, {int? wrapWidth}) {};

  // 0. Diagnostics: previous run's log + why the app stopped last time,
  //    and every uncaught Dart error goes to the log from now on.
  final diagnosticsReady = diag.init();
  FlutterError.onError = (details) {
    diag.error('Erreur Flutter : ${details.exceptionAsString()}');
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    // just_audio's local proxy reports a short response when our download
    // was aborted on purpose (already logged): not worth a log line.
    if (error is HttpException && error.message.contains('contentLength')) {
      debugPrint('[Diagnostic] proxy closed early: $error');
      return true;
    }
    diag.error('Erreur non gérée : $error');
    diag.log('   ${stack.toString().split('\n').take(6).join(' | ')}', error: true);
    return true; // handled: don't kill the app over a stray async error
  };

  // Portrait only (the player layout is designed for portrait). Not
  // awaited: nothing below depends on it.
  if (!isDesktop) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]).ignore();
  }
  // Computers: libmpv player (Windows, Linux) and the window's size.
  await initDesktop();

  // First frame = the launch screen, before any setup work.
  runApp(OsoundBoot(start: () => _start(diagnosticsReady)));
}

/// Everything the app needs before its first screen. Runs while the splash
/// is shown; returns the app's root widget.
Future<Widget> _start(Future<void> diagnosticsReady) async {
  // 1 to 3 run in parallel: storage, audio session, disk cache.
  // Computers: in the app's own data folder, not in the user's Documents.
  if (isDesktop) {
    Hive.init('${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}osound');
  } else {
    await Hive.initFlutter('osound');
  }
  final (library, settings, urlStore, cache, loudness, local, _) = await (
    LibraryRepository.open(),
    AppSettings.open(),
    StreamUrlStore.open(),
    AudioCache.create(),
    LoudnessStore.open(),
    LocalLibrary.open(),
    AudioSession.instance.then(
        (session) => session.configure(const AudioSessionConfiguration.music())),
  ).wait;
  await diagnosticsReady;

  // User settings that shape the storage (Settings screen).
  cache.maxBytes = settings.audioCacheLimitMb * 1024 * 1024;
  library
    ..recordHistory = settings.keepHistory
    ..maxRecents = settings.historySize;
  // Security layer: hide the app in the recent apps screen if asked.
  if (settings.privateScreen) setPrivateScreen(true).ignore();

  // Texts used outside the screens (notification channel, player errors).
  final texts = currentL10n = l10nFor(settings.language ?? deviceLanguage());

  // 4. Music source.
  // Audio quality is read at each resolution: a change in Settings applies
  // to the next track. WebM/Opus only where the player can play it
  // (ExoPlayer on Android, libmpv on Windows and Linux; not AVPlayer).
  final allowWebm = Platform.isAndroid || Platform.isWindows || Platform.isLinux;
  final pipePipeSource = PipePipeSource();
  final innerTubeSource = InnerTubeMusicSource(
    settings: settings,
    urlStore: urlStore,
    formatChoice: () => (
      quality: effectiveQuality(settings.audioQuality,
          measuredKbps: NetworkSpeed.instance.kbps),
      allowWebm: allowWebm,
    ),
  );

  if (!kIsWeb &&
      Platform.isAndroid &&
      settings.poTokenVisitorData != null &&
      settings.poToken != null) {
    unawaited(pipePipeSource.setManualPoToken(
      visitorData: settings.poTokenVisitorData!,
      poToken: settings.poToken!,
    ));
  }

  final MusicSource source = switch (settings.streamServerMode) {
    StreamServerMode.off => const _DisabledMusicSource(),
    StreamServerMode.pipepipe => _PipePipePrioritySource(
        pipePipe: pipePipeSource,
        fallback: innerTubeSource,
      ),
    StreamServerMode.auto || StreamServerMode.manual => innerTubeSource,
  };

  // 5. Audio handler (Android foreground service / iOS audio / computer
  //    media controls).
  final handler = await AudioService.init<OsoundAudioHandler>(
    builder: () => OsoundAudioHandler(
      source: source,
      cache: cache,
      library: library,
      loudness: loudness,
      local: local,
      sound: settings.soundConfig,
      // Android audio effects only when a feature needs them (see
      // OsoundAudioHandler._equalizer).
      attachEffects: settings.normalization || settings.equalizerEnabled,
    ),
    config: AudioServiceConfig(
      // Computers reuse these two: the Windows media overlay's id, and the
      // Linux MPRIS player name shown by the desktop's media widget.
      androidNotificationChannelId:
          isDesktop ? kDesktopPlayerName : 'org.osound.osound.channel.audio',
      androidNotificationChannelName:
          isDesktop ? kDesktopPlayerName : texts.notificationChannelName,
      androidNotificationChannelDescription: texts.notificationChannelDescription,
      // Referenced by name only: kept in release builds by
      // android/app/src/main/res/raw/keep.xml (otherwise stripped => crash).
      androidNotificationIcon: 'drawable/ic_stat_osound',
      // Notification can't be swiped away during playback…
      androidNotificationOngoing: true,
      // …but when PAUSED, the service leaves the foreground: Android can
      // then put the app to sleep => no wasted power.
      androidStopForegroundOnPause: true,
      // No giant artwork bitmap in memory for the notification.
      artDownscaleWidth: 256,
      artDownscaleHeight: 256,
      preloadArtwork: false,
    ),
  );
  handler
    ..prefetchNextHead = settings.prefetchNext
    ..infinitePlay = settings.infinitePlay
    ..fades = settings.fadeConfig;
  // Osound logo for the notification of songs without artwork (drawn once,
  // in the background).
  unawaited(_notificationArt().then((uri) => handler.fallbackArtUri = uri,
      onError: (Object _) {}));

  return ProviderScope(
    overrides: [
      musicSourceProvider.overrideWithValue(source),
      pipePipeSourceProvider.overrideWithValue(pipePipeSource),
      audioHandlerProvider.overrideWithValue(handler),
      libraryRepositoryProvider.overrideWithValue(library),
      localLibraryProvider.overrideWithValue(local),
      audioCacheProvider.overrideWithValue(cache),
      appSettingsProvider.overrideWithValue(settings),
      streamUrlStoreProvider.overrideWithValue(urlStore),
    ],
    // Riverpod 3 automatically retries providers in error. Disabled here:
    // offline, that would loop requests (radio switched on for nothing).
    // The user retries with the dedicated button.
    retry: (_, _) => null,
    child: const OsoundApp(),
  );
}

/// Tries PipePipe first for stream resolution (and search/playlists/related
/// when supported), falling back seamlessly to [fallback] on error or outside
/// Android.
class _PipePipePrioritySource implements MusicSource {
  _PipePipePrioritySource({
    required this.pipePipe,
    required this.fallback,
  });

  final PipePipeSource pipePipe;
  final MusicSource fallback;

  bool get _canUsePipePipe => !kIsWeb && Platform.isAndroid;

  @override
  String get name => 'PipePipe';

  @override
  int get workingServers =>
      _canUsePipePipe ? pipePipe.workingServers : fallback.workingServers;

  @override
  Future<List<Track>> search(String query) async {
    if (_canUsePipePipe) {
      try {
        final results = await pipePipe.search(query);
        if (results.isNotEmpty) return results;
      } catch (_) {
        // Fallback below.
      }
    }
    return fallback.search(query);
  }

  @override
  Future<ResolvedStream> resolveStream(
    String trackId, {
    bool prefetch = false,
  }) async {
    if (_canUsePipePipe) {
      try {
        final stream = await pipePipe.resolveStream(trackId, prefetch: prefetch);
        return stream.copyWith(
          strategy: stream.strategy.isEmpty ? 'pipepipe' : stream.strategy,
          origin: stream.origin ?? 'pipepipe',
        );
      } catch (e) {
        if (!prefetch) {
          diag.log('PipePipe indisponible pour $trackId, repli : $e');
        }
      }
    }
    return fallback.resolveStream(trackId, prefetch: prefetch);
  }

  @override
  Future<({String name, List<Track> tracks})> playlist(String playlistId) async {
    if (_canUsePipePipe) {
      try {
        final res = await pipePipe.playlist(playlistId);
        if (res.tracks.isNotEmpty) return res;
      } catch (_) {
        // Fallback below.
      }
    }
    return fallback.playlist(playlistId);
  }

  @override
  Future<List<Track>> related(String trackId) async {
    if (_canUsePipePipe) {
      try {
        final items = await pipePipe.related(trackId);
        if (items.isNotEmpty) return items;
      } catch (_) {
        // Fallback below.
      }
    }
    return fallback.related(trackId);
  }

  @override
  void invalidate(
    String trackId, {
    String? failedStrategy,
    ResolvedStream? failed,
    Object? error,
  }) {
    if (failed?.origin == 'pipepipe') {
      pipePipe.invalidate(
        trackId,
        failedStrategy: failedStrategy,
        failed: failed,
        error: error,
      );
    }
    fallback.invalidate(
      trackId,
      failedStrategy: failedStrategy,
      failed: failed,
      error: error,
    );
  }

  @override
  Future<void> forgetResolvedStreams() async {
    await Future.wait([
      pipePipe.forgetResolvedStreams(),
      fallback.forgetResolvedStreams(),
    ]);
  }

  @override
  void dispose() {
    pipePipe.dispose();
    fallback.dispose();
  }
}

/// Source disabled when `StreamServerMode.off` is selected: performs no network
/// extraction requests.
class _DisabledMusicSource implements MusicSource {
  const _DisabledMusicSource();

  @override
  String get name => 'Off';

  @override
  int get workingServers => 0;

  @override
  Future<List<Track>> search(String query) async => const [];

  @override
  Future<ResolvedStream> resolveStream(
    String trackId, {
    bool prefetch = false,
  }) {
    throw StateError('Source audio désactivée (mode Off).');
  }

  @override
  Future<({String name, List<Track> tracks})> playlist(String playlistId) async =>
      (name: playlistId, tracks: const <Track>[]);

  @override
  Future<List<Track>> related(String trackId) async => const [];

  @override
  void invalidate(
    String trackId, {
    String? failedStrategy,
    ResolvedStream? failed,
    Object? error,
  }) {}

  @override
  Future<void> forgetResolvedStreams() async {}

  @override
  void dispose() {}
}

/// The Osound logo as a PNG file in the app's own storage (written on the
/// first launch of this version, then reused).
Future<Uri> _notificationArt() async {
  final dir = await getApplicationSupportDirectory();
  final file = File('${dir.path}/notification_art_v1.png');
  if (!file.existsSync()) {
    await file.writeAsBytes(await renderLogoPng(), flush: true);
  }
  return file.uri;
}
