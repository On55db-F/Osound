// =============================================================================
// Sound settings: volume normalization, equalizer, volume limiter.
//
// Everything here is plain math, applied by OsoundAudioHandler:
//
//  - Normalization. YouTube measures each track's loudness and reports it as
//    `loudnessDb`: how many dB the track is above (positive) or below
//    (negative) its reference level. Osound applies the opposite gain, so
//    every song plays at about the same loudness. Lowering is done with the
//    player volume (free, every platform). Raising a quiet track needs a
//    gain above 1, done by Android's LoudnessEnhancer effect, capped at
//    +6 dB; iOS only lowers. When the loudness is unknown (stream from an
//    Invidious / Piped server, which don't pass it on), a fixed "safe gain"
//    close to the typical correction is used, so unknown tracks don't jump
//    out between normalized ones.
//
//  - Equalizer. Android's system Equalizer effect, attached to Osound's
//    player only. Phones expose their own bands (usually 5: 60 Hz to
//    14 kHz). Presets and the user's curve are stored as (frequency, gain)
//    points and interpolated onto whatever bands the phone has, so a curve
//    exported on one phone works on another.
//
//  - Limiter. A ceiling on Osound's own digital output, in dBFS (0 dBFS is
//    the loudest a digital signal can be). Music is mastered up to 0 dBFS,
//    so scaling the output by the ceiling guarantees the peaks stay below
//    it; equalizer boosts are taken into account. It is the same on every
//    phone and every output. It does NOT measure the loudness in the ears
//    (dB SPL): that depends on the headphones and the system volume.
// =============================================================================

import 'dart:math' as math;

// -----------------------------------------------------------------------------
// Normalization + limiter
// -----------------------------------------------------------------------------

/// Gain used when a track's loudness is unknown: about the median correction
/// of today's masters (YouTube reports +4 to +8 dB for most pop songs).
const kUnknownLoudnessGainDb = -5.0;

/// Max boost of a quiet track (Android only). Beyond that, noise and
/// distortion come up with the music.
const kMaxBoostDb = 6.0;

/// Max cut of a very loud track.
const kMaxCutDb = -15.0;

/// Normalization gain (dB) for a track whose loudness is [loudnessDb].
double normalizationGainDb(double? loudnessDb) {
  if (loudnessDb == null || loudnessDb.isNaN) return kUnknownLoudnessGainDb;
  return (-loudnessDb).clamp(kMaxCutDb, kMaxBoostDb);
}

/// Allowed limiter ceilings in dBFS (0 = no limiter).
const limiterChoices = [0, -1, -3, -6, -10, -15, -20];

/// What the player must do to produce the requested output.
class OutputGain {
  const OutputGain({required this.volume, required this.boostDb});

  /// Player volume, 0 to 1.
  final double volume;

  /// Extra gain from Android's LoudnessEnhancer (0 = effect off).
  final double boostDb;

  @override
  String toString() =>
      'OutputGain(volume: ${volume.toStringAsFixed(3)}, boost: ${boostDb.toStringAsFixed(1)} dB)';
}

/// Combines normalization, equalizer boosts and the limiter.
///
/// [normalizationDb]: gain from [normalizationGainDb], or 0 when
/// normalization is off. [eqPeakDb]: the biggest equalizer boost (0 if the
/// equalizer is off or only cuts). [limiterDb]: ceiling in dBFS, 0 = off.
/// [canBoost]: false where gains above 1 are impossible (iOS).
OutputGain computeOutputGain({
  required double normalizationDb,
  double eqPeakDb = 0,
  int limiterDb = 0,
  required bool canBoost,
}) {
  var gain = normalizationDb;
  if (limiterDb < 0) {
    // Peak after every stage must stay at or below the ceiling.
    final peak = gain + math.max(0, eqPeakDb);
    if (peak > limiterDb) gain -= peak - limiterDb;
  }
  if (gain > 0) {
    return OutputGain(volume: 1, boostDb: canBoost ? math.min(gain, kMaxBoostDb) : 0);
  }
  return OutputGain(volume: dbToLinear(gain), boostDb: 0);
}

double dbToLinear(double db) => math.pow(10, db / 20).toDouble();

// -----------------------------------------------------------------------------
// Equalizer
// -----------------------------------------------------------------------------

/// One point of an equalizer curve.
typedef EqPoint = ({double hz, double db});

/// Max gain the user can set on a band (most phones allow ±15 dB; ±12 keeps
/// away from distortion).
const kMaxEqGainDb = 12.0;

/// Center frequencies of the usual Android equalizer (shown until the
/// phone's own bands are known).
const kDefaultEqFrequencies = [60.0, 230.0, 910.0, 3600.0, 14000.0];

/// Built-in equalizer presets. [custom] is the user's own curve.
enum EqPreset {
  flat,
  bassBoost,
  trebleBoost,
  vocal,
  rock,
  pop,
  electronic,
  classical,
  acoustic,
  custom,
}

/// Gains of each built-in preset at [kDefaultEqFrequencies].
const _presetGains = <EqPreset, List<double>>{
  EqPreset.flat: [0, 0, 0, 0, 0],
  EqPreset.bassBoost: [6, 4, 0, 0, 0],
  EqPreset.trebleBoost: [0, 0, 0, 3, 6],
  EqPreset.vocal: [-2, -1, 3, 3, 0],
  EqPreset.rock: [4, 2, -1, 2, 4],
  EqPreset.pop: [-1, 2, 4, 2, -1],
  EqPreset.electronic: [5, 3, 0, 2, 4],
  EqPreset.classical: [3, 2, -1, 2, 3],
  EqPreset.acoustic: [3, 1, 1, 2, 2],
};

/// Curve of [preset] ([custom] for [EqPreset.custom]).
List<EqPoint> eqCurve(EqPreset preset, List<EqPoint> custom) {
  if (preset == EqPreset.custom) return custom.isEmpty ? flatCurve() : custom;
  final gains = _presetGains[preset]!;
  return [
    for (var i = 0; i < kDefaultEqFrequencies.length; i++)
      (hz: kDefaultEqFrequencies[i], db: gains[i]),
  ];
}

List<EqPoint> flatCurve() => [for (final hz in kDefaultEqFrequencies) (hz: hz, db: 0.0)];

/// Gain of [curve] at [hz], interpolated on a log-frequency scale (flat
/// beyond the first and last points).
double eqGainAt(List<EqPoint> curve, double hz) {
  if (curve.isEmpty) return 0;
  final points = [...curve]..sort((a, b) => a.hz.compareTo(b.hz));
  if (hz <= points.first.hz) return points.first.db;
  if (hz >= points.last.hz) return points.last.db;
  for (var i = 1; i < points.length; i++) {
    final a = points[i - 1], b = points[i];
    if (hz <= b.hz) {
      final t = (math.log(hz) - math.log(a.hz)) / (math.log(b.hz) - math.log(a.hz));
      return a.db + (b.db - a.db) * t;
    }
  }
  return points.last.db;
}

/// Biggest boost of [curve] (0 if it only cuts).
double eqPeakDb(List<EqPoint> curve) =>
    curve.fold(0.0, (peak, p) => math.max(peak, p.db));

/// Validated copy of a stored or imported curve: finite values, gains
/// clamped, audible frequency range, at most 32 points. Null if unusable.
List<EqPoint>? sanitizeCurve(Object? raw) {
  if (raw is! List || raw.isEmpty || raw.length > 32) return null;
  final points = <EqPoint>[];
  for (final item in raw) {
    if (item is! List || item.length != 2) return null;
    final hz = item[0], db = item[1];
    if (hz is! num || db is! num || !hz.isFinite || !db.isFinite) return null;
    if (hz < 20 || hz > 22000) return null;
    points.add((hz: hz.toDouble(), db: db.toDouble().clamp(-kMaxEqGainDb, kMaxEqGainDb)));
  }
  return points;
}

/// Storable form of a curve ([[hz, db], …]).
List<List<double>> curveToJson(List<EqPoint> curve) =>
    [for (final p in curve) [p.hz, p.db]];

/// Everything the player needs to shape the sound, read from the settings.
class SoundConfig {
  const SoundConfig({
    this.normalization = true,
    this.eqEnabled = false,
    this.eqPreset = EqPreset.flat,
    this.eqCustom = const [],
    this.limiterDb = 0,
  });

  final bool normalization;
  final bool eqEnabled;
  final EqPreset eqPreset;
  final List<EqPoint> eqCustom;
  final int limiterDb;

  List<EqPoint> get curve => eqCurve(eqPreset, eqCustom);

  /// Biggest boost actually applied by the equalizer.
  double get activeEqPeakDb => eqEnabled ? eqPeakDb(curve) : 0;
}
