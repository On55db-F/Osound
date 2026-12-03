import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osound/ui/widgets/one_shot.dart';

void main() {
  Widget host(bool value, {bool reduce = false}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: OneShotOnChange<bool>(
            value: value,
            when: (_, next) => next,
            builder: popTransform,
            child: const SizedBox(width: 10, height: 10),
          ),
        ),
      );

  testWidgets('runs once on change, then nothing is scheduled', (tester) async {
    await tester.pumpWidget(host(false));
    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(host(true));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 130));
    final mid = tester.widget<Transform>(find.byType(Transform)).transform.getMaxScaleOnAxis();
    expect(mid, greaterThan(1.0));

    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    final end = tester.widget<Transform>(find.byType(Transform)).transform.getMaxScaleOnAxis();
    expect(end, 1.0);
  });

  testWidgets('skipped for changes it is not about', (tester) async {
    await tester.pumpWidget(host(true));
    await tester.pumpWidget(host(false)); // unliked: no pop
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('skipped with reduced motion', (tester) async {
    await tester.pumpWidget(host(false, reduce: true));
    await tester.pumpWidget(host(true, reduce: true));
    expect(tester.hasRunningAnimations, isFalse);
  });
}
