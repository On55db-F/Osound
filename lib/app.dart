// =============================================================================
// Widget racine de l'application.
// =============================================================================

import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'ui/shell/app_shell.dart';

class OsoundApp extends StatelessWidget {
  const OsoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      theme: OsoundTheme.dark(),
      darkTheme: OsoundTheme.dark(),
      themeMode: ThemeMode.dark,
      home: const AppShell(),
    );
  }
}
