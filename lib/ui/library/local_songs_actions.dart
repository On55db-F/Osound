// =============================================================================
// Library > On this phone: adding and removing music files.
//
// The system's file picker (no storage or media permission); each file is
// copied once into Osound (see lib/data/local/local_library.dart).
// =============================================================================

import 'dart:async';
import 'dart:io' show Platform;

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/diagnostics.dart';
import '../../data/local/local_library.dart';
import '../../data/models/track.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../settings/settings_widgets.dart';

/// Opens the file picker and adds the chosen songs.
Future<void> addLocalSongs(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final local = ref.read(localLibraryProvider);
  final List<PlatformFile> files;
  try {
    files = await FilePicker.pickFiles(type: FileType.audio, dialogTitle: l.addLocalSongs);
  } catch (e) {
    diag.error('Choix des fichiers audio impossible : $e');
    if (context.mounted) showSettingsSnack(context, l.backupFileError);
    return;
  }
  if (files.isEmpty || !context.mounted) return;

  // Copying can take a few seconds for many big files.
  final navigator = Navigator.of(context, rootNavigator: true);
  unawaited(showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (c) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(children: [
          const CircularProgressIndicator(),
          const SizedBox(width: 20),
          Expanded(child: Text(l.addingLocalSongs(files.length))),
        ]),
      ),
    ),
  ));

  LocalImportResult result;
  try {
    result = await local.addFiles([
      for (final f in files)
        PickedAudioFile(name: f.name, length: f.lengthSync(), open: f.readAsByteStream),
    ], ios: Platform.isIOS);
  } catch (e) {
    diag.error('Ajout des fichiers audio impossible : $e');
    result = LocalImportResult(failed: files.length);
  } finally {
    navigator.pop();
    unawaited(FilePicker.clearTemporaryFiles().catchError((_) {}));
  }
  if (!context.mounted) return;
  final parts = [
    if (result.added > 0) l.localSongsAdded(result.added),
    if (result.alreadyThere > 0) l.localSongsAlreadyThere(result.alreadyThere),
    if (result.unsupported > 0) l.localSongsUnsupported(result.unsupported),
    if (result.failed > 0) l.localSongsFailed(result.failed),
  ];
  if (parts.isNotEmpty) showSettingsSnack(context, parts.join(' · '));
}

/// Removes a song of this phone from Osound (and from playlists and
/// favorites); the original file is not touched.
Future<bool> removeLocalSong(BuildContext context, WidgetRef ref, Track track) async {
  final l = context.l10n;
  final ok = await confirmAction(
    context,
    title: l.removeLocalSongTitle,
    message: l.removeLocalSongMessage(track.title),
    action: l.delete,
  );
  if (!ok) return false;
  await ref.read(localLibraryProvider).remove(track.id);
  await ref.read(libraryRepositoryProvider).forgetTrack(track.id);
  return true;
}
