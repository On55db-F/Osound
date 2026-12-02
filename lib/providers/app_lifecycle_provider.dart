// =============================================================================
// Tracks whether the app is in the foreground or background.
//
// Used to cut "decorative" streams (playback position for the progress
// bar) when the UI isn't visible: music keeps playing, but no Dart timer
// wakes the CPU up for nothing.
// =============================================================================

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appInForegroundProvider =
    NotifierProvider<AppForegroundNotifier, bool>(AppForegroundNotifier.new);

class AppForegroundNotifier extends Notifier<bool> {
  @override
  bool build() {
    final listener = AppLifecycleListener(
      onStateChange: (s) => state = s == AppLifecycleState.resumed,
    );
    ref.onDispose(listener.dispose);
    return true;
  }
}
