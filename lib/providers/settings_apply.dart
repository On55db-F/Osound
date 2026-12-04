// =============================================================================
// Applies the saved settings to what is already running (player, cache,
// close behavior, display), right after a change in the Settings screen, a
// preset or a reset. Saving is done by AppSettings; this only pushes the
// values to the live objects.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/security.dart';
import '../data/sources/innertube/innertube_music_source.dart';

import 'app_close_provider.dart';
import 'core_providers.dart';
import 'theme_providers.dart';

/// Pushes the sound settings (normalization, equalizer, limiter) to the
/// player.
Future<void> applySoundSettings(WidgetRef ref) =>
    ref.read(audioHandlerProvider).setSound(ref.read(appSettingsProvider).soundConfig);

/// Pushes the close behavior to the player and the close controller.
void applyCloseBehavior(WidgetRef ref) {
  ref.read(audioHandlerProvider).closeBehavior =
      ref.read(appSettingsProvider).closeBehavior;
  ref.read(appCloseProvider).refresh();
}

/// The audio quality changed: resolved stream addresses are forgotten so the
/// next track picks its format again.
Future<void> applyAudioQuality(WidgetRef ref) =>
    ref.read(musicSourceProvider).forgetResolvedStreams();

/// Everything a preset can change.
Future<void> applyPresetSettings(WidgetRef ref) async {
  final settings = ref.read(appSettingsProvider);
  await applySoundSettings(ref);
  applyCloseBehavior(ref);
  await applyAudioQuality(ref);
  ref.read(audioHandlerProvider).prefetchNextHead = settings.prefetchNext;
  final cache = ref.read(audioCacheProvider)
    ..maxBytes = settings.audioCacheLimitMb * 1024 * 1024;
  await cache.trim();
  ref.read(reduceMotionProvider.notifier).reload();
}

/// Every saved setting, after a reset or a restored backup: the library
/// rules, the player, the cache, the screen protection, the YouTube session
/// and the display. The language is applied by its own provider.
Future<void> applyAllSettings(WidgetRef ref) async {
  final settings = ref.read(appSettingsProvider);
  ref.read(libraryRepositoryProvider)
    ..recordHistory = settings.keepHistory
    ..maxRecents = settings.historySize;
  await ref.read(libraryRepositoryProvider).trimRecents();
  await setPrivateScreen(settings.privateScreen);
  await applyPresetSettings(ref);
  ref.read(audioHandlerProvider)
    ..infinitePlay = settings.infinitePlay
    ..fades = settings.fadeConfig;
  ref.read(themeConfigProvider.notifier).reload();
  final source = ref.read(musicSourceProvider);
  if (source is InnerTubeMusicSource) {
    await source.setRememberSession(settings.rememberYouTubeSession);
  }
}
