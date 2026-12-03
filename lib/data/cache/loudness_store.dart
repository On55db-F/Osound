// =============================================================================
// LoudnessStore: the loudness of tracks already played (track id → dB), kept
// on the device so a track replayed from the disk cache, with no request to
// the source, is still normalized. A few bytes per track, bounded.
// =============================================================================

import 'package:hive_ce/hive.dart';

class LoudnessStore {
  LoudnessStore._(this._box);

  final Box<double> _box;

  /// Bounded like the audio cache (2 GB max ≈ 2,000 tracks).
  static const _maxEntries = 3000;

  static Future<LoudnessStore> open() async =>
      LoudnessStore._(await Hive.openBox<double>('loudness'));

  double? get(String trackId) => _box.get(trackId);

  void put(String trackId, double loudnessDb) {
    if (!loudnessDb.isFinite || _box.get(trackId) == loudnessDb) return;
    _box.put(trackId, loudnessDb).ignore();
    if (_box.length > _maxEntries) {
      // Hive sorts its keys, so these are arbitrary entries: a forgotten
      // value only means the safe gain until the track is resolved again.
      _box.deleteAll(_box.keys.take(_box.length - _maxEntries).toList()).ignore();
    }
  }

  Future<void> clear() => _box.clear();

  /// Settings > Your data > "Clear everything".
  static Future<void> clearIfOpen() async {
    if (Hive.isBoxOpen('loudness')) await Hive.box<double>('loudness').clear();
  }
}
