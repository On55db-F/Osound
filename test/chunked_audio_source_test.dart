// Tests of the chunked download against a small local HTTP server that
// handles Range requests, like YouTube's audio servers.

// ignore_for_file: experimental_member_use

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:osound/audio/chunked_audio_source.dart';
import 'package:osound/audio/media_signature.dart';
import 'package:osound/core/errors.dart';
import 'package:osound/data/sources/music_source.dart';

void main() {
  late HttpServer server;
  late Uint8List file;
  final rangesSeen = <String>[];
  var forbidden = false;
  // Misbehaving servers seen on public instances (1.9.0).
  var ignoreRange = false; // answers 200 with the whole file
  int? cutAfter; // closes each answer after this many bytes
  var html = false; // sends a bot-protection page instead of the audio

  setUpAll(() async {
    // 1.3 MB file: a 512 KB chunk, then the rest (under 1 MB).
    file = Uint8List.fromList(
        List.generate(ChunkedAudioSource.chunkSize * 2 + 300000, (i) => i % 251));
    // Starts like an M4A file (the download checks the first bytes).
    file.setAll(0, [0, 0, 0, 0x18, ...'ftypdash'.codeUnits]);
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final range = request.headers.value('range');
      rangesSeen.add(range ?? '');
      if (forbidden) {
        request.response.statusCode = 403;
        await request.response.close();
        return;
      }
      if (html) {
        request.response
          ..statusCode = 200
          ..headers.contentType = ContentType.html
          ..write('<html><body>Checking your browser…</body></html>');
        await request.response.close();
        return;
      }
      final match = RegExp(r'bytes=(\d+)-(\d+)').firstMatch(range ?? '');
      var start = int.parse(match!.group(1)!);
      var end = int.parse(match.group(2)!).clamp(0, file.length - 1);
      if (ignoreRange) {
        start = 0;
        end = file.length - 1;
        final body = cutAfter == null ? file : file.sublist(0, cutAfter);
        request.response
          ..statusCode = 200
          ..headers.contentLength = file.length
          ..headers.set('content-type', 'audio/mp4');
        request.response.add(body);
        await request.response.close().catchError((_) {});
        return;
      }
      if (cutAfter != null && end - start + 1 > cutAfter!) end = start + cutAfter! - 1;
      request.response
        ..statusCode = 206
        ..headers.set('content-range', 'bytes $start-$end/${file.length}')
        ..headers.set('content-type', 'audio/mp4')
        ..headers.contentLength = end - start + 1
        ..add(file.sublist(start, end + 1));
      await request.response.close();
    });
  });

  tearDownAll(() => server.close(force: true));
  setUp(() {
    rangesSeen.clear();
    forbidden = false;
    ignoreRange = false;
    cutAfter = null;
    html = false;
  });

  ResolvedStream streamFor({int? length}) => ResolvedStream(
        url: Uri.parse('http://127.0.0.1:${server.port}/audio'),
        mimeType: 'audio/mp4; codecs="mp4a.40.2"',
        contentLength: length,
      );

  test('downloads the whole file in bounded chunks', () async {
    Object? fatal;
    final source = ChunkedAudioSource(streamFor(), onFatalError: (e) => fatal = e);
    final response = await source.request();
    expect(response.sourceLength, file.length);
    expect(response.contentType, 'audio/mp4');
    final bytes = await response.stream.expand((b) => b).toList();
    expect(bytes, file);
    expect(fatal, isNull);
    // 1 request for the size, a 512 KB first chunk then 1 MB chunks,
    // never an open-ended Range.
    expect(rangesSeen, [
      'bytes=0-1',
      'bytes=0-524287',
      'bytes=524288-${file.length - 1}',
    ]);
  });

  test('serves a range requested by the player (seek)', () async {
    final source =
        ChunkedAudioSource(streamFor(length: file.length), onFatalError: (_) {});
    final response = await source.request(600000, 700000);
    expect(response.offset, 600000);
    expect(response.contentLength, 100000);
    final bytes = await response.stream.expand((b) => b).toList();
    expect(bytes, file.sublist(600000, 700000));
  });

  test('a 403 is reported to the handler instead of hanging', () async {
    forbidden = true;
    Object? fatal;
    final source = ChunkedAudioSource(streamFor(length: file.length),
        onFatalError: (e) => fatal = e);
    final response = await source.request();
    await expectLater(response.stream.drain<void>(), throwsA(anything));
    expect(fatal.toString(), contains('403'));
  });

  test('a server that ignores Range (200) still gives the right bytes', () async {
    ignoreRange = true;
    Object? fatal;
    final source = ChunkedAudioSource(streamFor(length: file.length),
        onFatalError: (e) => fatal = e);
    final bytes = await (await source.request(600000, 700000))
        .stream
        .expand((b) => b)
        .toList();
    // The bytes before the asked position were skipped, not taken for it.
    expect(bytes, file.sublist(600000, 700000));
    expect(fatal, isNull);
  });

  test('short answers are kept and the download continues from there', () async {
    cutAfter = 100 * 1024;
    Object? fatal;
    final source = ChunkedAudioSource(streamFor(length: file.length),
        onFatalError: (e) => fatal = e);
    final bytes = await (await source.request()).stream.expand((b) => b).toList();
    expect(bytes, file);
    expect(fatal, isNull);
  });

  test('a server that ignores Range and cuts every answer fails fast', () async {
    ignoreRange = true;
    cutAfter = 22 * 1024;
    Object? fatal;
    final source = ChunkedAudioSource(streamFor(length: file.length),
        onFatalError: (e) => fatal = e);
    final response = await source.request();
    await expectLater(response.stream.drain<void>(), throwsA(anything));
    expect(fatal, isNotNull);
    // A handful of requests, not one per 22 KB of the file.
    expect(rangesSeen.length, lessThan(8));
  });

  test('a web page instead of the audio stops at once', () async {
    html = true;
    Object? fatal;
    final source = ChunkedAudioSource(streamFor(length: file.length),
        onFatalError: (e) => fatal = e);
    final response = await source.request();
    await expectLater(response.stream.drain<void>(), throwsA(anything));
    expect(fatal, isA<NotAudioResponseException>());
    // No retries on the same server.
    expect(rangesSeen, hasLength(1));
  });

  test('looksLikeAudio recognizes audio files and rejects pages', () {
    expect(looksLikeAudio([0, 0, 0, 0x18, ...'ftypdash'.codeUnits]), isTrue);
    expect(looksLikeAudio([0x1A, 0x45, 0xDF, 0xA3, 0, 0, 0, 0, 0, 0, 0, 0]), isTrue);
    expect(looksLikeAudio('<!DOCTYPE html>'.codeUnits), isFalse);
    expect(looksLikeAudio('{"error":"x"}  '.codeUnits), isFalse);
    expect(looksLikeAudio([1, 2]), isNull);
    expect(isNonAudioContentType('text/html; charset=utf-8'), isTrue);
    expect(isNonAudioContentType('audio/mp4'), isFalse);
    expect(isNonAudioContentType('application/json'), isTrue);
    expect(isNonAudioContentType(null), isFalse);
  });

  group('disk cache', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('osound_cache'));
    tearDown(() => dir.deleteSync(recursive: true));

    CacheTarget target({void Function()? onComplete}) => CacheTarget(
          part: File('${dir.path}/t.m4a.part'),
          meta: File('${dir.path}/t.m4a.mime'),
          complete: File('${dir.path}/t.m4a'),
          onComplete: onComplete ?? () {},
        );

    test('a track played to the end is replayed from disk, without network',
        () async {
      var completed = false;
      final first = ChunkedAudioSource(streamFor(length: file.length),
          onFatalError: (_) {}, cache: target(onComplete: () => completed = true));
      final bytes = await (await first.request()).stream.expand((b) => b).toList();
      expect(bytes, file);
      expect(completed, isTrue);
      expect(File('${dir.path}/t.m4a').readAsBytesSync(), file);
      expect(File('${dir.path}/t.m4a.part').existsSync(), isFalse);

      rangesSeen.clear();
      final replay = ChunkedAudioSource(streamFor(length: file.length),
          onFatalError: (_) {}, cache: target());
      final again = await (await replay.request()).stream.expand((b) => b).toList();
      expect(again, file);
      expect(rangesSeen, isEmpty);
    });

    test('a prefetched head is served from disk, the rest from the network',
        () async {
      final prefetch = ChunkedAudioSource(streamFor(length: file.length),
          onFatalError: (_) {}, cache: target());
      await prefetch.prefetchHead();
      expect(File('${dir.path}/t.m4a.part').lengthSync(), ChunkedAudioSource.chunkSize);

      rangesSeen.clear();
      final play = ChunkedAudioSource(streamFor(length: file.length),
          onFatalError: (_) {}, cache: target());
      final bytes = await (await play.request()).stream.expand((b) => b).toList();
      expect(bytes, file);
      // The first chunk came from disk.
      expect(rangesSeen.first, 'bytes=524288-${file.length - 1}');
      expect(File('${dir.path}/t.m4a').lengthSync(), file.length);
    });

    test('a part from another file size is thrown away', () async {
      File('${dir.path}/t.m4a.part').writeAsBytesSync([1, 2, 3]);
      File('${dir.path}/t.m4a.mime').writeAsStringSync('999');
      final source = ChunkedAudioSource(streamFor(length: file.length),
          onFatalError: (_) {}, cache: target());
      final bytes = await (await source.request()).stream.expand((b) => b).toList();
      expect(bytes, file);
      expect(File('${dir.path}/t.m4a').readAsBytesSync(), file);
    });

    test('a part that is not audio (a saved web page) is thrown away', () async {
      final page = '<html>${'x' * 40000}</html>'.codeUnits;
      File('${dir.path}/t.m4a.part').writeAsBytesSync(page);
      File('${dir.path}/t.m4a.mime').writeAsStringSync('${file.length}');
      final source = ChunkedAudioSource(streamFor(length: file.length),
          onFatalError: (_) {}, cache: target());
      final bytes = await (await source.request()).stream.expand((b) => b).toList();
      expect(bytes, file);
      expect(File('${dir.path}/t.m4a').readAsBytesSync(), file);
    });

    test('the whole track is downloaded once, even if the player reads slowly',
        () async {
      final source = ChunkedAudioSource(streamFor(length: file.length),
          onFatalError: (_) {}, cache: target());
      final response = await source.request(0, 1000);
      final head = await response.stream.expand((b) => b).toList();
      expect(head, file.sublist(0, 1000));
      // The download continues on its own up to the end of the file.
      for (var i = 0; i < 50 && !File('${dir.path}/t.m4a').existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(File('${dir.path}/t.m4a').readAsBytesSync(), file);
      // The player then reads the rest from disk: no new request.
      final before = rangesSeen.length;
      final rest = await (await source.request(1000)).stream.expand((b) => b).toList();
      expect(rest, file.sublist(1000));
      expect(rangesSeen.length, before);
      expect(rangesSeen, ['bytes=0-524287', 'bytes=524288-${file.length - 1}']);
    });
  });
}
