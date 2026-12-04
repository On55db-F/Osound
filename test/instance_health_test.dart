// InstanceHealth: which public instances are tried first. Reproduces the
// 1.0.0 bug where one HTTP 500 for a single track (during the next-track
// prefetch) pushed the only working instance to the end of the list for the
// whole session, so every following track failed until a restart.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:osound/core/diagnostics.dart';
import 'package:osound/core/errors.dart';
import 'package:osound/core/in_flight.dart';
import 'package:osound/data/sources/stream_server/instance_health.dart';
import 'package:osound/data/sources/stream_server/stream_server_client.dart';

const good = 'https://yt.good.example';
const a = 'https://pipedapi.a.example';
const b = 'https://pipedapi.b.example';
const c = 'https://pipedapi.c.example';
const d = 'https://pipedapi.d.example';
const all = [good, a, b, c, d];

const http500 = ServerException('serveur de lecture : HTTP 500', statusCode: 500);
const http502 = ServerException('serveur de lecture : HTTP 502', statusCode: 502);
const unreachable = StreamUnavailableException(
  'serveur de lecture injoignable',
  NetworkException('serveur de lecture injoignable'),
);

void main() {
  late DateTime now;
  late InstanceHealth health;

  setUp(() {
    now = DateTime(2026, 12, 3, 19);
    health = InstanceHealth(clock: () => now);
  });

  test('classifies instance-wide and track-specific failures', () {
    expect(isInstanceWideFailure(http500), isFalse);
    expect(isInstanceWideFailure(const ServerException('x', statusCode: 404)), isFalse);
    expect(isInstanceWideFailure(const StreamUnavailableException('URL refusée')), isFalse);
    expect(isInstanceWideFailure(const StreamUnavailableException('serveur : error')), isFalse);
    expect(isInstanceWideFailure(http502), isTrue);
    expect(isInstanceWideFailure(const ServerException('x', statusCode: 429)), isTrue);
    expect(isInstanceWideFailure(const ServerException('x', statusCode: 410)), isTrue);
    expect(isInstanceWideFailure(const ServerException('réponse non JSON du serveur')), isTrue);
    expect(isInstanceWideFailure(unreachable), isTrue);
    expect(isInstanceWideFailure(TimeoutException('t')), isTrue);
  });

  test('2.0.1: API refused and YouTube bot blocks set the instance aside', () {
    // Invidious answering 403 "forbidden" to every API request.
    expect(isInstanceWideFailure(const ServerException('x', statusCode: 403)), isTrue);
    expect(isInstanceWideFailure(const ServerException('x', statusCode: 401)), isTrue);
    // Piped answering HTTP 500 with SignInConfirmNotBotException.
    expect(
        isInstanceWideFailure(const ServerException(
            'serveur de lecture : $kBlockedByYouTube (HTTP 500)',
            statusCode: 500)),
        isTrue);
    expect(
        isInstanceWideFailure(
            const StreamUnavailableException('serveur : $kBlockedByYouTube (x)')),
        isTrue);
    // A plain 500 is still about this song only.
    expect(isInstanceWideFailure(http500), isFalse);
  });

  test('2.0.1: recognizes bot-block answers from instances', () {
    expect(
        isBotBlockedBody('{"error":"org.schabi.newpipe.extractor.exceptions.'
            'SignInConfirmNotBotException: YouTube probably temporarily blocked '
            'anonymous watching"}'),
        isTrue);
    expect(isBotBlockedBody('{"error":"Sign in to confirm you\'re not a bot"}'), isTrue);
    expect(isBotBlockedBody('{"error":"Video unavailable"}'), isFalse);
    expect(isBotBlockedBody('forbidden'), isFalse);
  });

  test('an HTTP 500 for one track keeps the instance first for the others', () {
    // Prefetch of "Radioactive": the good instance answers 500.
    expect(health.recordFailure(good, 'radioactive', http500, rememberForTrack: false), isNull);
    // Next track: the good instance is still tried first.
    expect(health.order(all, 'dontLetMeDown').first, good);
    // Even "Radioactive" itself tries it first again (the prefetch failure
    // is not remembered).
    expect(health.order(all, 'radioactive').first, good);
  });

  test('a track-specific failure during playback only reorders that track', () {
    health.recordFailure(good, 'radioactive', http500);
    expect(health.order(all, 'radioactive'), [a, b, c, d, good]);
    expect(health.order(all, 'hymn').first, good);
    health.recordSuccess(good, 'radioactive');
    expect(health.order(all, 'radioactive').first, good);
  });

  test('a down instance is set aside for a growing time, then tried again', () {
    expect(health.recordFailure(a, 't1', http502), const Duration(minutes: 1));
    expect(health.order(all, 't2'), [good, b, c, d, a]);
    expect(health.isBenched(a), isTrue);

    now = now.add(const Duration(minutes: 1, seconds: 1));
    expect(health.isBenched(a), isFalse);
    expect(health.order(all, 't2'), all);

    expect(health.recordFailure(a, 't3', unreachable), const Duration(minutes: 2));
    expect(health.recordFailure(a, 't4', unreachable), const Duration(minutes: 4));
    for (var i = 0; i < 10; i++) {
      health.recordFailure(a, 't5', unreachable);
    }
    expect(health.benchedFor(a), const Duration(minutes: 15));

    health.recordSuccess(a, 't6');
    expect(health.isBenched(a), isFalse);
    expect(health.recordFailure(a, 't7', unreachable), const Duration(minutes: 1));
  });

  test('when every instance is set aside, the one back soonest comes first', () {
    health.recordFailure(good, 't', unreachable); // 1 min
    health.recordFailure(a, 't', unreachable);
    health.recordFailure(a, 't', unreachable); // 2 min
    now = now.add(const Duration(seconds: 10));
    for (final u in [b, c, d]) {
      health.recordFailure(u, 't', unreachable);
    }
    final order = health.order(all, 'x');
    expect(order.length, all.length);
    expect(order.first, good);
    expect(order.last, a);
  });

  test('the 1.0.0 scenario: tracks keep playing from the one working instance', () {
    // 19:16 prefetch of the next track: good -> 500, a and b -> 502.
    health.recordFailure(good, 'radioactive', http500, rememberForTrack: false);
    health.recordFailure(a, 'radioactive', http502, rememberForTrack: false);
    health.recordFailure(b, 'radioactive', http502, rememberForTrack: false);
    // 19:20 the following tracks: the working instance is the first tried
    // (in 1.0.0 it was never tried again before a restart).
    for (final track in ['radioactive', 'dontLetMeDown', 'hymn']) {
      final tried = health.order(all, track).take(3).toList();
      expect(tried.first, good, reason: track);
      health.recordSuccess(good, track);
    }
  });

  test('InFlight.current exposes the running request only while it runs', () async {
    final inFlight = InFlight<String, int>();
    final completer = Completer<int>();
    expect(inFlight.current('k'), isNull);
    final f = inFlight.run('k', () => completer.future);
    expect(inFlight.current('k'), same(f));
    completer.complete(1);
    await f;
    expect(inFlight.current('k'), isNull);
  });

  test('diag.tagged prefixes lines logged inside, including after awaits', () async {
    diag.clear();
    await diag.tagged('[titre suivant] ', () async {
      diag.log('avant');
      await Future<void>.delayed(Duration.zero);
      diag.error('après');
    });
    diag.log('dehors');
    final lines = diag.entries.value.map((e) => e.message).toList();
    expect(lines, ['[titre suivant] avant', '[titre suivant] après', 'dehors']);
  });

  test('a web page instead of the audio sets the instance aside', () {
    expect(isInstanceWideFailure(const NotAudioResponseException('page')), isTrue);
  });

  test('a server with no audio streams at all is set aside', () {
    expect(
      isInstanceWideFailure(const StreamUnavailableException('aucun flux audio sur le serveur')),
      isTrue,
    );
  });

  test('counts the servers that served audio recently and are not set aside', () {
    expect(health.workingInstances(), 0);
    health.recordSuccess(good, 'radioactive');
    health.recordSuccess(a, 'believer');
    expect(health.workingInstances(), 2);
    health.recordFailure(a, 'thunder', http502);
    expect(health.workingInstances(), 1);
    now = now.add(const Duration(hours: 1));
    expect(health.workingInstances(), 0);
  });
}
