// =============================================================================
// Audio quality: which of the stream formats offered by the source is played.
//
// YouTube (and so Invidious / Piped) offers the same track in a few audio
// formats. The usual ones:
//   itag 139  AAC (audio/mp4)    ~48 kbit/s
//   itag 140  AAC (audio/mp4)    ~128 kbit/s
//   itag 249  Opus (audio/webm)  ~50 kbit/s
//   itag 250  Opus (audio/webm)  ~70 kbit/s
//   itag 251  Opus (audio/webm)  ~160 kbit/s
//
// Choices (Settings > Sound > Audio quality):
//  - Max: the highest bitrate the phone can play (Opus 160 on Android, AAC
//    128 on iOS, whose player has no WebM/Opus support).
//  - High: AAC ~128 kbit/s, hardware-decoded on almost every phone. This was
//    the only behavior before 1.0.0.
//  - Medium: ~70 kbit/s (Opus 70 on Android, AAC 48 on iOS).
//  - Low: ~50 kbit/s, the smallest download.
//  - Automatic: Low, Medium or High from the download speed measured on the
//    last songs ([NetworkSpeed]). It never goes to Max: Opus is decoded by
//    the CPU on many phones, and Automatic is meant to stay battery-light.
//
// Matching is done on the bitrate the source reports, not on the itag
// number, so it keeps working if new formats appear.
// =============================================================================

/// Audio quality setting.
enum AudioQuality { auto, max, high, medium, low }

/// Target bitrate (kbit/s) of each fixed quality; null for Max (no cap).
int? targetKbps(AudioQuality quality) => switch (quality) {
      AudioQuality.max => null,
      AudioQuality.high || AudioQuality.auto => 128,
      AudioQuality.medium => 70,
      AudioQuality.low => 48,
    };

/// The fixed quality Automatic stands for at a measured download speed
/// (kbit/s, null when nothing was measured yet: High, today's default).
AudioQuality autoQualityFor(double? kbps) {
  if (kbps == null) return AudioQuality.high;
  if (kbps >= 600) return AudioQuality.high;
  if (kbps >= 200) return AudioQuality.medium;
  return AudioQuality.low;
}

/// Resolves [quality] to a fixed one (Automatic follows [NetworkSpeed]).
AudioQuality effectiveQuality(AudioQuality quality, {double? measuredKbps}) =>
    quality == AudioQuality.auto ? autoQualityFor(measuredKbps) : quality;

/// Picks the format to play among [items] for [quality] (already resolved,
/// not [AudioQuality.auto]).
///
/// [mime] and [bitrate] (bit/s) read a format. [allowWebm]: whether the
/// player can play WebM/Opus (false on iOS). AAC/MP4 is preferred at equal
/// quality: hardware-decoded, plays everywhere.
T pickAudioFormat<T>(
  List<T> items, {
  required String Function(T) mime,
  required int Function(T) bitrate,
  required AudioQuality quality,
  required bool allowWebm,
}) {
  assert(items.isNotEmpty);
  bool isMp4(T f) => mime(f).startsWith('audio/mp4');
  final mp4 = items.where(isMp4).toList();

  // High is AAC by definition; Max/Medium/Low may use Opus where it plays.
  final useWebm = allowWebm && quality != AudioQuality.high;
  final pool = useWebm || mp4.isEmpty ? [...items] : mp4;

  // Highest bitrate first.
  pool.sort((a, b) => bitrate(b).compareTo(bitrate(a)));

  final target = targetKbps(quality);
  // Reported bitrates are a bit above the nominal ones (itag 140 reports
  // ~130 kbit/s): 20 % margin. Everything above the target: the smallest.
  final limit = target == null ? null : target * 1000 * 1.2;
  final chosen = pool.firstWhere(
    (f) => limit == null || bitrate(f) <= limit,
    orElse: () => pool.last,
  );
  // AAC at (nearly) the same bitrate is preferred: hardware-decoded.
  if (isMp4(chosen)) return chosen;
  for (final f in pool) {
    if (isMp4(f) &&
        (bitrate(chosen) - bitrate(f)).abs() <= 8000 &&
        (limit == null || bitrate(f) <= limit)) {
      return f;
    }
  }
  return chosen;
}

/// Download speed measured on the audio chunks (bytes over time), as a
/// moving average. Nothing is sent anywhere and no extra request is made:
/// it only times the downloads that happen anyway.
class NetworkSpeed {
  NetworkSpeed._();

  static final instance = NetworkSpeed._();

  double? _kbps;
  DateTime? _at;

  /// A measure older than this says nothing about the current network
  /// (Wi-Fi left, train…): Automatic falls back to High.
  static const maxAge = Duration(minutes: 10);

  /// Latest estimate in kbit/s, or null if nothing recent was measured.
  double? get kbps {
    final at = _at;
    if (at == null || DateTime.now().difference(at) > maxAge) return null;
    return _kbps;
  }

  /// Records a download of [bytes] that took [elapsed]. Small transfers are
  /// ignored (latency dominates, not throughput).
  void record(int bytes, Duration elapsed) {
    if (bytes < 128 * 1024 || elapsed.inMilliseconds < 20) return;
    final sample = bytes * 8 / elapsed.inMilliseconds; // bit/ms = kbit/s
    final previous = kbps;
    _kbps = previous == null ? sample : previous * 0.6 + sample * 0.4;
    _at = DateTime.now();
  }

  /// Tests only.
  void reset() {
    _kbps = null;
    _at = null;
  }
}

/// A resolved quality and whether the player can play WebM/Opus: what a
/// source needs to pick a format.
typedef FormatChoice = ({AudioQuality quality, bool allowWebm});

/// AAC ~128 kbit/s, the behavior before 1.0.0.
const FormatChoice kDefaultFormatChoice = (quality: AudioQuality.high, allowWebm: false);
