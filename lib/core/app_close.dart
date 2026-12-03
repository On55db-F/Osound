// =============================================================================
// App close behavior (Settings > Battery > "In the background").
//
//  - Default ([CloseBehavior.idle]): when Osound is in the background and
//    nothing plays, it stops after 5 minutes. Playing again, or coming back
//    to the app, cancels the countdown.
//  - [CloseBehavior.windowClosed]: Osound stops completely when its window
//    is closed (swiped away from the recent apps), even with music playing.
//    Handled by OsoundAudioHandler.onTaskRemoved.
//  - [CloseBehavior.leaveScreen]: Osound stops as soon as it leaves the
//    screen (home button, another app, screen turned off), music included.
//
// "Stops" means: the player is released (no network, no wake lock, the
// playback service leaves the foreground), then on Android the window is
// closed too, so the system can reclaim the whole app. iOS doesn't let an
// app close itself: it is suspended by the system once the player is
// released, which uses no battery either.
//
// The timer is a single Dart Timer armed only while in the background with
// nothing playing: no polling.
// =============================================================================

import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleState;

import '../data/settings/app_settings.dart';

class AppCloseController {
  AppCloseController({
    required this.behavior,
    required this.shutdown,
    this.idleDelay = const Duration(minutes: 5),
  });

  /// Read at each event, so a change in Settings applies right away.
  final CloseBehavior Function() behavior;

  /// Stops the app (player released, window closed where possible).
  final Future<void> Function() shutdown;

  final Duration idleDelay;

  bool _foreground = true;
  bool _playing = false;
  bool _shutDown = false;
  Timer? _idleTimer;

  /// True while the idle countdown runs (tests, diagnostics).
  bool get countingDown => _idleTimer?.isActive ?? false;

  void onLifecycle(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _foreground = true;
        _shutDown = false;
      // inactive: notification shade, incoming call overlay… still on screen.
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _foreground = false;
        if (behavior() == CloseBehavior.leaveScreen) {
          _stop();
          return;
        }
      case AppLifecycleState.detached:
        // The window is gone (Android: activity destroyed).
        _foreground = false;
        if (behavior() == CloseBehavior.windowClosed) {
          _stop();
          return;
        }
    }
    _update();
  }

  void onPlaying(bool playing) {
    _playing = playing;
    _update();
  }

  /// Settings changed.
  void refresh() => _update();

  void _update() {
    final shouldCount =
        !_foreground && !_playing && !_shutDown && behavior() == CloseBehavior.idle;
    if (!shouldCount) {
      _idleTimer?.cancel();
      _idleTimer = null;
    } else {
      _idleTimer ??= Timer(idleDelay, _stop);
    }
  }

  void _stop() {
    _idleTimer?.cancel();
    _idleTimer = null;
    if (_shutDown) return;
    _shutDown = true;
    unawaited(shutdown());
  }

  void dispose() {
    _idleTimer?.cancel();
    _idleTimer = null;
  }
}
