// =============================================================================
// Providers de la bibliothèque locale (favoris, récents, playlists) et des
// contenus distants (recherche, recommandations).
// =============================================================================

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../data/models/track.dart';
import '../data/repositories/library_repository.dart';
import 'core_providers.dart';

// -----------------------------------------------------------------------------
// Local (Hive) : streams réactifs, aucun polling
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

/// Un widget "cœur" ne se reconstruit que si SA piste change de statut.
final isFavoriteProvider = Provider.family<bool, String>((ref, trackId) {
  return ref.watch(
      favoriteIdsProvider.select((ids) => ids.value?.contains(trackId) ?? false));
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
// Distant (MusicSource)
// -----------------------------------------------------------------------------

/// Résultats de recherche pour une requête. autoDispose : libérés quand on
/// quitte l'écran ; keepAlive court pour revenir en arrière sans recharger.
final searchResultsProvider =
    FutureProvider.autoDispose.family<List<Track>, String>((ref, query) async {
  if (query.trim().isEmpty) return const [];
  // Garde le résultat 2 minutes après le départ du dernier abonné, puis
  // libère la mémoire.
  final link = ref.keepAlive();
  Timer? timer;
  ref.onCancel(() => timer = Timer(const Duration(minutes: 2), link.close));
  ref.onResume(() => timer?.cancel());
  ref.onDispose(() => timer?.cancel());
  return ref.watch(musicSourceProvider).search(query);
});

/// Recommandations de l'accueil : radio basée sur la dernière piste écoutée.
///
/// Choix batterie : on lit l'historique avec `read` (pas `watch`), donc la
/// requête n'est PAS relancée à chaque nouvelle piste jouée ; elle l'est au
/// démarrage et quand l'utilisateur tire pour rafraîchir (ref.invalidate).
final recommendationsProvider = FutureProvider<List<Track>>((ref) async {
  final source = ref.watch(musicSourceProvider);
  final recents = ref.read(libraryRepositoryProvider).recents;
  final tracks = recents.isNotEmpty
      ? await source.related(recents.first.id)
      : await source.search(kDefaultDiscoveryQuery);
  return tracks.take(20).toList();
});
