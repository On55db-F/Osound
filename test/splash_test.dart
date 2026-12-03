import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osound/core/app_version.dart';
import 'package:osound/ui/splash/splash_screen.dart';

void main() {
  testWidgets('splash shows "By On55db" and the version, then the app', (tester) async {
    final ready = Completer<Widget>();
    await tester.pumpWidget(OsoundBoot(start: () => ready.future));

    expect(find.text('By On55db'), findsOneWidget);
    expect(find.text('v$kAppVersion'), findsOneWidget);
    expect(find.text('App'), findsNothing);

    ready.complete(const Text('App', textDirection: TextDirection.ltr));
    // Minimum time on screen, then the fade-out.
    await tester.pump(kSplashMinVisible);
    await tester.pumpAndSettle();

    expect(find.text('App'), findsOneWidget);
    expect(find.text('By On55db'), findsNothing);
  });

  testWidgets('a startup failure is shown on the splash', (tester) async {
    await tester.pumpWidget(
      OsoundBoot(start: () => Future<Widget>.error(StateError('disque plein'))),
    );
    await tester.pumpAndSettle();
    // Settings can't be read yet: the phone's language (English in tests).
    expect(find.textContaining('couldn\'t start'), findsOneWidget);
    expect(find.textContaining('disque plein'), findsOneWidget);
  });
}
