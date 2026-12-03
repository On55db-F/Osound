// =============================================================================
// Providers for the local library (favorites, recents, playlists) and
// remote content (search, recommendations).
// =============================================================================

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../data/local/local_library.dart';
import '../data/models/track.dart';
import '../data/repositories/library_repository.dart';
import 'core_providers.dart';

// -----------------------------------------------------------------------------
// Local (Hive): reactive streams, no polling
// -----------------------------------------------------------------------------

final recentsProvider = StreamProvider<List<Track>>((ref) {
  return ref.watch(libraryRepositoryProvider).watchRecents();
});

final favoritesProvider = StreamProvider<List<Track>>((ref) {
  return ref.watch(libraryRepositoryProvider).watchFavorites();
});

final favoriteIdsProvider = StreamProvider<Set<String>>((ref) {
  return ref.watch(libraryRepositoryProvider).watchFavoriteIds();
});

/// A "heart" widget only rebuilds when ITS track changes status.
final isFavoriteProvider = Provider.family<bool, String>((ref, trackId) {
  return ref.watch(
      favoriteIdsProvider.select((ids) => ids.value?.contains(trackId) ?? false));
});

/// Songs from the phone's own files, newest first.
final localTracksProvider = StreamProvider<List<Track>>((ref) {
  return ref.watch(localLibraryProvider).watch();
});

final playlistsProvider = StreamProvider<List<Playlist>>((ref) {
  return ref.watch(libraryRepositoryProvider).watchPlaylists();
});

final playlistProvider = Provider.family<Playlist?, String>((ref, id) {
  final lists = ref.watch(playlistsProvider).value ?? const <Playlist>[];
  for (final p in lists) {
    if (p.id == id) return p;
  }
  return null;
});

// -----------------------------------------------------------------------------
// Remote (MusicSource)
// -----------------------------------------------------------------------------

/// Search results for a query. autoDispose: released when leaving the
/// screen; short keepAlive so going back doesn't reload.
final searchResultsProvider =
    FutureProvider.autoDispose.family<List<Track>, String>((ref, query) async {
  if (query.trim().isEmpty) return const [];
  // Keep the result 2 minutes after the last listener leaves, then free
  // the memory.
  final link = ref.keepAlive();
  Timer? timer;
  ref.onCancel(() => timer = Timer(const Duration(minutes: 2), link.close));
  ref.onResume(() => timer?.cancel());
  ref.onDispose(() => timer?.cancel());
  return ref.watch(musicSourceProvider).search(query);
});

/// Home recommendations: radio based on the last played track.
///
/// Battery choice: history is read with `read` (not `watch`), so the
/// request is NOT re-run for each new track played; it runs at startup
/// and when the user pulls to refresh (ref.invalidate).
final recommendationsProvider = FutureProvider<List<Track>>((ref) async {
  final source = ref.watch(musicSourceProvider);
  // Songs from the phone's files have no radio: the last streamed one.
  final recents = ref
      .read(libraryRepositoryProvider)
      .recents
      .where((t) => !isLocalTrackId(t.id))
      .toList();
  final tracks = recents.isNotEmpty
      ? await source.related(recents.first.id)
      : await source.search(kDefaultDiscoveryQuery);
  return tracks.take(20).toList();
});
