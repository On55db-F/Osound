// =============================================================================
// Suivi du premier plan / arrière-plan de l'app.
//
// Sert à couper les flux "décoratifs" (position de lecture pour la barre de
// progression) quand l'UI n'est pas visible : la musique continue, mais plus
// aucun timer Dart ne réveille le CPU pour rien.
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
