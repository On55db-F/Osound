// =============================================================================
// The theme chosen in Settings > General > Theme (stored by AppSettings).
// =============================================================================

import 'package:flutter/foundation.dart';

enum ThemeKind {
  /// The classic Osound dark theme.
  classic,

  /// An accent and a background color picked by the user.
  colors,

  /// The accent follows the playing song's artwork.
  artwork,

  /// A background picture, the colors taken from it.
  image,
}

@immutable
class ThemeConfig {
  const ThemeConfig({
    this.kind = ThemeKind.classic,
    this.accent = defaultAccent,
    this.background = defaultBackground,
    this.image = defaultImage,
    this.blur = true,
  });

  final ThemeKind kind;

  /// ARGB colors of the "colors" theme.
  final int accent;
  final int background;

  /// Picture of the "image" theme: one of [builtInImages], or [customImage]
  /// (the user's own photo, kept on the device only).
  final String image;

  /// Blur the picture (on by default: lists stay easy to read).
  final bool blur;

  static const defaultAccent = 0xFF2BD9A0;
  static const defaultBackground = 0xFF0B0B0D;
  static const defaultImage = 'sakura';
  static const customImage = 'custom';

  /// Pictures drawn by Osound itself (lib/ui/theme/theme_pictures.dart).
  static const builtInImages = ['sakura', 'stars', 'aurora', 'sunset', 'ocean', 'mountains'];

  static bool isValidImage(String id) => id == customImage || builtInImages.contains(id);

  /// Accent choices, all around the color wheel (any other hue can be
  /// picked with the slider).
  static const accentChoices = [
    0xFF2BD9A0, 0xFF14B8A6, 0xFF22D3EE, 0xFF29B6F6, 0xFF3D8BFF, 0xFF5C6BFF,
    0xFF9C6BFF, 0xFFD946EF, 0xFFEC407A, 0xFFF44336, 0xFFFF6B6B, 0xFFFF8A3D,
    0xFFFFB020, 0xFFFACC15, 0xFFA3E635, 0xFF4ADE80, 0xFFC08457, 0xFF9CA3AF,
  ];

  /// Background choices: dark ones (black is best for OLED batteries) and
  /// light ones.
  static const backgroundChoices = [
    0xFF0B0B0D, 0xFF000000, 0xFF15171C, 0xFF0E1630, 0xFF1A0F2E, 0xFF0F2219,
    0xFF2A0F17, 0xFF1E1B16, 0xFFFFFFFF, 0xFFF5F1E8, 0xFFEEF1F5, 0xFFFCE8EF,
  ];

  ThemeConfig copyWith(
          {ThemeKind? kind, int? accent, int? background, String? image, bool? blur}) =>
      ThemeConfig(
        kind: kind ?? this.kind,
        accent: accent ?? this.accent,
        background: background ?? this.background,
        image: image ?? this.image,
        blur: blur ?? this.blur,
      );

  @override
  bool operator ==(Object other) =>
      other is ThemeConfig &&
      other.kind == kind &&
      other.accent == accent &&
      other.background == background &&
      other.image == image &&
      other.blur == blur;

  @override
  int get hashCode => Object.hash(kind, accent, background, image, blur);
}
