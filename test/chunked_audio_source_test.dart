// Tests of the chunked download against a small local HTTP server that
// handles Range requests, like YouTube's audio servers.

// ignore_for_file: experimental_member_use

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:osound/audio/chunked_audio_source.dart';
import 'package:osound/data/sources/music_source.dart';

void main() {
  late HttpServer server;
  late Uint8List file;
  final rangesSeen = <String>[];
  var forbidden = false;

  setUpAll(() async {
    // 1.3 MB file: a 512 KB chunk, then the rest (under 1 MB).
    file = Uint8List.fromList(
        List.generate(ChunkedAudioSource.chunkSize * 2 + 300000, (i) => i % 251));
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final range = request.headers.value('range');
      rangesSeen.add(range ?? '');
      if (forbidden) {
        request.response.statusCode = 403;
        await request.response.close();
        return;
      }
      final match = RegExp(r'bytes=(\d+)-(\d+)').firstMatch(range ?? '');
      final start = int.parse(match!.group(1)!);
      final end = int.parse(match.group(2)!).clamp(0, file.length - 1);
      request.response
        ..statusCode = 206
        ..headers.set('content-range', 'bytes $start-$end/${file.length}')
        ..headers.contentLength = end - start + 1
        ..add(file.sublist(start, end + 1));
      await request.response.close();
    });
  });

  tearDownAll(() => server.close(force: true));
  setUp(() {
    rangesSeen.clear();
    forbidden = false;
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
