import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:osound/core/app_version.dart';
import 'package:osound/data/cache/audio_cache.dart';
import 'package:osound/data/cache/stream_url_store.dart';
import 'package:osound/data/local/local_library.dart';
import 'package:osound/ui/library/import_playlist_screen.dart';
import 'package:osound/ui/library/library_screen.dart';
import 'package:osound/data/repositories/library_repository.dart';
import 'package:osound/data/settings/app_settings.dart';
import 'package:osound/l10n/l10n.dart';
import 'package:osound/providers/core_providers.dart';
import 'package:osound/ui/language/language_screen.dart';
import 'package:osound/ui/settings/limiter_screen.dart';
import 'package:osound/ui/settings/presets_screen.dart';
import 'package:osound/ui/settings/security_screen.dart';
import 'package:osound/ui/settings/settings_screen.dart';
import 'package:osound/ui/settings/your_data_screen.dart';

void main() {
  late Directory dir;
  late List<Override> overrides;
  late AppSettings settings;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('osound_screen');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => dir.path,
    );
    Hive.init(dir.path);
    settings = await AppSettings.open();
    final library = await LibraryRepository.open();
    final streams = await StreamUrlStore.open();
    final cache = await AudioCache.create();
    final local = await LocalLibrary.open();
    overrides = [
      localLibraryProvider.overrideWithValue(local),
      appSettingsProvider.overrideWithValue(settings),
      libraryRepositoryProvider.overrideWithValue(library),
      streamUrlStoreProvider.overrideWithValue(streams),
      audioCacheProvider.overrideWithValue(cache),
    ];
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Widget app(Widget child, {String language = 'fr'}) => ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: child,
        ),
      );

  testWidgets('basic mode hides advanced settings; footer shows version', (tester) async {
    await tester.pumpWidget(app(const SettingsScreen()));
    expect(find.text('Source audio'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mode avancé'), 200);
    expect(find.text('Précharger le titre suivant'), findsNothing);
    expect(find.text('Réinitialiser les réglages'), findsNothing);
    await tester.scrollUntilVisible(find.text('By On55db'), 200);
    expect(find.text('Osound $kAppVersion'), findsOneWidget);
  });

  testWidgets('advanced mode shows every setting', (tester) async {
    await tester.runAsync(() => settings.setAdvancedMode(true));
    await tester.pumpWidget(app(const SettingsScreen()));
    expect(find.text('Précharger le titre suivant'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Taille de l\'historique'), 200);
    expect(find.text('Taille de l\'historique'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Réinitialiser les réglages'), 200);
    expect(find.text('Réinitialiser les réglages'), findsOneWidget);
  });

  testWidgets('sound and battery settings are shown', (tester) async {
    await tester.pumpWidget(app(const SettingsScreen()));
    expect(find.text('Qualité audio'), findsOneWidget);
    expect(find.text('Haute'), findsOneWidget);
    expect(find.text('Normalisation du volume'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('En arrière-plan'), 200);
    expect(find.text('S\'arrêter après 5 min sans lecture'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Préréglages des réglages'), 200);
    expect(find.text('Préréglages des réglages'), findsOneWidget);
  });

  testWidgets('presets and limiter screens render', (tester) async {
    await tester.pumpWidget(app(const PresetsScreen()));
    expect(find.text('Économie de batterie'), findsOneWidget);
    expect(find.text('Personnalisé n°1'), findsOneWidget);
    await tester.pumpWidget(app(const LimiterScreen()));
    expect(find.text('Aucune limite'), findsOneWidget);
    expect(find.text('−6 dBFS'), findsOneWidget);
  });

  testWidgets('library shows the phone songs entry; import screen renders', (tester) async {
    await tester.pumpWidget(app(const Scaffold(body: LibraryScreen())));
    await tester.pump();
    expect(find.text('Sur ce téléphone'), findsOneWidget);
    expect(find.text('Ajoutez vos propres fichiers audio'), findsOneWidget);
    await tester.pumpWidget(app(const ImportPlaylistScreen(), language: 'en'));
    expect(find.text('Open a file'), findsOneWidget);
    expect(find.text('Paste a link or text'), findsOneWidget);
  });

  testWidgets('your data screen renders', (tester) async {
    await tester.pumpWidget(app(const YourDataScreen()));
    expect(find.text('Bibliothèque'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Session YouTube'), 300);
    await tester.scrollUntilVisible(find.text('Tout effacer'), 300);
  });

  testWidgets('settings in English, with the language tile', (tester) async {
    await tester.pumpWidget(app(const SettingsScreen(), language: 'en'));
    expect(find.text('Audio source'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Language'), 200);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Source audio'), findsNothing);
  });

  testWidgets('Settings offers the four languages', (tester) async {
    await tester.pumpWidget(app(const SettingsScreen()));
    await tester.scrollUntilVisible(find.text('Langue'), 200);
    await tester.ensureVisible(find.text('Langue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Langue'));
    await tester.pumpAndSettle();
    for (final name in kLanguageNames.values) {
      expect(find.text(name), findsWidgets);
    }
  });

  test('choosing a language saves it and switches the texts', () async {
    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    expect(container.read(languageProvider), isNull);
    await container.read(languageProvider.notifier).set('es');
    expect(container.read(languageProvider), 'es');
    expect(settings.language, 'es');
    expect(currentL10n.localeName, 'es');
    await container.read(languageProvider.notifier).set('fr');
  });

  testWidgets('first-launch language screen previews the choice',
      (tester) async {
    await tester.pumpWidget(app(const LanguageScreen(), language: 'en'));
    expect(settings.language, isNull);
    expect(find.text('Choose your language'), findsOneWidget);
    for (final name in kLanguageNames.values) {
      expect(find.text(name), findsOneWidget);
    }
    // Tapping a language switches the screen's own texts right away; nothing
    // is saved before "Continue".
    await tester.tap(find.text('Deutsch'));
    await tester.pump();
    expect(find.text('Wähle deine Sprache'), findsOneWidget);
    expect(find.text('Weiter'), findsOneWidget);
    expect(settings.language, isNull);
  });

  testWidgets('security screen renders', (tester) async {
    await tester.pumpWidget(app(const SecurityScreen()));
    expect(find.text('Mémoriser la session YouTube'), findsOneWidget);
    expect(find.text('Connexions chiffrées'), findsOneWidget);
  });
}
