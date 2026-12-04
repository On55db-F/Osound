import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osound/data/cache/audio_cache.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('clear keeps the playing track and downloads in progress', () async {
    final base = await Directory.systemTemp.createTemp('osound_cache');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => base.path,
    );
    final cache = await AudioCache.create();
    final m4a = [0, 0, 0, 0x18, ...'ftypdash'.codeUnits];
    cache.fileFor('done').writeAsBytesSync([...m4a, ...List.filled(988, 1)]);
    cache.fileFor('playing').writeAsBytesSync([...m4a, ...List.filled(488, 1)]);
    cache.fileFor('page').writeAsBytesSync('<html>blocked</html>'.codeUnits);
    cache.partFor('next').writeAsBytesSync(List.filled(100, 1));
    cache.metaFor('next').writeAsStringSync('4000');

    // A web page kept by an older version is never served as a track.
    expect(cache.cachedFile('page'), isNull);
    expect(cache.fileFor('page').existsSync(), isFalse);

    final freed = await cache.clear(keepTrackId: 'playing');

    expect(freed, 1000);
    expect(cache.cachedFile('done'), isNull);
    expect(cache.cachedFile('playing'), isNotNull);
    expect(cache.partFor('next').existsSync(), isTrue);
    expect(await cache.sizeInBytes(), 500 + 100 + 4);
    await base.delete(recursive: true);
  });
}
