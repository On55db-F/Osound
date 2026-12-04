import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:osound/audio/audio_quality.dart';
import 'package:osound/audio/fade_config.dart';
import 'package:osound/audio/sound_settings.dart';
import 'package:osound/core/app_close.dart';
import 'package:osound/core/theme_config.dart';
import 'package:osound/data/settings/app_settings.dart';
import 'package:osound/data/settings/settings_presets.dart';

void main() {
  late Directory dir;
  late AppSettings settings;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('osound_presets');
    Hive.init(dir.path);
    settings = await AppSettings.open();
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('1.0.0 defaults', () {
    expect(settings.closeBehavior, CloseBehavior.idle);
    expect(settings.audioQuality, AudioQuality.high);
    expect(settings.normalization, isTrue);
    expect(settings.equalizerEnabled, isFalse);
    expect(settings.equalizerPreset, EqPreset.flat);
    expect(settings.limiterDb, 0);
  });

  test('a ready-made preset only changes what it is about', () async {
    await settings.setLimiterDb(-10);
    await readyPresetValues(ReadyPreset.batterySaver).applyTo(settings);
    expect(settings.audioQuality, AudioQuality.medium);
    expect(settings.reduceMotion, isTrue);
    expect(settings.audioCacheLimitMb, 1024);
    expect(settings.limiterDb, -10); // hearing safety is never overridden
  });

  test('custom presets survive a reset and round-trip through a file', () async {
    await settings.setAudioQuality(AudioQuality.max);
    await settings.setEqualizerEnabled(true);
    await settings.setEqualizerPreset(EqPreset.custom);
    await settings.setEqualizerCustom([(hz: 60.0, db: 4.0), (hz: 3600.0, db: -2.0)]);
    final preset = CustomPreset(
      name: 'Bus',
      values: PresetValues.capture(settings, reduceMotion: false),
    );
    await saveCustomPresets(settings, [null, preset, null]);
    await settings.resetPreferences();
    expect(settings.audioQuality, AudioQuality.high);

    final slots = loadCustomPresets(settings);
    expect(slots[0], isNull);
    expect(slots[1]!.name, 'Bus');

    final file = encodePresetsFile(slots, appVersion: '1.0.0');
    final decoded = decodePresetsFile(utf8.encode(file))!;
    expect(decoded.keys, [2]);
    await decoded[2]!.values.applyTo(settings);
    expect(settings.audioQuality, AudioQuality.max);
    expect(settings.equalizerPreset, EqPreset.custom);
    expect(settings.equalizerCustom.first.db, 4.0);
  });

  test('untrusted files are validated', () {
    List<int> json(Object o) => utf8.encode(jsonEncode(o));
    expect(decodePresetsFile(utf8.encode('not json')), isNull);
    expect(decodePresetsFile(json({'format': 'other', 'version': 1, 'presets': []})), isNull);
    expect(
      decodePresetsFile(json({'format': kPresetsFileFormat, 'version': 99, 'presets': []})),
      isNull,
    );
    expect(decodePresetsFile(List.filled(kMaxPresetsFileBytes + 1, 32)), isNull);

    final result = decodePresetsFile(
      json({
        'format': kPresetsFileFormat,
        'version': 1,
        'presets': [
          // Bad values are dropped, good ones kept; no slot: first free one.
          {
            'name': 'Night\nmode',
            'settings': {
              'audioQuality': 'ultra',
              'limiterDb': -6,
              'audioCacheLimitMb': 999999,
              'streamServer': 'https://evil.example',
            },
          },
          {
            'slot': 1,
            'name': 'A',
            'settings': {'normalization': false},
          },
          {
            'slot': 2,
            'name': 'Empty',
            'settings': {'unknown': true},
          },
        ],
      }),
    )!;
    expect(result.keys.toList()..sort(), [1, 2]);
    expect(result[1]!.values.normalization, isFalse);
    final night = result[2]!;
    expect(night.name, 'Night mode');
    expect(night.values.audioQuality, isNull);
    expect(night.values.limiterDb, -6);
    expect(night.values.audioCacheLimitMb, isNull);
    expect(night.values.toJson().keys, ['limiterDb']);
  });

  group('app close behavior', () {
    late CloseBehavior behavior;
    late int stops;
    late AppCloseController c;

    setUp(() {
      behavior = CloseBehavior.idle;
      stops = 0;
      c = AppCloseController(
        behavior: () => behavior,
        shutdown: () async => stops++,
        idleDelay: const Duration(milliseconds: 40),
      );
    });

    tearDown(() => c.dispose());

    test('idle: stops after the delay in the background with nothing playing', () async {
      c.onLifecycle(AppLifecycleState.hidden);
      c.onLifecycle(AppLifecycleState.paused);
      expect(c.countingDown, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(stops, 1);
    });

    test('idle: playing or coming back cancels the countdown', () async {
      c.onLifecycle(AppLifecycleState.paused);
      c.onPlaying(true);
      expect(c.countingDown, isFalse);
      c.onPlaying(false);
      expect(c.countingDown, isTrue);
      c.onLifecycle(AppLifecycleState.resumed);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(stops, 0);
    });

    test('leave screen: stops right away, even while playing', () {
      behavior = CloseBehavior.leaveScreen;
      c.onPlaying(true);
      c.onLifecycle(AppLifecycleState.inactive);
      expect(stops, 0);
      c.onLifecycle(AppLifecycleState.hidden);
      c.onLifecycle(AppLifecycleState.paused);
      expect(stops, 1);
    });

    test('window closed: no countdown, stops when the window goes', () async {
      behavior = CloseBehavior.windowClosed;
      c.onLifecycle(AppLifecycleState.paused);
      expect(c.countingDown, isFalse);
      c.onLifecycle(AppLifecycleState.detached);
      expect(stops, 1);
    });
  });

  group('1.9.1: theme, infinite play and transitions in presets and backups', () {
    test('round-trip through JSON', () async {
      await settings.setInfinitePlay(false);
      await settings.setFadeConfig(
        const FadeConfig(
          crossfade: true,
          crossfadeSeconds: 10,
          smoothControls: false,
          controlFadeMs: 500,
        ),
      );
      await settings.setThemeConfig(
        const ThemeConfig(kind: ThemeKind.image)
            .copyWith(image: 'aurora', blur: true, accent: 0xFFE91E63),
      );
      final json = jsonDecode(
        jsonEncode(PresetValues.capture(settings, reduceMotion: false).toJson()),
      );
      expect(json['theme']['accent'], '#E91E63');

      await settings.resetPreferences();
      await PresetValues.fromJson(json).applyTo(settings);
      expect(settings.infinitePlay, isFalse);
      expect(settings.fadeConfig.crossfadeSeconds, 10);
      expect(settings.fadeConfig.smoothControls, isFalse);
      expect(settings.fadeConfig.controlFadeMs, 500);
      expect(settings.themeConfig.kind, ThemeKind.image);
      expect(settings.themeConfig.image, 'aurora');
      expect(settings.themeConfig.blur, isTrue);
      expect(settings.themeConfig.accent, 0xFFE91E63);
    });

    test('a theme with the user\'s own photo is never shared', () {
      const photo = ThemeConfig(kind: ThemeKind.image);
      expect(shareableTheme(photo.copyWith(image: ThemeConfig.customImage)), isNull);
      // Another kind of theme keeps its colors, without the photo.
      final colors = shareableTheme(
        const ThemeConfig(kind: ThemeKind.colors)
            .copyWith(image: ThemeConfig.customImage, accent: 0xFF2196F3),
      )!;
      expect(colors.image, ThemeConfig.defaultImage);
      expect(colors.accent, 0xFF2196F3);
    });

    test('an unknown picture or bad values in a file are refused', () {
      final values = PresetValues.fromJson({
        'theme': {
          'kind': 'image',
          'image': 'custom',
          'accent': '#123456',
          'background': '#000000',
          'blur': true,
        },
        'transitions': {'crossfade': true, 'crossfadeSeconds': 999},
      });
      expect(values.theme, isNull);
      expect(values.fades, isNull);
    });
  });
}
