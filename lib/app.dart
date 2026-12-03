// =============================================================================
// Root widget of the app.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'l10n/l10n.dart';
import 'providers/app_close_provider.dart';
import 'providers/core_providers.dart';
import 'ui/language/language_screen.dart';
import 'ui/shell/app_shell.dart';

class OsoundApp extends ConsumerWidget {
  const OsoundApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reduceMotion = ref.watch(reduceMotionProvider);
    // Battery: stop Osound once out of sight, as set in Settings.
    ref.watch(appCloseProvider);
    // No language yet (first launch): the language screen comes first, in the
    // phone's language when Osound has it.
    final chosen = ref.watch(languageProvider);
    final language = chosen ?? deviceLanguage();
    currentL10n = l10nFor(language);
    return MaterialApp(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      theme: OsoundTheme.dark(),
      darkTheme: OsoundTheme.dark(),
      themeMode: ThemeMode.dark,
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      // "Réduire les animations" (Settings) works like the system setting:
      // every animation in the app reads MediaQuery.disableAnimations.
      builder: (context, child) {
        if (!reduceMotion) return child!;
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        );
      },
      home: chosen == null ? const LanguageScreen() : const AppShell(),
    );
  }
}
