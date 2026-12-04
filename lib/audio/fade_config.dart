// =============================================================================
// Smooth transitions settings (Settings > Sound > Transitions): crossfade
// between songs and gentle fades on play, pause and skip. Applied by
// OsoundAudioHandler.
// =============================================================================

import 'package:flutter/foundation.dart';

@immutable
class FadeConfig {
  const FadeConfig({
    this.crossfade = true,
    this.crossfadeSeconds = defaultCrossfadeSeconds,
    this.smoothControls = true,
    this.controlFadeMs = defaultControlFadeMs,
  });

  /// The end of a song blends into the next one.
  final bool crossfade;

  /// Length of the crossfade.
  final int crossfadeSeconds;

  /// Gentle fade in/out on play, pause and skip instead of a cut.
  final bool smoothControls;

  /// Length of those fades.
  final int controlFadeMs;

  static const crossfadeChoices = [2, 4, 6, 8, 10, 12];
  static const defaultCrossfadeSeconds = 6;
  static const controlFadeChoices = [150, 300, 500, 800];
  static const defaultControlFadeMs = 300;

  Duration get crossfadeLength => Duration(seconds: crossfadeSeconds);
  Duration get controlFade => Duration(milliseconds: controlFadeMs);
}
