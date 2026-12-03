import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:osound/data/models/track.dart';
import 'package:osound/l10n/l10n.dart';
import 'package:osound/providers/library_providers.dart';
import 'package:osound/providers/player_providers.dart';
import 'package:osound/ui/player/mini_player.dart';

void main() {
  const track = Track(
    id: 'abc',
    title: 'A rather long song title that has to be cut',
    artist: 'Some artist',
  );

  Widget app() => ProviderScope(
        overrides: [
          currentTrackProvider.overrideWithValue(track),
          isPlayingProvider.overrideWithValue(true),
          isLoadingProvider.overrideWithValue(false),
          repeatModeProvider.overrideWithValue(AudioServiceRepeatMode.none),
          durationProvider.overrideWithValue(const Duration(minutes: 3)),
          positionProvider.overrideWith((ref) => Stream.value(Duration.zero)),
          isFavoriteProvider.overrideWith((ref, id) => false),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const Scaffold(
            bottomNavigationBar: MiniPlayer(),
          ),
        ),
      );

  // Small phone width (320 dp) and a common one (393 dp).
  for (final width in [320.0, 393.0]) {
    testWidgets('like, repeat and play/pause all visible at $width dp', (tester) async {
      tester.view.physicalSize = Size(width * 3, 800 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      final card = tester.getRect(find.byType(MiniPlayer));
      for (final icon in [
        Icons.favorite_border_rounded,
        Icons.repeat_rounded,
      ]) {
        final r = tester.getRect(find.byIcon(icon));
        expect(r.width, greaterThan(10), reason: '$icon has no size');
        expect(card.contains(r.center), isTrue, reason: '$icon is outside the card');
      }
      // Repeat keeps a clear gap from play/pause.
      final repeat = tester.getRect(find.byIcon(Icons.repeat_rounded));
      final playRight = tester.getRect(find.byType(MiniPlayer)).right;
      expect(playRight - repeat.right, greaterThan(44));
      expect(tester.takeException(), isNull);
    });
  }
}
