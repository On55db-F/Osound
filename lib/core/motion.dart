// =============================================================================
// Animation durations, in one place, and the "reduce motion" switch.
//
// Every animation in the app is short and one-shot (it runs once after a
// tap or a change, then stops): no looping animation, so nothing keeps the
// GPU awake while the screen shows still content.
//
// Reduced motion: the system "remove animations" setting or the
// "Réduire les animations" switch in Settings both end up in
// MediaQuery.disableAnimations (see OsoundApp), and [motion] then returns
// Duration.zero: changes are instant and no frame is drawn for them.
// =============================================================================

import 'package:flutter/widgets.dart';

/// Standard durations (Material 3 "short" and "medium" ranges).
class Motion {
  Motion._();

  /// Small changes: icons, text swaps, buttons.
  static const short = Duration(milliseconds: 180);

  /// Larger moves: tab switch, sheet, mini-player appearing.
  static const medium = Duration(milliseconds: 260);

  /// Color changes that follow the artwork.
  static const color = Duration(milliseconds: 450);

  /// Default curve: fast start, soft landing.
  static const Curve curve = Curves.easeOutCubic;
}

extension MotionContext on BuildContext {
  /// True when animations should be skipped (system or app setting).
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;

  /// [duration], or zero when animations are reduced.
  Duration motion(Duration duration) => reduceMotion ? Duration.zero : duration;
}
