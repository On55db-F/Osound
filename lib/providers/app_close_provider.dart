// =============================================================================
// Wires the app close behavior (core/app_close.dart) to the app lifecycle
// and the player. Created once by OsoundApp.
//
// Computers: "out of sight" means the window is minimized (or hidden on
// macOS), not the app lifecycle, which also reports a window that is merely
// covered by another one. The close button follows the setting:
//  - idle (default): music playing => the window is minimized (hidden on
//    macOS, the Dock icon brings it back) and the music goes on; nothing
//    playing => Osound quits;
//  - windowClosed and leaveScreen: Osound quits, music included.
// =============================================================================

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter/widgets.dart' show AppLifecycleListener, AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../audio/osound_audio_handler.dart';
import '../core/app_close.dart';
import '../core/desktop.dart';
import '../core/diagnostics.dart';
import '../data/settings/app_settings.dart';
import 'core_providers.dart';

final appCloseProvider = Provider<AppCloseController>((ref) {
  final settings = ref.read(appSettingsProvider);
  final handler = ref.read(audioHandlerProvider);
  handler.closeBehavior = settings.closeBehavior;

  final controller = AppCloseController(
    behavior: () => settings.closeBehavior,
    shutdown: () async {
      diag.log('Osound s\'arrête (réglage « en arrière-plan » : '
          '${settings.closeBehavior.name})');
      await handler.stop();
      if (isDesktop) {
        await quitDesktopApp();
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        // Android: close the window too, so the system reclaims the app.
        // iOS forbids it; the app is suspended once the player is released.
        await SystemNavigator.pop();
      }
    },
  );
  final playing = handler.playbackState
      .map((s) => s.playing)
      .distinct()
      .listen(controller.onPlaying);

  if (isDesktop) {
    final window = _DesktopWindow(controller, handler, () => settings.closeBehavior);
    window.attach();
    ref.onDispose(window.detach);
  } else {
    final listener = AppLifecycleListener(onStateChange: controller.onLifecycle);
    ref.onDispose(listener.dispose);
  }
  ref.onDispose(() {
    playing.cancel();
    controller.dispose();
  });
  return controller;
});

/// The window of the computer version, seen as the app's "screen".
class _DesktopWindow with WindowListener {
  _DesktopWindow(this._controller, this._handler, this._behavior);

  final AppCloseController _controller;
  final OsoundAudioHandler _handler;
  final CloseBehavior Function() _behavior;

  void attach() {
    windowManager.addListener(this);
    // The close button is handled below instead of closing right away.
    windowManager.setPreventClose(true).ignore();
  }

  void detach() => windowManager.removeListener(this);

  @override
  void onWindowClose() async {
    final keepPlaying =
        _behavior() == CloseBehavior.idle && _handler.playbackState.value.playing;
    if (!keepPlaying) {
      diag.log('Fenêtre fermée : Osound se ferme');
      await _handler.stop();
      await quitDesktopApp();
      return;
    }
    diag.log('Fenêtre fermée pendant la lecture : la musique continue');
    if (Platform.isMacOS) {
      // macOS habit: the window disappears, the Dock icon brings it back.
      await windowManager.hide();
      _controller.onLifecycle(AppLifecycleState.hidden);
    } else {
      // Stays in the taskbar, so it can be found again.
      await windowManager.minimize();
    }
  }

  @override
  void onWindowMinimize() => _controller.onLifecycle(AppLifecycleState.hidden);

  @override
  void onWindowRestore() => _controller.onLifecycle(AppLifecycleState.resumed);

  @override
  void onWindowFocus() => _controller.onLifecycle(AppLifecycleState.resumed);
}
