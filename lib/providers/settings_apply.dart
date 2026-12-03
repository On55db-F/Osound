// =============================================================================
// Applies the saved settings to what is already running (player, cache,
// close behavior, display), right after a change in the Settings screen, a
// preset or a reset. Saving is done by AppSettings; this only pushes the
// values to the live objects.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_close_provider.dart';
import 'core_providers.dart';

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
