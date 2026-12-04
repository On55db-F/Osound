// =============================================================================
// Root widget of the app.
// =============================================================================

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'l10n/l10n.dart';
import 'providers/app_close_provider.dart';
import 'providers/core_providers.dart';
import 'providers/theme_providers.dart';
import 'ui/language/language_screen.dart';
import 'ui/shell/app_shell.dart';
import 'ui/theme/theme_image.dart';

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
    // Theme (Settings > General > Theme).
    final palette = ref.watch(themePaletteProvider);
    final picture = palette.transparent ? ref.watch(themeImageProvider).value : null;
    final theme = _themeFor(palette, picture);
    return MaterialApp(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      // Android scrolling everywhere; on computers the mouse can also drag
      // (swipe between tabs, the player sheet), like a finger on a phone.
      scrollBehavior: const OsoundScrollBehavior(),
      theme: theme,
      darkTheme: theme,
      themeMode: palette.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      // "Reduce animations" (Settings) works like the system setting:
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

ThemeData? _lastTheme;
ThemePalette? _lastPalette;
ThemeImage? _lastPicture;

/// Builds the app theme, once per palette and picture.
ThemeData _themeFor(ThemePalette palette, ThemeImage? picture) {
  if (_lastTheme != null && palette == _lastPalette && identical(picture, _lastPicture)) {
    return _lastTheme!;
  }
  _lastPalette = palette;
  _lastPicture = picture;
  // Image theme: every page draws the picture behind itself (pages are
  // transparent), so page transitions never show one page through another.
  final transitions = picture == null
      ? null
      : PageTransitionsTheme(builders: {
          for (final entry in OsoundTheme.transitionBuilders.entries)
            entry.key: _BackdropTransitions(entry.value, picture),
        });
  return _lastTheme = OsoundTheme.build(palette, pageTransitions: transitions);
}

class _BackdropTransitions extends PageTransitionsBuilder {
  const _BackdropTransitions(this.inner, this.picture);

  final PageTransitionsBuilder inner;
  final ThemeImage picture;

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation, Widget child) =>
      inner.buildTransitions(route, context, animation, secondaryAnimation,
          ThemeBackdrop(theme: picture, child: child));
}

/// Android scrolling on every platform: no iOS bounce, the Android stretch at
/// the ends, and the mouse can drag like a finger (computers).
class OsoundScrollBehavior extends MaterialScrollBehavior {
  const OsoundScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.unknown,
      };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics(parent: RangeMaintainingScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
          BuildContext context, Widget child, ScrollableDetails details) =>
      StretchingOverscrollIndicator(axisDirection: details.direction, child: child);
}
