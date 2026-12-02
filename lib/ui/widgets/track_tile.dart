// =============================================================================
// Ligne de piste réutilisable (recherche, favoris, playlists, accueil).
//
// Perf : seul le petit widget `_NowPlayingIndicator` regarde la piste en
// cours ; la ligne entière n'est pas reconstruite quand la lecture change.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/models/track.dart';
import '../../providers/core_providers.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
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

  /// Si fourni, le menu propose "Retirer de la playlist".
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
      trailing: IconButton(
        icon: const Icon(Icons.more_vert_rounded),
        tooltip: 'Options',
        onPressed: () => showTrackMenu(context, ref, track, playlistId: playlistId),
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

/// Menu d'actions d'une piste (bottom sheet).
Future<void> showTrackMenu(
  BuildContext context,
  WidgetRef ref,
  Track track, {
  String? playlistId,
}) {
  final player = ref.read(playerControllerProvider);
  final library = ref.read(libraryRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);

  void toast(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));

  return showModalBottomSheet<void>(
    context: context,
    // Au-dessus du mini-lecteur et de la barre de navigation.
    useRootNavigator: true,
    showDragHandle: true,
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
              title: Text(isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris'),
              onTap: () {
                library.toggleFavorite(track);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_play_rounded),
              title: const Text('Lire ensuite'),
              onTap: () {
                player.playNext(track);
                Navigator.pop(sheetContext);
                toast('Lecture ensuite : ${track.title}');
              },
            ),
            ListTile(
              leading: const Icon(Icons.queue_music_rounded),
              title: const Text('Ajouter à la file d\'attente'),
              onTap: () {
                player.addToQueue(track);
                Navigator.pop(sheetContext);
                toast('Ajouté à la file d\'attente');
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add_rounded),
              title: const Text('Ajouter à une playlist'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPlaylist(context, ref, track, toast);
              },
            ),
            if (playlistId != null)
              ListTile(
                leading: const Icon(Icons.remove_circle_outline_rounded),
                title: const Text('Retirer de cette playlist'),
                onTap: () {
                  library.removeFromPlaylist(playlistId, track.id);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        );
      }),
    ),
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

  final chosenId = await showModalBottomSheet<String>(
    context: context,
    // Au-dessus du mini-lecteur et de la barre de navigation.
    useRootNavigator: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            leading: const Icon(Icons.add_rounded),
            title: const Text('Nouvelle playlist'),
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
              subtitle: Text('${p.tracks.length} titres'),
              onTap: () => Navigator.pop(sheetContext, p.id),
            ),
        ],
      ),
    ),
  );

  if (chosenId == null) return;
  await library.addToPlaylist(chosenId, track);
  toast('Ajouté à la playlist');
}

/// Petite boîte de dialogue pour nommer une playlist.
Future<String?> promptPlaylistName(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _PlaylistNameDialog());

/// StatefulWidget pour que le TextEditingController soit libéré au bon
/// moment (après l'animation de fermeture, pas avant).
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
    return AlertDialog(
      title: const Text('Nouvelle playlist'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Nom de la playlist'),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Créer'),
        ),
      ],
    );
  }
}
