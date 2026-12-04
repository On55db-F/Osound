// Themes (1.9.0): contrast checks, colors taken from a picture, settings
// storage, and the Theme / Transitions screens.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:osound/audio/fade_config.dart';
import 'package:osound/core/theme.dart';
import 'package:osound/core/theme_config.dart';
import 'package:osound/data/settings/app_settings.dart';
import 'package:osound/l10n/l10n.dart';
import 'package:osound/providers/core_providers.dart';
import 'package:osound/ui/settings/theme_screen.dart';
import 'package:osound/ui/settings/transitions_screen.dart';
import 'package:osound/ui/theme/theme_image.dart';

void main() {
  group('contrast', () {
    test('an accent too close to the background is made readable', () {
      const background = Color(0xFF0B0B0D);
      const darkAccent = Color(0xFF1A1A40);
      final fixed = ensureContrast(darkAccent, background, 3);
      expect(contrastRatio(fixed, background), greaterThanOrEqualTo(3));
      // Same hue family: made lighter, not replaced.
      expect(HSLColor.fromColor(fixed).hue, closeTo(HSLColor.fromColor(darkAccent).hue, 2));
    });

    test('on a light background the accent gets darker', () {
      const white = Color(0xFFFFFFFF);
      final fixed = ensureContrast(const Color(0xFFFACC15), white, 3);
      expect(contrastRatio(fixed, white), greaterThanOrEqualTo(3));
      expect(fixed.computeLuminance(), lessThan(const Color(0xFFFACC15).computeLuminance()));
    });

    test('a readable accent is kept as it is', () {
      expect(ensureContrast(OsoundTheme.accent, OsoundTheme.background, 3), OsoundTheme.accent);
    });

    test('light backgrounds give a light theme with dark text', () {
      final theme = OsoundTheme.build(
          const ThemePalette(accent: Color(0xFF3D8BFF), background: Color(0xFFF5F1E8)));
      expect(theme.brightness, Brightness.light);
      expect(contrastRatio(theme.colorScheme.onSurface, const Color(0xFFF5F1E8)),
          greaterThan(7));
    });
  });

  group('colors from a picture', () {
    Uint8List pixels(List<int> rgb, int count) =>
        Uint8List.fromList([for (var i = 0; i < count; i++) ...[...rgb, 255]]);

    test('a dark pink picture gives a dark theme with a pink accent', () {
      const count = 32 * 32;
      final data = Uint8List(count * 4);
      for (var i = 0; i < count; i++) {
        final pink = i % 4 == 0;
        data.setAll(i * 4, pink ? [236, 64, 122, 255] : [20, 16, 30, 255]);
      }
      final palette = paletteFromPixels(data, count);
      expect(palette.brightness, Brightness.dark);
      expect(palette.transparent, isTrue);
      final hue = HSLColor.fromColor(palette.accent).hue;
      expect(hue, anyOf(greaterThan(320), lessThan(10)));
      expect(contrastRatio(palette.readableAccent, palette.background), greaterThanOrEqualTo(3));
    });

    test('a bright picture gives a light theme', () {
      final palette = paletteFromPixels(pixels([250, 230, 235], 64), 64);
      expect(palette.brightness, Brightness.light);
    });

    test('a grey picture keeps the Osound accent', () {
      final palette = paletteFromPixels(pixels([90, 90, 90], 64), 64);
      expect(palette.accent, OsoundTheme.accent);
    });
  });

  group('settings', () {
    late Directory dir;
    late AppSettings settings;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('osound_theme');
      Hive.init(dir.path);
      settings = await AppSettings.open();
    });

    tearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('defaults: classic theme, infinite play and transitions on', () {
      expect(settings.themeConfig, const ThemeConfig());
      expect(settings.infinitePlay, isTrue);
      final fades = settings.fadeConfig;
      expect(fades.crossfade, isTrue);
      expect(fades.crossfadeSeconds, FadeConfig.defaultCrossfadeSeconds);
      expect(fades.smoothControls, isTrue);
    });

    test('values are saved, bad ones refused, reset brings defaults back', () async {
      const theme = ThemeConfig(
          kind: ThemeKind.image, image: 'stars', blur: false, accent: 0xFFEC407A);
      await settings.setThemeConfig(theme);
      await settings.setInfinitePlay(false);
      await settings.setFadeConfig(const FadeConfig(crossfade: false, crossfadeSeconds: 10));
      expect(settings.themeConfig, theme);
      expect(settings.infinitePlay, isFalse);
      expect(settings.fadeConfig.crossfadeSeconds, 10);
      expect(() => settings.setThemeConfig(const ThemeConfig(image: '../../etc')),
          throwsArgumentError);
      expect(() => settings.setFadeConfig(const FadeConfig(crossfadeSeconds: 99)),
          throwsArgumentError);
      await settings.resetPreferences();
      expect(settings.themeConfig, const ThemeConfig());
      expect(settings.infinitePlay, isTrue);
    });
  });

  group('screens', () {
    late Directory dir;
    late AppSettings settings;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('osound_theme_screen');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (call) async => dir.path,
      );
      Hive.init(dir.path);
      settings = await AppSettings.open();
    });

    tearDown(() async {
      // A write started inside the test's fake clock may never finish.
      await Hive.close().then((_) {}).timeout(const Duration(seconds: 2), onTimeout: () {});
      await dir.delete(recursive: true);
    });

    Widget app(Widget child) => ProviderScope(
          overrides: [appSettingsProvider.overrideWithValue(settings)],
          child: MaterialApp(
            locale: const Locale('fr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: child,
          ),
        );

    testWidgets('theme screen: colors and pictures', (tester) async {
      await tester.pumpWidget(app(const ThemeScreen()));
      expect(find.text('Classique'), findsOneWidget);
      expect(find.text('Suit le titre'), findsOneWidget);
      await tester.tap(find.text('Couleurs'));
      await tester.pump();
      expect(find.text('Couleur d\'accent'), findsOneWidget);
      expect(find.text('Une autre couleur'), findsOneWidget);
      // Let the settings box finish writing (real I/O).
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      // (The picture list is not opened here: drawing pictures needs a GPU.)
    });

    testWidgets('transitions screen renders', (tester) async {
      await tester.pumpWidget(app(const TransitionsScreen()));
      expect(find.text('Fondu enchaîné entre les titres'), findsOneWidget);
      expect(find.text('6 s'), findsOneWidget);
    });
  });
}
