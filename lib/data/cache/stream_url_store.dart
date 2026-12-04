// =============================================================================
// StreamUrlStore: resolved stream addresses kept on the device, so a track
// played recently starts without asking the source again after the app was
// closed (saves 0.5 to 3 s and a few requests). Entries are dropped when
// they expire (stream URLs are signed for a few hours) or fail.
// =============================================================================

import 'package:hive_ce/hive.dart';

import '../sources/music_source.dart';

class StreamUrlStore {
  StreamUrlStore._(this._box);

  final Box<Map> _box;

  static const _maxEntries = 100;

  /// A URL that expires sooner than this is not reused.
  static const _safetyMargin = Duration(minutes: 10);

  static Future<StreamUrlStore> open() async {
    final store = StreamUrlStore._(await Hive.openBox<Map>('streams'));
    store._dropExpired();
    return store;
  }

  ResolvedStream? get(String trackId) {
    final raw = _box.get(trackId);
    if (raw == null) return null;
    final stream = _decode(raw);
    if (stream == null || _expiresSoon(stream)) {
      _box.delete(trackId).ignore();
      return null;
    }
    return stream;
  }

  void put(String trackId, ResolvedStream stream) {
    if (stream.expiresAt == null || _expiresSoon(stream)) return;
    _box.put(trackId, {
      'url': stream.url.toString(),
      'headers': stream.headers,
      'mime': stream.mimeType,
      'bitrate': stream.bitrate,
      'expires': stream.expiresAt!.millisecondsSinceEpoch,
      'length': stream.contentLength,
      'strategy': stream.strategy,
      'loudness': stream.loudnessDb,
      'origin': stream.origin,
    }).ignore();
    if (_box.length > _maxEntries) _dropExpired(keep: _maxEntries);
  }

  void remove(String trackId) => _box.delete(trackId).ignore();

  int get length => _box.length;

  Future<void> clear() => _box.clear();

  static bool _expiresSoon(ResolvedStream s) =>
      s.expiresAt != null &&
      s.expiresAt!.isBefore(DateTime.now().add(_safetyMargin));

  static ResolvedStream? _decode(Map raw) {
    final url = Uri.tryParse(raw['url'] as String? ?? '');
    final expires = raw['expires'] as int?;
    if (url == null || expires == null) return null;
    return ResolvedStream(
      url: url,
      headers: (raw['headers'] as Map?)?.cast<String, String>() ?? const {},
      mimeType: raw['mime'] as String?,
      bitrate: raw['bitrate'] as int?,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(expires),
      contentLength: raw['length'] as int?,
      strategy: raw['strategy'] as String? ?? '',
      loudnessDb: (raw['loudness'] as num?)?.toDouble(),
      origin: raw['origin'] as String?,
    );
  }

  /// Removes expired entries, then the ones expiring first beyond [keep].
  void _dropExpired({int keep = _maxEntries}) {
    final now = DateTime.now().add(_safetyMargin).millisecondsSinceEpoch;
    final live = <MapEntry<dynamic, int>>[];
    final dead = <dynamic>[];
    for (final key in _box.keys) {
      final expires = _box.get(key)?['expires'] as int?;
      if (expires == null || expires < now) {
        dead.add(key);
      } else {
        live.add(MapEntry(key, expires));
      }
    }
    if (live.length > keep) {
      live.sort((a, b) => a.value.compareTo(b.value));
      dead.addAll(live.take(live.length - keep).map((e) => e.key));
    }
    if (dead.isNotEmpty) _box.deleteAll(dead).ignore();
  }
}
