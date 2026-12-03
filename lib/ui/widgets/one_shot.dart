// =============================================================================
// One-shot micro-animations that answer a tap.
//
// [OneShotOnChange] runs a single short animation (a few hundred
// milliseconds) when its value changes, then its controller stops: nothing
// runs while the screen is still, so no frame is drawn and the GPU can
// sleep. Drawn with Flutter's own transforms: no asset, no download.
//
// With reduced motion (the system setting or "Réduire les animations") the
// animation is skipped entirely.
// =============================================================================

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/motion.dart';

class OneShotOnChange<T> extends StatefulWidget {
  const OneShotOnChange({
    super.key,
    required this.value,
    required this.builder,
    required this.child,
    this.duration = Motion.medium,
    this.when,
  });

  /// The animation runs once each time this changes (not on first build).
  final T value;

  /// Only run for some changes (e.g. a heart only pops when liked).
  final bool Function(T previous, T next)? when;

  /// Draws [child] at progress t (0 → 1). Called with t = 0 when idle, which
  /// must draw the child unchanged.
  final Widget Function(double t, Widget child) builder;

  final Widget child;
  final Duration duration;

  @override
  State<OneShotOnChange<T>> createState() => _OneShotOnChangeState<T>();
}

class _OneShotOnChangeState<T> extends State<OneShotOnChange<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration)
        ..addStatusListener((status) {
          // Back to idle (t = 0) once done.
          if (status == AnimationStatus.completed) _controller.value = 0;
        });

  @override
  void didUpdateWidget(OneShotOnChange<T> old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    if (widget.when != null && !widget.when!(old.value, widget.value)) return;
    if (context.reduceMotion) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) =>
            widget.builder(Motion.curve.transform(_controller.value), child!),
      );
}

/// Pop: grows a little and settles back (like heart).
Widget popTransform(double t, Widget child) =>
    Transform.scale(scale: 1 + 0.35 * math.sin(math.pi * t), child: child);

/// Cross-over: the icon flattens, flips upside down and opens back up, so
/// two crossing arrows swap places and return (shuffle).
Widget crossOverTransform(double t, Widget child) {
  final c = math.cos(2 * math.pi * t);
  // Never quite flat, so the icon stays visible in the middle.
  final scaleY = c.sign * math.max(c.abs(), 0.12);
  return Transform(
    alignment: Alignment.center,
    transform: Matrix4.diagonal3Values(1, t == 0 ? 1 : scaleY, 1),
    child: child,
  );
}
