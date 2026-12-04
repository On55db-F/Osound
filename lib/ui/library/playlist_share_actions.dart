// =============================================================================
// Library > playlist > Share: as text (any messaging app), as a file, or
// saved to a file. No server and no link: the playlist goes straight from
// this phone to whoever the user sends it to (see
// lib/data/sharing/playlist_share.dart for the formats).
//
// Windows and Linux have no share sheet an app can hand a file to: there,
// "as text" copies the text (to paste in any app) and the file is saved
// with "Save to a file". macOS keeps the system share sheet.
// =============================================================================

import 'dart:convert';
import 'dart:io' show Platform;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/app_version.dart';
import '../../core/diagnostics.dart';
import '../../data/repositories/library_repository.dart';
import '../../data/sharing/playlist_share.dart';
import '../../l10n/l10n.dart';
import '../settings/settings_widgets.dart';
import '../widgets/anchored_sheet.dart';

/// Songs listed by name in a shared text (the code line holds them all).
const _maxListedSongs = 100;

/// Whether the system share sheet exists (not on Windows and Linux).
bool get _hasShareSheet => kIsWeb || !(Platform.isWindows || Platform.isLinux);

Future<void> showShareMenu(BuildContext context, WidgetRef ref, Playlist playlist,
    {BuildContext? anchor}) {
  final l = context.l10n;
  return showAnchoredSheet<void>(
    context: context,
    anchor: anchor,
    useRootNavigator: true,
    builder: (sheet) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
          leading: Icon(_hasShareSheet ? Icons.short_text_rounded : Icons.copy_rounded),
          title: Text(_hasShareSheet ? l.shareAsText : l.copyAsText),
          subtitle: Text(l.shareAsTextHint),
          onTap: () {
            Navigator.pop(sheet);
            _hasShareSheet ? _shareText(context, playlist) : _copyText(context, playlist);
          },
        ),
        if (_hasShareSheet) ListTile(
          leading: const Icon(Icons.insert_drive_file_outlined),
          title: Text(l.shareAsFile),
          subtitle: Text(l.shareAsFileHint),
          onTap: () {
            Navigator.pop(sheet);
            _shareFile(context, playlist);
          },
        ),
        ListTile(
          leading: const Icon(Icons.save_alt_rounded),
          title: Text(l.savePlaylistFile),
          onTap: () {
            Navigator.pop(sheet);
            _saveFile(context, playlist);
          },
        ),
      ]),
    ),
  );
}

/// The readable list, then the code Osound reads back.
String sharedPlaylistText(Playlist playlist, AppLocalizations l) {
  final b = StringBuffer()
    ..writeln('${playlist.name} (${l.songCount(playlist.tracks.length)})')
    ..writeln();
  var n = 0;
  for (final t in playlist.tracks.take(_maxListedSongs)) {
    n++;
    b.writeln(t.artist.isEmpty ? '$n. ${t.title}' : '$n. ${t.title} — ${t.artist}');
  }
  final rest = playlist.tracks.length - n;
  if (rest > 0) b.writeln(l.shareMoreSongs(rest));
  b
    ..writeln()
    ..writeln(l.shareTextFooter)
    ..writeln(encodeShareCode(playlist));
  return b.toString();
}

Rect? _origin(BuildContext context) {
  final box = context.findRenderObject();
  return box is RenderBox && box.hasSize
      ? box.localToGlobal(Offset.zero) & box.size
      : null;
}

Future<void> _shareText(BuildContext context, Playlist playlist) async {
  final l = context.l10n;
  try {
    await SharePlus.instance.share(ShareParams(
      text: sharedPlaylistText(playlist, l),
      subject: playlist.name,
      sharePositionOrigin: _origin(context),
    ));
  } catch (e) {
    diag.error('Partage de la playlist impossible : $e');
    if (context.mounted) showSettingsSnack(context, l.shareFailed);
  }
}

Future<void> _copyText(BuildContext context, Playlist playlist) async {
  final l = context.l10n;
  await Clipboard.setData(ClipboardData(text: sharedPlaylistText(playlist, l)));
  if (context.mounted) showSettingsSnack(context, l.shareTextCopied);
}

Future<void> _shareFile(BuildContext context, Playlist playlist) async {
  final l = context.l10n;
  final name = sharedPlaylistFileName(playlist.name);
  final bytes = utf8.encode(encodeSharedPlaylistFile(playlist, appVersion: kAppVersion));
  try {
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(Uint8List.fromList(bytes), mimeType: 'application/json', name: name)],
      fileNameOverrides: [name],
      subject: playlist.name,
      sharePositionOrigin: _origin(context),
    ));
  } catch (e) {
    diag.error('Partage de la playlist impossible : $e');
    if (context.mounted) showSettingsSnack(context, l.shareFailed);
  }
}

Future<void> _saveFile(BuildContext context, Playlist playlist) async {
  final l = context.l10n;
  try {
    final saved = await FilePicker.saveFile(
      fileName: sharedPlaylistFileName(playlist.name),
      bytes: Uint8List.fromList(
          utf8.encode(encodeSharedPlaylistFile(playlist, appVersion: kAppVersion))),
      mimeType: 'application/json',
      dialogTitle: l.savePlaylistFile,
    );
    if (saved != null && context.mounted) showSettingsSnack(context, l.playlistFileSaved);
  } catch (e) {
    diag.error('Enregistrement de la playlist impossible : $e');
    if (context.mounted) showSettingsSnack(context, l.backupFileError);
  }
}
