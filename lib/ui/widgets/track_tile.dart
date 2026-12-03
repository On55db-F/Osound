// =============================================================================
// Reusable track row (search, favorites, playlists, home).
//
// Perf: only the small `_NowPlayingIndicator` widget watches the current
// track; the whole row isn't rebuilt when playback changes.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/local/local_library.dart';
import '../../data/models/track.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import '../library/local_songs_actions.dart';
import 'anchored_sheet.dart';
import 'artwork.dart';

class TrackTile extends ConsumerWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.playlistId,
  });

  final Track track;
  final VoidCallback onTap;

  /// If provided, the menu offers "Remove from playlist".
  final String? playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtitle = [
      track.artist,
      if (track.duration != null) formatDuration(track.duration!),
    ].join(' • ');

    return ListTile(
      onTap: onTap,
      leading: Artwork(url: track.thumbnailUrl, size: 48, radius: 4),
      title: _NowPlayingTitle(track: track),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white60),
      ),
      trailing: Builder(
        builder: (button) => IconButton(
          icon: const Icon(Icons.more_vert_rounded),
          tooltip: context.l10n.options,
          onPressed: () =>
              showTrackMenu(context, ref, track, playlistId: playlistId, anchor: button),
        ),
      ),
    );
  }
}

class _NowPlayingTitle extends ConsumerWidget {
  const _NowPlayingTitle({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCurrent =
        ref.watch(currentTrackProvider.select((t) => t?.id == track.id));
    return Text(
      track.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: isCurrent ? OsoundTheme.accent : null,
      ),
    );
  }
}

/// Track action menu (bottom sheet).
Future<void> showTrackMenu(
  BuildContext context,
  WidgetRef ref,
  Track track, {
  String? playlistId,
  BuildContext? anchor,
}) {
  final player = ref.read(playerControllerProvider);
  final library = ref.read(libraryRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);
  final l = context.l10n;

  void toast(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));

  return showAnchoredSheet<void>(
    context: context,
    anchor: anchor,
    // Above the mini-player and the navigation bar.
    useRootNavigator: true,
    builder: (sheetContext) => SafeArea(
      child: Consumer(builder: (context, ref, _) {
        final isFavorite = ref.watch(isFavoriteProvider(track.id));
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Artwork(url: track.thumbnailUrl, size: 44, radius: 4),
              title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(track.artist, maxLines: 1),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded),
              title: Text(isFavorite ? l.removeFromFavorites : l.addToFavorites),
              onTap: () {
                library.toggleFavorite(track);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_play_rounded),
              title: Text(l.playNext),
              onTap: () {
                player.playNext(track);
                Navigator.pop(sheetContext);
                toast(l.playingNext(track.title));
              },
            ),
            ListTile(
              leading: const Icon(Icons.queue_music_rounded),
              title: Text(l.addToQueue),
              onTap: () {
                player.addToQueue(track);
                Navigator.pop(sheetContext);
                toast(l.addedToQueue);
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add_rounded),
              title: Text(l.addToPlaylist),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPlaylist(context, ref, track, toast);
              },
            ),
            if (playlistId != null)
              ListTile(
                leading: const Icon(Icons.remove_circle_outline_rounded),
                title: Text(l.removeFromThisPlaylist),
                onTap: () {
                  library.removeFromPlaylist(playlistId, track.id);
                  Navigator.pop(sheetContext);
                },
              ),
            if (isLocalTrackId(track.id))
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded),
                title: Text(l.removeLocalSong),
                onTap: () {
                  Navigator.pop(sheetContext);
                  removeLocalSong(context, ref, track);
                },
              ),
          ],
        );
      }),
    ),
  );
}

/// "Save to which playlist?" sheet (also used by the mini player's like
/// button, on long press).
Future<void> showAddToPlaylistSheet(BuildContext context, WidgetRef ref, Track track) {
  final messenger = ScaffoldMessenger.of(context);
  return _pickPlaylist(
    context,
    ref,
    track,
    (text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2))),
  );
}

Future<void> _pickPlaylist(
  BuildContext context,
  WidgetRef ref,
  Track track,
  void Function(String) toast,
) async {
  final library = ref.read(libraryRepositoryProvider);
  final playlists = library.playlists;
  final l = context.l10n;

  final chosenId = await showAnchoredSheet<String>(
    context: context,
    // Above the mini-player and the navigation bar.
    useRootNavigator: true,
    builder: (sheetContext) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            leading: const Icon(Icons.add_rounded),
            title: Text(l.newPlaylist),
            onTap: () async {
              final name = await promptPlaylistName(sheetContext);
              if (name == null) return;
              final created = await library.createPlaylist(name);
              if (sheetContext.mounted) Navigator.pop(sheetContext, created.id);
            },
          ),
          for (final p in playlists)
            ListTile(
              leading: const Icon(Icons.queue_music_rounded),
              title: Text(p.name),
              subtitle: Text(l.songCount(p.tracks.length)),
              onTap: () => Navigator.pop(sheetContext, p.id),
            ),
        ],
      ),
    ),
  );

  if (chosenId == null) return;
  await library.addToPlaylist(chosenId, track);
  toast(l.addedToPlaylist);
}

/// Small dialog to name a playlist.
Future<String?> promptPlaylistName(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _PlaylistNameDialog());

/// StatefulWidget so the TextEditingController is disposed at the right
/// time (after the closing animation, not before).
class _PlaylistNameDialog extends StatefulWidget {
  const _PlaylistNameDialog();

  @override
  State<_PlaylistNameDialog> createState() => _PlaylistNameDialogState();
}

class _PlaylistNameDialogState extends State<_PlaylistNameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.newPlaylist),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(hintText: l.playlistNameHint),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l.create),
        ),
      ],
    );
  }
}
