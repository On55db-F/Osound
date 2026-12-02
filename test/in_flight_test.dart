// Regression test for the v0.1.1 bug: the shared request never completed,
// so playback stayed stuck right after "stream found".

import 'package:flutter_test/flutter_test.dart';
import 'package:osound/core/in_flight.dart';

void main() {
  test('completes and forgets the request once done', () async {
    final inFlight = InFlight<String, int>();
    final value = await inFlight
        .run('a', () => Future.delayed(const Duration(milliseconds: 10), () => 42))
        .timeout(const Duration(seconds: 2));
    expect(value, 42);
    expect(inFlight.length, 0);
  });

  test('callers asking at the same time share one request', () async {
    final inFlight = InFlight<String, int>();
    var calls = 0;
    Future<int> task() async {
      calls++;
      await Future<void>.delayed(const Duration(milliseconds: 10));
      return calls;
    }

    final results = await Future.wait([inFlight.run('a', task), inFlight.run('a', task)])
        .timeout(const Duration(seconds: 2));
    expect(results, [1, 1]);
    expect(calls, 1);
  });

  test('an error is passed on and the request is forgotten', () async {
    final inFlight = InFlight<String, int>();
    await expectLater(
      inFlight.run('a', () async => throw StateError('boom')).timeout(const Duration(seconds: 2)),
      throwsStateError,
    );
    expect(inFlight.length, 0);
  });
}
