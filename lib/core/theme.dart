// =============================================================================
// Osound's look: the classic dark theme (near-black background: on OLED
// screens black pixels are switched off => real battery savings), and the
// themes chosen in Settings > General > Theme (1.9.0):
//  - colors: an accent and a background color (dark or light);
//  - artwork: the accent follows the playing song's artwork;
//  - image: a background picture, the colors taken from the picture.
//
// Everything is built from a [ThemePalette]. Colors are always checked for
// contrast ([ensureContrast]): an accent too close to the background is
// made lighter or darker until it reads well, and text color follows the
// background's brightness.
//
// Same look on every platform (2.1.0): iOS, macOS, Windows and Linux use the
// Android design (bundled Roboto font, Android page transitions, normal
// spacing instead of the compact desktop one, Android scrolling). Only the
// iOS page transition is kept, for its swipe-from-the-edge to go back.
// =============================================================================

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The colors a theme is built from.
@immutable
class ThemePalette {
  const ThemePalette({
    required this.accent,
    required this.background,
    this.transparent = false,
  });

  /// The classic Osound look.
  const ThemePalette.classic()
      : accent = OsoundTheme.accent,
        background = OsoundTheme.background,
        transparent = false;

  final Color accent;

  /// Page background (or the average color behind a picture).
  final Color background;

  /// A background picture is drawn behind the pages: they are transparent.
  final bool transparent;

  Brightness get brightness =>
      background.computeLuminance() > 0.4 ? Brightness.light : Brightness.dark;

  /// Readable accent: lightened or darkened until it stands out from the
  /// background.
  Color get readableAccent => ensureContrast(accent, background, 3);

  @override
  bool operator ==(Object other) =>
      other is ThemePalette &&
      other.accent == accent &&
      other.background == background &&
      other.transparent == transparent;

  @override
  int get hashCode => Object.hash(accent, background, transparent);
}

class OsoundTheme {
  OsoundTheme._();

  /// Brand colors (classic theme, logo).
  static const accent = Color(0xFF2BD9A0);
  static const background = Color(0xFF0B0B0D);
  static const surface = Color(0xFF16161A);

  static ThemeData dark() => build(const ThemePalette.classic());

  /// Bundled font (pubspec.yaml), the one Android uses.
  static const fontFamily = 'Roboto';

  /// Page transitions: Android's everywhere, except on iOS where the native
  /// one keeps the swipe-from-the-edge to go back.
  static final Map<TargetPlatform, PageTransitionsBuilder> transitionBuilders = {
    for (final platform in TargetPlatform.values)
      platform: const PageTransitionsTheme().builders[
          platform == TargetPlatform.iOS ? TargetPlatform.iOS : TargetPlatform.android]!,
  };

  static ThemeData build(ThemePalette palette,
      {PageTransitionsTheme? pageTransitions}) {
    final dark = palette.brightness == Brightness.dark;
    final bg = palette.background;
    final onBg = dark ? Colors.white : const Color(0xFF15151A);
    final accent = palette.readableAccent;
    // Raised surfaces (sheets, dialogs): a little lighter than the page in
    // a dark theme, a little darker in a light one.
    final surface = palette == const ThemePalette.classic()
        ? OsoundTheme.surface
        : Color.lerp(bg, onBg, dark ? 0.07 : 0.04)!;
    final raised = Color.lerp(bg, onBg, dark ? 0.13 : 0.09)!;
    final onAccent = accent.computeLuminance() > 0.4 ? Colors.black : Colors.white;

    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: palette.brightness,
    ).copyWith(
      primary: accent,
      onPrimary: onAccent,
      surface: surface,
      onSurface: onBg,
      onSurfaceVariant: onBg.withValues(alpha: 0.7),
      surfaceContainerHighest: raised,
      outline: onBg.withValues(alpha: 0.3),
    );
    // Bars over a picture: slightly see-through.
    final barColor = palette.transparent ? bg.withValues(alpha: 0.72) : bg;

    return ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.transparent ? Colors.transparent : bg,
      canvasColor: palette.transparent ? Colors.transparent : bg,
      pageTransitionsTheme:
          pageTransitions ?? PageTransitionsTheme(builders: transitionBuilders),
      // Android sizes everywhere (computers default to a compact density).
      visualDensity: VisualDensity.standard,
      fontFamily: fontFamily,
      typography: Typography.material2021(platform: TargetPlatform.android),
      // Plain ripple: InkSparkle runs a shader on every touch, the ripple
      // costs much less GPU for nearly the same look.
      splashFactory: InkRipple.splashFactory,
      // Messages float above the mini-player and the tabs instead of
      // pushing them, and disappear on their own.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: raised,
        contentTextStyle: TextStyle(color: onBg, fontSize: 14),
        actionTextColor: accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        insetPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        showDragHandle: true,
        dragHandleColor: onBg.withValues(alpha: 0.24),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.transparent ? Colors.transparent : bg,
        foregroundColor: onBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: barColor,
        indicatorColor: accent.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
        height: 64,
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 3,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
        activeTrackColor: onBg,
        inactiveTrackColor: onBg.withValues(alpha: 0.24),
        thumbColor: onBg,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  /// The player (full screen and mini player) always has the dark look: it
  /// sits on the artwork's dark gradient whatever the theme. Only the
  /// accent follows the theme.
  static ThemeData player(Color accent) =>
      build(ThemePalette(accent: accent, background: background));
}

final _playerThemes = <Color, ThemeData>{};

/// The player's dark theme with the accent of the app's theme (built once
/// per accent).
ThemeData playerTheme(BuildContext context) {
  final accent = Theme.of(context).colorScheme.primary;
  if (_playerThemes.length > 8) _playerThemes.clear();
  return _playerThemes[accent] ??= OsoundTheme.player(accent);
}

/// Shortcuts for themed colors.
extension ThemeColors on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;

  /// Text or icon color at an [alpha] of the main text color (secondary
  /// lines, hints).
  Color muted(double alpha) => colors.onSurface.withValues(alpha: alpha);

  Color get accent => colors.primary;
}

// -----------------------------------------------------------------------------
// Contrast
// -----------------------------------------------------------------------------

/// WCAG contrast ratio between two colors (1 to 21).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = math.max(la, lb), lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// [color], made lighter (on a dark [background]) or darker (on a light
/// one) until its contrast with [background] reaches [minRatio]. Hue and
/// saturation are kept.
Color ensureContrast(Color color, Color background, double minRatio) {
  if (contrastRatio(color, background) >= minRatio) return color;
  final towardLight = background.computeLuminance() < 0.4;
  final hsl = HSLColor.fromColor(color);
  for (var i = 1; i <= 20; i++) {
    final lightness = towardLight
        ? hsl.lightness + (1 - hsl.lightness) * i / 20
        : hsl.lightness * (1 - i / 20);
    final candidate = hsl.withLightness(lightness.clamp(0.0, 1.0)).toColor();
    if (contrastRatio(candidate, background) >= minRatio) return candidate;
  }
  return towardLight ? Colors.white : Colors.black;
}

/// "3:07" / "1:02:03"
String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}
