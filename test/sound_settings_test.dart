import 'package:flutter_test/flutter_test.dart';
import 'package:osound/audio/audio_quality.dart';
import 'package:osound/audio/sound_settings.dart';

typedef F = ({String mime, int bitrate});

void main() {
  // The usual YouTube audio formats, with the bitrates the API reports.
  const formats = <F>[
    (mime: 'audio/mp4; codecs="mp4a.40.5"', bitrate: 49000), // 139
    (mime: 'audio/mp4; codecs="mp4a.40.2"', bitrate: 130000), // 140
    (mime: 'audio/webm; codecs="opus"', bitrate: 53000), // 249
    (mime: 'audio/webm; codecs="opus"', bitrate: 71000), // 250
    (mime: 'audio/webm; codecs="opus"', bitrate: 150000), // 251
  ];

  F pick(AudioQuality q, {required bool webm}) => pickAudioFormat(formats,
      mime: (f) => f.mime, bitrate: (f) => f.bitrate, quality: q, allowWebm: webm);

  group('audio quality', () {
    test('Android picks Opus where it fits, AAC for High', () {
      expect(pick(AudioQuality.max, webm: true).bitrate, 150000);
      expect(pick(AudioQuality.high, webm: true).bitrate, 130000);
      expect(pick(AudioQuality.medium, webm: true).bitrate, 71000);
      // AAC 49 is preferred to Opus 53: same quality, hardware-decoded.
      expect(pick(AudioQuality.low, webm: true).bitrate, 49000);
    });

    test('iOS (no WebM) stays on AAC', () {
      expect(pick(AudioQuality.max, webm: false).bitrate, 130000);
      expect(pick(AudioQuality.high, webm: false).bitrate, 130000);
      expect(pick(AudioQuality.medium, webm: false).bitrate, 49000);
      expect(pick(AudioQuality.low, webm: false).bitrate, 49000);
    });

    test('falls back to the smallest format above the target', () {
      final only = <F>[(mime: 'audio/mp4', bitrate: 130000)];
      final f = pickAudioFormat(only,
          mime: (f) => f.mime,
          bitrate: (f) => f.bitrate,
          quality: AudioQuality.low,
          allowWebm: true);
      expect(f.bitrate, 130000);
    });

    test('Automatic follows the measured speed and never goes to Max', () {
      expect(autoQualityFor(null), AudioQuality.high);
      expect(autoQualityFor(50000), AudioQuality.high);
      expect(autoQualityFor(300), AudioQuality.medium);
      expect(autoQualityFor(100), AudioQuality.low);
      expect(effectiveQuality(AudioQuality.max, measuredKbps: 10), AudioQuality.max);
    });

    test('speed estimate ignores tiny transfers', () {
      final speed = NetworkSpeed.instance..reset();
      speed.record(1000, const Duration(milliseconds: 100));
      expect(speed.kbps, isNull);
      speed.record(1024 * 1024, const Duration(seconds: 1));
      expect(speed.kbps, closeTo(8388.6, 0.1));
      speed.reset();
    });
  });

  group('normalization and limiter', () {
    test('opposite of the reported loudness, bounded', () {
      expect(normalizationGainDb(5.5), -5.5);
      expect(normalizationGainDb(-3), 3);
      expect(normalizationGainDb(-20), kMaxBoostDb);
      expect(normalizationGainDb(40), kMaxCutDb);
      expect(normalizationGainDb(null), kUnknownLoudnessGainDb);
    });

    test('cuts use the volume, boosts the Android enhancer', () {
      final cut = computeOutputGain(normalizationDb: -6, canBoost: true);
      expect(cut.volume, closeTo(0.501, 0.001));
      expect(cut.boostDb, 0);
      final boost = computeOutputGain(normalizationDb: 3, canBoost: true);
      expect(boost.volume, 1);
      expect(boost.boostDb, 3);
      final ios = computeOutputGain(normalizationDb: 3, canBoost: false);
      expect(ios.volume, 1);
      expect(ios.boostDb, 0);
    });

    test('the limiter keeps the peak at or below the ceiling', () {
      // +3 dB normalization, +6 dB equalizer boost, ceiling -6 dBFS: the
      // overall gain becomes -12 dB so the peak is -12 + 6 = -6 dBFS.
      final g = computeOutputGain(
          normalizationDb: 3, eqPeakDb: 6, limiterDb: -6, canBoost: true);
      expect(g.boostDb, 0);
      expect(g.volume, closeTo(dbToLinear(-12), 1e-9));
      // Already quiet enough: unchanged.
      final quiet = computeOutputGain(normalizationDb: -10, limiterDb: -6, canBoost: true);
      expect(quiet.volume, closeTo(dbToLinear(-10), 1e-9));
    });
  });

  group('equalizer', () {
    test('presets map onto any set of bands', () {
      final curve = eqCurve(EqPreset.bassBoost, const []);
      expect(eqGainAt(curve, 60), 6);
      expect(eqGainAt(curve, 30), 6); // flat below the first point
      expect(eqGainAt(curve, 14000), 0);
      final mid = eqGainAt(curve, 120); // between 60 Hz (+6) and 230 Hz (+4)
      expect(mid, inExclusiveRange(4, 6));
      expect(eqPeakDb(curve), 6);
    });

    test('stored curves are validated', () {
      expect(sanitizeCurve([[60, 3], [14000, -2]]), [(hz: 60.0, db: 3.0), (hz: 14000.0, db: -2.0)]);
      expect(sanitizeCurve([[60, 99]])!.single.db, kMaxEqGainDb);
      expect(sanitizeCurve([[5, 0]]), isNull);
      expect(sanitizeCurve('nope'), isNull);
      expect(sanitizeCurve([[60, double.nan]]), isNull);
    });
  });
}
