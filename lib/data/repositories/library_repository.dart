// =============================================================================
// LibraryRepository: local storage (Hive CE) of user metadata.
//
//  - favorites  : box "favorites"  -> key = trackId, value = Track.toMap()
//  - recents    : box "recents"    -> key = trackId, value = map + playedAt
//  - playlists  : box "playlists"  -> key = playlistId, value = {name, tracks}
//
// Why Hive CE rather than Isar? Isar is no longer maintained (last
// release 3.1.0 in 2023, build issues with recent AGP versions). hive_ce is
// the maintained fork of Hive, pure Dart, very light, and we store plain
// Maps: no build_runner, no generated adapters.
//
// Everything stays on the device. Nothing is ever sent anywhere.
// =============================================================================

import 'dart:async';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/track.dart';

class Playlist {
  const Playlist({required this.id, required this.name, required this.tracks});

  final String id;
  final String name;
  final List<Track> tracks;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'tracks': tracks.map((t) => t.toMap()).toList(),
      };

  factory Playlist.fromMap(Map<dynamic, dynamic> map) => Playlist(
        id: map['id'] as String,
        name: map['name'] as String,
        tracks: ((map['tracks'] as List?) ?? const [])
            .whereType<Map<dynamic, dynamic>>()
            .map(Track.fromMap)
            .toList(),
      );
}

class LibraryRepository {
  LibraryRepository._(this._favorites, this._recents, this._playlists);

  final Box<Map> _favorites;
  final Box<Map> _recents;
  final Box<Map> _playlists;

  /// Number of tracks kept in the history (Settings screen).
  int maxRecents = 50;

  /// When false, played tracks are not recorded (Settings screen).
  bool recordHistory = true;

  /// Call once at startup (after Hive.initFlutter()).
  static Future<LibraryRepository> open() async {
    final boxes = await Future.wait([
      Hive.openBox<Map>('favorites'),
      Hive.openBox<Map>('recents'),
      Hive.openBox<Map>('playlists'),
    ]);
    return LibraryRepository._(boxes[0], boxes[1], boxes[2]);
  }

  /// Emits the current value, then every change to the box.
  /// Hive notifies in memory (no polling): zero battery cost at rest.
  Stream<T> _watch<T>(Box<Map> box, T Function() read) async* {
    yield read();
    await for (final _ in box.watch()) {
      yield read();
    }
  }

  // ---------------------------------------------------------------------------
  // Favorites
  // ---------------------------------------------------------------------------

  bool isFavorite(String trackId) => _favorites.containsKey(trackId);

  List<Track> get favorites =>
      _favorites.values.map(Track.fromMap).toList().reversed.toList();

  Stream<List<Track>> watchFavorites() => _watch(_favorites, () => favorites);

  Stream<Set<String>> watchFavoriteIds() =>
      _watch(_favorites, () => _favorites.keys.cast<String>().toSet());

  Future<void> toggleFavorite(Track track) => isFavorite(track.id)
      ? _favorites.delete(track.id)
      : _favorites.put(track.id, track.toMap());

  // ---------------------------------------------------------------------------
  // Recently played
  // ---------------------------------------------------------------------------

  List<Track> get recents {
    final entries = _recents.values.toList()
      ..sort((a, b) => ((b['playedAt'] as int?) ?? 0)
          .compareTo((a['playedAt'] as int?) ?? 0));
    return entries.map(Track.fromMap).toList();
  }

  Stream<List<Track>> watchRecents() => _watch(_recents, () => recents);

  /// Last track added to the history in this run.
  String? _lastRecentId;

  Future<void> addRecent(Track track) async {
    if (!recordHistory) return;
    // Same track again (loop, retry): it is already first in the history,
    // no need to write to disk and rebuild the home screen.
    if (track.id == _lastRecentId && _recents.containsKey(track.id)) return;
    _lastRecentId = track.id;
    await _recents.put(track.id, {
      ...track.toMap(),
      'playedAt': DateTime.now().millisecondsSinceEpoch,
    });
    await trimRecents();
  }

  /// Drops the oldest entries beyond [maxRecents].
  Future<void> trimRecents() async {
    if (_recents.length > maxRecents) {
      final sorted = _recents.toMap().entries.toList()
        ..sort((a, b) => ((a.value['playedAt'] as int?) ?? 0)
            .compareTo((b.value['playedAt'] as int?) ?? 0));
      final toRemove =
          sorted.take(_recents.length - maxRecents).map((e) => e.key);
      await _recents.deleteAll(toRemove);
    }
  }

  Future<void> clearRecents() async {
    _lastRecentId = null;
    await _recents.clear();
  }

  /// History with the time of each play, newest first (backup file).
  List<({Track track, DateTime playedAt})> get recentsWithTime {
    final entries = _recents.values.toList()
      ..sort((a, b) => ((b['playedAt'] as int?) ?? 0)
          .compareTo((a['playedAt'] as int?) ?? 0));
    return [
      for (final e in entries)
        (
          track: Track.fromMap(e),
          playedAt: DateTime.fromMillisecondsSinceEpoch((e['playedAt'] as int?) ?? 0),
        ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Restoring a backup: added to what is already here, nothing is deleted.
  // ---------------------------------------------------------------------------

  /// Favorites missing here are added; playlists with the same id get the
  /// file's missing tracks, new ones are added whole; history plays are
  /// kept when newer than this phone's (then trimmed to the history size).
  /// The history is skipped when [recordHistory] is off.
  Future<void> restore({
    required List<Track> favorites,
    required List<Playlist> playlists,
    required List<({Track track, DateTime playedAt})> history,
  }) async {
    await _favorites.putAll({
      for (final t in favorites.reversed)
        if (!_favorites.containsKey(t.id)) t.id: t.toMap(),
    });

    final lists = <String, Map<String, dynamic>>{};
    for (final p in playlists) {
      final raw = _playlists.get(p.id);
      if (raw == null) {
        lists[p.id] = p.toMap();
        continue;
      }
      final here = Playlist.fromMap(raw);
      final ids = here.tracks.map((t) => t.id).toSet();
      lists[p.id] = Playlist(
        id: here.id,
        name: here.name,
        tracks: [...here.tracks, ...p.tracks.where((t) => !ids.contains(t.id))],
      ).toMap();
    }
    await _playlists.putAll(lists);

    if (!recordHistory) return;
    await _recents.putAll({
      for (final h in history)
        if (((_recents.get(h.track.id)?['playedAt'] as int?) ?? -1) <
            h.playedAt.millisecondsSinceEpoch)
          h.track.id: {
            ...h.track.toMap(),
            'playedAt': h.playedAt.millisecondsSinceEpoch,
          },
    });
    await trimRecents();
  }

  // ---------------------------------------------------------------------------
  // Counts and clearing (Settings > "Vos données")
  // ---------------------------------------------------------------------------

  ({int favorites, int recents, int playlists}) get counts => (
        favorites: _favorites.length,
        recents: _recents.length,
        playlists: _playlists.length,
      );

  /// Favorites, playlists and history: everything the user built.
  Future<void> clearLibrary() async {
    _lastRecentId = null;
    await Future.wait([_favorites.clear(), _recents.clear(), _playlists.clear()]);
  }

  // ---------------------------------------------------------------------------
  // Playlists
  // ---------------------------------------------------------------------------

  List<Playlist> get playlists =>
      _playlists.values.map(Playlist.fromMap).toList();

  Stream<List<Playlist>> watchPlaylists() => _watch(_playlists, () => playlists);

  Future<Playlist> createPlaylist(String name) async {
    final playlist = Playlist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim().isEmpty ? 'Nouvelle playlist' : name.trim(),
      tracks: const [],
    );
    await _playlists.put(playlist.id, playlist.toMap());
    return playlist;
  }

  /// A new playlist with its songs (imported or opened from a share).
  /// Same name as an existing playlist: " (2)", " (3)"… is added.
  Future<Playlist> addPlaylist(String name, List<Track> tracks) async {
    final names = _playlists.values.map((p) => p['name']).toSet();
    final base = name.trim().isEmpty ? 'Playlist' : name.trim();
    var unique = base;
    for (var i = 2; names.contains(unique); i++) {
      unique = '$base ($i)';
    }
    final seen = <String>{};
    final playlist = Playlist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: unique,
      tracks: [for (final t in tracks) if (seen.add(t.id)) t],
    );
    await _playlists.put(playlist.id, playlist.toMap());
    return playlist;
  }

  /// A song removed from Osound (a phone file deleted): out of favorites,
  /// playlists and history too, so nothing points to a missing file.
  Future<void> forgetTrack(String trackId) async {
    await _favorites.delete(trackId);
    await _recents.delete(trackId);
    final changed = <String, Map<String, dynamic>>{};
    for (final raw in _playlists.values) {
      final p = Playlist.fromMap(raw);
      if (p.tracks.any((t) => t.id == trackId)) {
        changed[p.id] = Playlist(
          id: p.id,
          name: p.name,
          tracks: p.tracks.where((t) => t.id != trackId).toList(),
        ).toMap();
      }
    }
    if (changed.isNotEmpty) await _playlists.putAll(changed);
  }

  Future<void> deletePlaylist(String playlistId) => _playlists.delete(playlistId);

  Future<void> addToPlaylist(String playlistId, Track track) async {
    final raw = _playlists.get(playlistId);
    if (raw == null) return;
    final playlist = Playlist.fromMap(raw);
    if (playlist.tracks.any((t) => t.id == track.id)) return;
    await _playlists.put(
      playlistId,
      Playlist(id: playlist.id, name: playlist.name, tracks: [...playlist.tracks, track])
          .toMap(),
    );
  }

  Future<void> removeFromPlaylist(String playlistId, String trackId) async {
    final raw = _playlists.get(playlistId);
    if (raw == null) return;
    final playlist = Playlist.fromMap(raw);
    await _playlists.put(
      playlistId,
      Playlist(
        id: playlist.id,
        name: playlist.name,
        tracks: playlist.tracks.where((t) => t.id != trackId).toList(),
      ).toMap(),
    );
  }
}
