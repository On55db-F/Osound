// =============================================================================
// LibraryRepository : stockage local (Hive CE) des métadonnées utilisateur.
//
//  - favoris    : box "favorites"  -> clé = trackId, valeur = Track.toMap()
//  - récents    : box "recents"    -> clé = trackId, valeur = map + playedAt
//  - playlists  : box "playlists"  -> clé = playlistId, valeur = {name, tracks}
//
// Pourquoi Hive CE plutôt qu'Isar ? Isar n'est plus maintenu (dernière
// version 3.1.0 en 2023, problèmes de build avec les AGP récents). hive_ce est
// le fork maintenu de Hive, en Dart pur, très léger, et on stocke des Map
// simples : aucun build_runner, aucun adapter généré.
//
// Tout reste sur l'appareil. Rien n'est jamais envoyé nulle part.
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

  static const maxRecents = 50;

  /// À appeler une fois au démarrage (après Hive.initFlutter()).
  static Future<LibraryRepository> open() async {
    final boxes = await Future.wait([
      Hive.openBox<Map>('favorites'),
      Hive.openBox<Map>('recents'),
      Hive.openBox<Map>('playlists'),
    ]);
    return LibraryRepository._(boxes[0], boxes[1], boxes[2]);
  }

  /// Émet la valeur courante puis chaque modification de la box.
  /// Hive notifie en mémoire (pas de polling) : coût batterie nul au repos.
  Stream<T> _watch<T>(Box<Map> box, T Function() read) async* {
    yield read();
    await for (final _ in box.watch()) {
      yield read();
    }
  }

  // ---------------------------------------------------------------------------
  // Favoris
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
  // Récemment écoutés
  // ---------------------------------------------------------------------------

  List<Track> get recents {
    final entries = _recents.values.toList()
      ..sort((a, b) => ((b['playedAt'] as int?) ?? 0)
          .compareTo((a['playedAt'] as int?) ?? 0));
    return entries.map(Track.fromMap).toList();
  }

  Stream<List<Track>> watchRecents() => _watch(_recents, () => recents);

  Future<void> addRecent(Track track) async {
    await _recents.put(track.id, {
      ...track.toMap(),
      'playedAt': DateTime.now().millisecondsSinceEpoch,
    });
    // Purge des plus anciens au-delà de la limite.
    if (_recents.length > maxRecents) {
      final sorted = _recents.toMap().entries.toList()
        ..sort((a, b) => ((a.value['playedAt'] as int?) ?? 0)
            .compareTo((b.value['playedAt'] as int?) ?? 0));
      final toRemove =
          sorted.take(_recents.length - maxRecents).map((e) => e.key);
      await _recents.deleteAll(toRemove);
    }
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
