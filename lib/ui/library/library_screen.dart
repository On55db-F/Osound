// =============================================================================
// Library: favorites and local playlists (100% on the device).
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/models/track.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import '../shell/tab_scroll.dart';
import '../widgets/track_tile.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesCount =
        ref.watch(favoritesProvider.select((f) => f.value?.length ?? 0));
    final playlists = ref.watch(playlistsProvider).value ?? const [];
    final l = context.l10n;

    return CustomScrollView(
      controller: TabScroll.maybeOf(context),
      slivers: [
        SliverAppBar(
          floating: true,
          title: Text(l.tabLibrary, style: Theme.of(context).textTheme.headlineSmall),
          actions: [
            IconButton(
              tooltip: l.newPlaylist,
              icon: const Icon(Icons.add_rounded),
              onPressed: () async {
                final name = await promptPlaylistName(context);
                if (name != null) {
                  await ref.read(libraryRepositoryProvider).createPlaylist(name);
                }
              },
            ),
          ],
        ),
        SliverList.list(children: [
          ListTile(
            leading: const _CoverIcon(icon: Icons.favorite_rounded, gradient: true),
            title: Text(l.likedSongs, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(l.songCount(favoritesCount)),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const _FavoritesScreen(),
            )),
          ),
          for (final p in playlists)
            ListTile(
              leading: const _CoverIcon(icon: Icons.queue_music_rounded),
              title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${l.playlist} • ${l.songCount(p.tracks.length)}'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => _PlaylistScreen(playlistId: p.id),
              )),
              onLongPress: () => _confirmDelete(context, ref, p.id, p.name),
            ),
        ]),
      ],
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, String id, String name) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.deletePlaylistTitle),
        content: Text(l.deletePlaylistMessage(name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.delete)),
        ],
      ),
    );
    if (ok ?? false) await ref.read(libraryRepositoryProvider).deletePlaylist(id);
  }
}

class _CoverIcon extends StatelessWidget {
  const _CoverIcon({required this.icon, this.gradient = false});

  final IconData icon;
  final bool gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: gradient ? null : const Color(0xFF26262C),
        gradient: gradient
            ? const LinearGradient(colors: [Color(0xFF4B2BD9), OsoundTheme.accent])
            : null,
      ),
      child: Icon(icon, color: Colors.white),
    );
  }
}

/// Generic track list with "Play all" and "Shuffle" buttons.
class _TrackListScaffold extends ConsumerWidget {
  const _TrackListScaffold({required this.title, required this.tracks, this.playlistId});

  final String title;
  final List<Track> tracks;
  final String? playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.read(playerControllerProvider);
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: tracks.isEmpty
          ? Center(child: Text(l.noSongsYet, style: const TextStyle(color: Colors.white60)))
          : ListView.builder(
              itemCount: tracks.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Row(children: [
                      FilledButton.icon(
                        onPressed: () => player.playTracks(tracks),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(l.playAll),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final shuffled = [...tracks]..shuffle();
                          await player.playTracks(shuffled);
                        },
                        icon: const Icon(Icons.shuffle_rounded),
                        label: Text(l.shuffle),
                      ),
                    ]),
                  );
                }
                return TrackTile(
                  track: tracks[i - 1],
                  playlistId: playlistId,
                  onTap: () => player.playTracks(tracks, startIndex: i - 1),
                );
              },
            ),
    );
  }
}

class _FavoritesScreen extends ConsumerWidget {
  const _FavoritesScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider).value ?? const [];
    return _TrackListScaffold(title: context.l10n.likedSongs, tracks: favorites);
  }
}

class _PlaylistScreen extends ConsumerWidget {
  const _PlaylistScreen({required this.playlistId});

  final String playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlist = ref.watch(playlistProvider(playlistId));
    if (playlist == null) {
      return Scaffold(body: Center(child: Text(context.l10n.playlistNotFound)));
    }
    return _TrackListScaffold(
      title: playlist.name,
      tracks: playlist.tracks,
      playlistId: playlist.id,
    );
  }
}
