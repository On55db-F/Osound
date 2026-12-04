// =============================================================================
// Theme state (Settings > General > Theme): the chosen theme, the picture of
// an image theme, and the resulting palette the whole app is drawn with.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/theme_config.dart';
import '../ui/theme/theme_image.dart';
import 'artwork_color_provider.dart';
import 'core_providers.dart';
import 'player_providers.dart';

final themeConfigProvider = NotifierProvider<ThemeChoice, ThemeConfig>(ThemeChoice.new);

class ThemeChoice extends Notifier<ThemeConfig> {
  @override
  ThemeConfig build() => ref.read(appSettingsProvider).themeConfig;

  Future<void> set(ThemeConfig value) async {
    // The app follows at once; the disk write comes after.
    state = value;
    await ref.read(appSettingsProvider).setThemeConfig(value);
  }

  /// The user's photo was replaced: drop the old picture.
  void photoChanged() => ref.invalidate(themeImageProvider);

  /// After a settings reset or a restored backup.
  void reload() => state = ref.read(appSettingsProvider).themeConfig;
}

/// The picture of an image theme (null for other themes, or while the
/// picture is not ready: the classic colors are used meanwhile).
final themeImageProvider = FutureProvider<ThemeImage?>((ref) async {
  final config = ref.watch(themeConfigProvider);
  if (config.kind != ThemeKind.image) return null;
  return loadThemeImage(config.image, blur: config.blur);
});

/// The colors the app is drawn with right now.
final themePaletteProvider = Provider<ThemePalette>((ref) {
  final config = ref.watch(themeConfigProvider);
  switch (config.kind) {
    case ThemeKind.classic:
      return const ThemePalette.classic();
    case ThemeKind.colors:
      return ThemePalette(accent: Color(config.accent), background: Color(config.background));
    case ThemeKind.artwork:
      final url = ref.watch(currentTrackProvider.select((t) => t?.thumbnailUrl));
      final accent = url == null
          ? OsoundTheme.accent
          : ref.watch(artworkAccentProvider(url)).value ?? OsoundTheme.accent;
      return ThemePalette(accent: accent, background: OsoundTheme.background);
    case ThemeKind.image:
      return ref.watch(themeImageProvider).value?.palette ?? const ThemePalette.classic();
  }
});
