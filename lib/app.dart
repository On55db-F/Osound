// =============================================================================
// Root widget of the app.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'providers/core_providers.dart';
import 'ui/shell/app_shell.dart';

class OsoundApp extends ConsumerWidget {
  const OsoundApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reduceMotion = ref.watch(reduceMotionProvider);
    return MaterialApp(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      theme: OsoundTheme.dark(),
      darkTheme: OsoundTheme.dark(),
      themeMode: ThemeMode.dark,
      // "Réduire les animations" (Settings) works like the system setting:
      // every animation in the app reads MediaQuery.disableAnimations.
      builder: (context, child) {
        if (!reduceMotion) return child!;
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        );
      },
      home: const AppShell(),
    );
  }
}
