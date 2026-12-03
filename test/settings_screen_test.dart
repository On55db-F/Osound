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
import 'package:osound/data/repositories/library_repository.dart';
import 'package:osound/data/settings/app_settings.dart';
import 'package:osound/providers/core_providers.dart';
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
    overrides = [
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

  Widget app(Widget child) => ProviderScope(
        overrides: overrides,
        child: MaterialApp(home: child),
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
    expect(find.text('Taille de l\'historique'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Réinitialiser les réglages'), 200);
    expect(find.text('Réinitialiser les réglages'), findsOneWidget);
  });

  testWidgets('your data screen renders', (tester) async {
    await tester.pumpWidget(app(const YourDataScreen()));
    expect(find.text('Bibliothèque'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Session YouTube'), 300);
    await tester.scrollUntilVisible(find.text('Tout effacer'), 300);
  });

  testWidgets('security screen renders', (tester) async {
    await tester.pumpWidget(app(const SecurityScreen()));
    expect(find.text('Mémoriser la session YouTube'), findsOneWidget);
    expect(find.text('Connexions chiffrées'), findsOneWidget);
  });
}
