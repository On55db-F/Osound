// =============================================================================
// Launch screen.
//
// Startup sequence:
//  1. The system shows the NATIVE launch screen at once (logo on the app
//     background: android/app/src/main/res, ios/Runner/Base.lproj).
//  2. Flutter's very first frame is [SplashScreen]: the same logo at the
//     same place, plus "By On55db" and the version under it. No work is
//     waiting in front of it: it is drawn before storage, audio and the
//     music source are set up.
//  3. That setup ([OsoundBoot.start]) runs meanwhile. As soon as it is done
//     the app is built under the splash, which fades out (a quarter of a
//     second). The splash stays at least [kSplashMinVisible] so the text can
//     be read; on most phones setup takes about that long anyway, so it
//     adds little or nothing to the startup time.
//
// Nothing loops: the only animations are a one-shot fade-in of the text and
// the final fade-out. With reduced motion both are instant.
// =============================================================================

import 'package:flutter/widgets.dart';

import '../../core/app_version.dart';
import '../../core/diagnostics.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import 'osound_logo.dart';

/// Shortest time the splash is shown, counted from Flutter's first frame.
const kSplashMinVisible = Duration(milliseconds: 350);

/// Root widget during startup: shows [SplashScreen] while [start] builds the
/// app, then fades into it.
class OsoundBoot extends StatefulWidget {
  const OsoundBoot({super.key, required this.start});

  /// Sets everything up and returns the app's root widget.
  final Future<Widget> Function() start;

  @override
  State<OsoundBoot> createState() => _OsoundBootState();
}

class _OsoundBootState extends State<OsoundBoot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: Motion.medium,
    value: 1,
  );
  final _shown = Stopwatch()..start();

  Widget? _app;
  Object? _error;
  bool _splashGone = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final Widget app;
    try {
      app = await widget.start();
    } catch (e, stack) {
      diag.error('Démarrage impossible : $e');
      diag.log(
        '   ${stack.toString().split('\n').take(6).join(' | ')}',
        error: true,
      );
      if (mounted) setState(() => _error = e);
      return;
    }
    final wait = kSplashMinVisible - _shown.elapsed;
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    if (!mounted) return;
    setState(() => _app = app);

    final reduce = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    if (reduce) {
      _fade.value = 0;
    } else {
      await _fade.animateTo(0, curve: Curves.easeOut);
    }
    if (mounted) setState(() => _splashGone = true);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_app != null)
            KeyedSubtree(key: const ValueKey('app'), child: _app!),
          if (!_splashGone)
            KeyedSubtree(
              key: const ValueKey('splash'),
              // Touches go to the app as soon as it is there.
              child: IgnorePointer(
                ignoring: _app != null,
                child: FadeTransition(
                  opacity: _fade,
                  child: SplashScreen(error: _error),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Logo centered (exactly where the native launch screen draws it), with
/// "By On55db" and the version under it.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.error});

  /// Set when startup failed: shown instead of the version.
  final Object? error;

  static const logoSize = 96.0;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: OsoundTheme.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final center = constraints.maxHeight / 2;
          return Stack(
            children: [
              const Center(child: OsoundLogo(size: logoSize)),
              Positioned(
                left: 24,
                right: 24,
                top: center + logoSize / 2 + 20,
                child: _FadeIn(
                  child: DefaultTextStyle(
                    style: const TextStyle(
                      color: Color(0x99FFFFFF),
                      fontSize: 13,
                      letterSpacing: 0.4,
                      decoration: TextDecoration.none,
                    ),
                    textAlign: TextAlign.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('By On55db'),
                        const SizedBox(height: 4),
                        Text(
                          error == null
                              ? 'v$kAppVersion'
                              // Settings may not be readable here: the
                              // phone's language is used.
                              : '${l10nFor(deviceLanguage()).startupFailed}'
                                    '\n\n$error',
                          style: TextStyle(
                            color: error == null
                                ? const Color(0x61FFFFFF)
                                : const Color(0xFFFF8A80),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One-shot fade-in (the logo is already on screen from the native splash;
/// only the text is new).
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1 : 0, end: 1),
      duration: Motion.short,
      builder: (_, opacity, child) => Opacity(opacity: opacity, child: child),
      child: child,
    );
  }
}
