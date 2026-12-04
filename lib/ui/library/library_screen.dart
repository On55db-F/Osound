// =============================================================================
// Library: favorites, songs from this phone and playlists (100% on the
// device). The + button creates a playlist, imports one (shared by someone,
// from another app, from a link) or adds music files from the phone.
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
import '../widgets/anchored_sheet.dart';
import '../widgets/track_tile.dart';
import 'import_playlist_screen.dart';
import 'local_songs_actions.dart';
import 'playlist_share_actions.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesCount =
        ref.watch(favoritesProvider.select((f) => f.value?.length ?? 0));
    final playlists = ref.watch(playlistsProvider).value ?? const [];
    final localCount =
        ref.watch(localTracksProvider.select((t) => t.value?.length ?? 0));
    final l = context.l10n;

    return CustomScrollView(
      controller: TabScroll.maybeOf(context),
      slivers: [
        SliverAppBar(
          floating: true,
          title: Text(l.tabLibrary, style: Theme.of(context).textTheme.headlineSmall),
          actions: [
            Builder(
              builder: (button) => IconButton(
                tooltip: l.libraryAdd,
                icon: const Icon(Icons.add_rounded),
                onPressed: () => _showAddMenu(context, ref, button),
              ),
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
          ListTile(
            leading: const _CoverIcon(icon: Icons.smartphone_rounded),
            title: Text(l.onThisPhone, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(localCount == 0 ? l.onThisPhoneEmpty : l.songCount(localCount)),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const _LocalSongsScreen(),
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

  Future<void> _showAddMenu(BuildContext context, WidgetRef ref, BuildContext anchor) {
    final l = context.l10n;
    return showAnchoredSheet<void>(
      context: context,
      anchor: anchor,
      useRootNavigator: true,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.playlist_add_rounded),
            title: Text(l.newPlaylist),
            onTap: () async {
              Navigator.pop(sheet);
              final name = await promptPlaylistName(context);
              if (name != null) {
                await ref.read(libraryRepositoryProvider).createPlaylist(name);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.download_rounded),
            title: Text(l.importPlaylist),
            subtitle: Text(l.importPlaylistHint),
            onTap: () {
              Navigator.pop(sheet);
              Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const ImportPlaylistScreen(),
              ));
            },
          ),
          ListTile(
            leading: const Icon(Icons.library_music_outlined),
            title: Text(l.addLocalSongs),
            subtitle: Text(l.addLocalSongsHint),
            onTap: () {
              Navigator.pop(sheet);
              addLocalSongs(context, ref);
            },
          ),
        ]),
      ),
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
        color: gradient ? null : context.colors.surfaceContainerHighest,
        gradient: gradient
            ? LinearGradient(colors: [
                Color.lerp(context.accent, const Color(0xFF4B2BD9), 0.65)!,
                context.accent,
              ])
            : null,
      ),
      child: Icon(icon, color: gradient ? Colors.white : context.muted(0.85)),
    );
  }
}

/// Generic track list with "Play all" and "Shuffle" buttons.
class _TrackListScaffold extends ConsumerWidget {
  const _TrackListScaffold({
    required this.title,
    required this.tracks,
    this.playlistId,
    this.actions = const [],
    this.empty,
  });

  final String title;
  final List<Track> tracks;
  final String? playlistId;
  final List<Widget> actions;

  /// Shown instead of the list when there are no songs.
  final Widget? empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.read(playerControllerProvider);
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: tracks.isEmpty
          ? empty ??
              Center(child: Text(l.noSongsYet, style: TextStyle(color: context.muted(0.60))))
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
      actions: [
        if (playlist.tracks.isNotEmpty)
          Builder(
            builder: (button) => IconButton(
              tooltip: context.l10n.sharePlaylist,
              icon: const Icon(Icons.share_rounded),
              onPressed: () => showShareMenu(context, ref, playlist, anchor: button),
            ),
          ),
      ],
    );
  }
}

class _LocalSongsScreen extends ConsumerWidget {
  const _LocalSongsScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracks = ref.watch(localTracksProvider).value ?? const [];
    final l = context.l10n;
    return _TrackListScaffold(
      title: l.onThisPhone,
      tracks: tracks,
      actions: [
        IconButton(
          tooltip: l.addLocalSongs,
          icon: const Icon(Icons.add_rounded),
          onPressed: () => addLocalSongs(context, ref),
        ),
      ],
      empty: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.library_music_outlined, size: 48, color: context.muted(0.38)),
            const SizedBox(height: 16),
            Text(l.localSongsEmpty,
                textAlign: TextAlign.center, style: TextStyle(color: context.muted(0.60))),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => addLocalSongs(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: Text(l.addLocalSongs),
            ),
          ]),
        ),
      ),
    );
  }
}
