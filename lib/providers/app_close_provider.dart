// =============================================================================
// Wires the app close behavior (core/app_close.dart) to the app lifecycle
// and the player. Created once by OsoundApp.
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_close.dart';
import '../core/diagnostics.dart';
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
      // Android: close the window too, so the system reclaims the app. iOS
      // forbids it; the app is suspended once the player is released.
      if (defaultTargetPlatform == TargetPlatform.android) {
        await SystemNavigator.pop();
      }
    },
  );
  final listener = AppLifecycleListener(onStateChange: controller.onLifecycle);
  final playing = handler.playbackState
      .map((s) => s.playing)
      .distinct()
      .listen(controller.onPlaying);
  ref.onDispose(() {
    listener.dispose();
    playing.cancel();
    controller.dispose();
  });
  return controller;
});
