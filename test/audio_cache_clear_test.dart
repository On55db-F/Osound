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
    cache.fileFor('done').writeAsBytesSync(List.filled(1000, 1));
    cache.fileFor('playing').writeAsBytesSync(List.filled(500, 1));
    cache.partFor('next').writeAsBytesSync(List.filled(100, 1));
    cache.metaFor('next').writeAsStringSync('4000');

    final freed = await cache.clear(keepTrackId: 'playing');

    expect(freed, 1000);
    expect(cache.cachedFile('done'), isNull);
    expect(cache.cachedFile('playing'), isNotNull);
    expect(cache.partFor('next').existsSync(), isTrue);
    expect(await cache.sizeInBytes(), 500 + 100 + 4);
    await base.delete(recursive: true);
  });
}
