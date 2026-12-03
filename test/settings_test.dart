import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:osound/data/settings/app_settings.dart';
import 'package:osound/ui/settings/settings_widgets.dart';

void main() {
  late Directory dir;
  late AppSettings settings;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('osound_settings');
    Hive.init(dir.path);
    settings = await AppSettings.open();
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('defaults', () {
    expect(settings.advancedMode, isFalse);
    expect(settings.audioCacheLimitMb, 512);
    expect(settings.prefetchNext, isTrue);
    expect(settings.keepHistory, isTrue);
    expect(settings.historySize, 50);
    expect(settings.rememberYouTubeSession, isTrue);
    expect(settings.privateScreen, isFalse);
    expect(settings.reduceMotion, isFalse);
  });

  test('values are saved', () async {
    await settings.setAudioCacheLimitMb(1024);
    await settings.setHistorySize(200);
    await settings.setKeepHistory(false);
    await settings.setPrivateScreen(true);
    await settings.setReduceMotion(true);
    expect(settings.reduceMotion, isTrue);
    expect(settings.audioCacheLimitMb, 1024);
    expect(settings.historySize, 200);
    expect(settings.keepHistory, isFalse);
    expect(settings.privateScreen, isTrue);
  });

  test('out-of-range or corrupted values fall back to defaults', () async {
    final box = Hive.box<dynamic>('settings');
    await box.putAll({
      'audioCacheLimitMb': 999999,
      'historySize': -1,
      'keepHistory': 'yes',
      'privateScreen': 1,
      'streamServerMode': 'hacked',
      'updateChannel': 42,
    });
    expect(settings.audioCacheLimitMb, 512);
    expect(settings.historySize, 50);
    expect(settings.keepHistory, isTrue);
    expect(settings.privateScreen, isFalse);
    expect(settings.streamServerMode, StreamServerMode.auto);
    expect(settings.updateChannel, UpdateChannel.all);
  });

  test('setters refuse values outside the allowed choices', () {
    expect(() => settings.setAudioCacheLimitMb(3), throwsArgumentError);
    expect(() => settings.setHistorySize(100000), throwsArgumentError);
  });

  test('resetPreferences keeps bookkeeping values', () async {
    await settings.setAdvancedMode(true);
    await settings.setReduceMotion(true);
    await settings.setUpdateChannel(UpdateChannel.manual);
    await settings.setLastRunVersion('0.6.0');
    await settings.setPublicInstances(['https://a.example']);
    await settings.resetPreferences();
    expect(settings.advancedMode, isFalse);
    expect(settings.reduceMotion, isFalse);
    expect(settings.updateChannel, UpdateChannel.all);
    expect(settings.lastRunVersion, '0.6.0');
    expect(settings.publicInstances.urls, ['https://a.example']);
  });

  test('isLocalHost', () {
    for (final h in ['localhost', 'nas.local', '192.168.1.2', '10.0.0.1', '172.20.0.1', '127.0.0.1']) {
      expect(isLocalHost(h), isTrue, reason: h);
    }
    for (final h in ['example.org', '8.8.8.8', '172.32.0.1', '192.169.0.1', '1.2.3']) {
      expect(isLocalHost(h), isFalse, reason: h);
    }
  });

  test('formatBytes / formatMegabytes', () {
    expect(formatBytes(512), '512 o');
    expect(formatBytes(2048), '2 Ko');
    expect(formatBytes(12 * 1024 * 1024 + 300 * 1024), '12,3 Mo');
    expect(formatMegabytes(512), '512 Mo');
    expect(formatMegabytes(2048), '2 Go');
  });
}
