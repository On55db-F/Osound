// =============================================================================
// Library > + > Import a playlist.
//
// One screen for everything that brings a playlist in: an Osound playlist
// someone shared (file or text), an export file from another music app, a
// public playlist link (YouTube Music, Deezer, Spotify, Apple Music), or a
// plain list of songs. Steps: pick the source → see what was found → find
// the songs (progress, can be stopped) → result, with the songs that were
// not found.
//
// Network: reading a file or a shared Osound playlist sends nothing. A link
// is read once, from the service in the link, after the user confirms.
// Songs without an Osound track cost one search each, at most three at a
// time, and stop as soon as the user leaves or presses Stop.
// =============================================================================

import 'dart:async';
import 'dart:isolate';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/diagnostics.dart';
import '../../data/import/imported_playlist.dart';
import '../../data/import/playlist_file_parsers.dart';
import '../../data/import/playlist_links.dart';
import '../../data/import/track_matcher.dart';
import '../../data/repositories/library_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';

enum _Step { pick, loading, preview, matching, done }

class ImportPlaylistScreen extends ConsumerStatefulWidget {
  const ImportPlaylistScreen({super.key});

  @override
  ConsumerState<ImportPlaylistScreen> createState() => _ImportPlaylistScreenState();
}

class _ImportPlaylistScreenState extends ConsumerState<ImportPlaylistScreen> {
  var _step = _Step.pick;
  List<ImportedPlaylist> _found = const [];
  final _selected = <int>{};
  TrackMatcher? _matcher;
  MatchProgress? _progress;
  String _current = '';
  final _added = <Playlist>[];
  final _missing = <ImportEntry>[];
  String? _error;

  @override
  void dispose() {
    // Leaving the screen stops the searches.
    _matcher?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Sources
  // ---------------------------------------------------------------------------

  Future<void> _pickFile() async {
    final l = context.l10n;
    final PlatformFile? file;
    try {
      file = await FilePicker.pickFile(dialogTitle: l.importPlaylist);
    } catch (e) {
      diag.error('Choix du fichier impossible : $e');
      _fail(l.backupFileError);
      return;
    }
    if (file == null) return;
    setState(() => _step = _Step.loading);
    try {
      final length = file.lengthSync() ?? await file.length();
      if (length == null || length > kMaxImportFileBytes) {
        _fail(l.importNothingFound);
        return;
      }
      final bytes = await file.readAsBytes();
      final name = file.name;
      // Big CSV/JSON files are read off the UI thread.
      final found = await Isolate.run(() => parsePlaylistFile(name, bytes));
      _show(found);
    } catch (e) {
      diag.error('Lecture du fichier de playlist impossible : $e');
      _fail(l.backupFileError);
    } finally {
      unawaited(FilePicker.clearTemporaryFiles().catchError((_) {}));
    }
  }

  Future<void> _pasteText() async {
    final l = context.l10n;
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const _PasteDialog(),
    );
    if (text == null || text.trim().isEmpty || !mounted) return;

    final link = parsePlaylistLink(text);
    if (link != null) {
      // Explained before anything leaves the phone.
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(l.importLinkTitle),
          content: Text(l.importLinkMessage(link.host)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.continueAction)),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      setState(() => _step = _Step.loading);
      try {
        final playlist =
            await PlaylistLinkImporter(ref.read(musicSourceProvider)).fetch(link);
        _show([playlist]);
      } on PlaylistLinkException catch (e) {
        diag.error('Lien de playlist illisible (${link.host}) : ${e.reason.name}');
        _fail(e.reason == PlaylistLinkError.network ? l.errorNetwork : l.importLinkNotFound);
      } catch (e) {
        diag.error('Lien de playlist illisible (${link.host}) : $e');
        _fail(l.importLinkNotFound);
      }
      return;
    }
    if (text.length > kMaxImportFileBytes) {
      _fail(l.importNothingFound);
      return;
    }
    setState(() => _step = _Step.loading);
    final name = l.importedPlaylistName;
    final found = await Isolate.run(() => parsePlaylistText(text, name: name));
    _show(found);
  }

  void _show(List<ImportedPlaylist> found) {
    if (!mounted) return;
    if (found.isEmpty) {
      _fail(context.l10n.importNothingFound);
      return;
    }
    setState(() {
      _found = found;
      _selected
        ..clear()
        ..addAll(List.generate(found.length, (i) => i));
      _error = null;
      _step = _Step.preview;
    });
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _step = _Step.pick;
    });
  }

  // ---------------------------------------------------------------------------
  // Finding the songs
  // ---------------------------------------------------------------------------

  Future<void> _import() async {
    final library = ref.read(libraryRepositoryProvider);
    final matcher = _matcher = TrackMatcher(ref.read(musicSourceProvider));
    setState(() => _step = _Step.matching);
    for (final i in _selected.toList()..sort()) {
      if (matcher.cancelled) break;
      final playlist = _found[i];
      setState(() => _current = playlist.name);
      final result = await matcher.matchAll(playlist.entries, onProgress: (p) {
        if (mounted) setState(() => _progress = p);
      });
      // Stopped half way: what was found is kept.
      if (result.tracks.isNotEmpty) {
        _added.add(await library.addPlaylist(playlist.name, result.tracks));
      }
      _missing.addAll(result.missing);
    }
    if (mounted) setState(() => _step = _Step.done);
  }

  // ---------------------------------------------------------------------------
  // Screens
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.importPlaylist)),
      body: SafeArea(
        child: switch (_step) {
          _Step.pick => _pickView(l),
          _Step.loading => const Center(child: CircularProgressIndicator()),
          _Step.preview => _previewView(l),
          _Step.matching => _matchingView(l),
          _Step.done => _doneView(l),
        },
      ),
    );
  }

  Widget _pickView(AppLocalizations l) {
    final muted = TextStyle(color: Colors.white.withValues(alpha: 0.6));
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ListTile(
          leading: const Icon(Icons.insert_drive_file_outlined),
          title: Text(l.importFromFile),
          subtitle: Text(l.importFromFileHint),
          onTap: _pickFile,
        ),
        ListTile(
          leading: const Icon(Icons.content_paste_rounded),
          title: Text(l.importFromText),
          subtitle: Text(l.importFromTextHint),
          onTap: _pasteText,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(l.importPrivacyNote, style: muted),
        ),
      ],
    );
  }

  Widget _previewView(AppLocalizations l) {
    final toMatch = [
      for (final i in _selected) _found[i].toMatch,
    ].fold(0, (a, b) => a + b);
    return Column(children: [
      Expanded(
        child: ListView(children: [
          for (var i = 0; i < _found.length; i++)
            _found.length == 1
                ? ListTile(
                    leading: const Icon(Icons.queue_music_rounded),
                    title: Text(_found[i].name),
                    subtitle: Text(l.songCount(_found[i].entries.length)),
                  )
                : CheckboxListTile(
                    value: _selected.contains(i),
                    onChanged: (v) => setState(() => v == true ? _selected.add(i) : _selected.remove(i)),
                    title: Text(_found[i].name),
                    subtitle: Text(l.songCount(_found[i].entries.length)),
                  ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (toMatch > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l.importSearchNote(toMatch),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
            ),
          FilledButton.icon(
            onPressed: _selected.isEmpty ? null : _import,
            icon: const Icon(Icons.download_done_rounded),
            label: Text(l.importAction),
          ),
        ]),
      ),
    ]);
  }

  Widget _matchingView(AppLocalizations l) {
    final p = _progress;
    final value = p == null || p.total == 0 ? null : p.done / p.total;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(_current, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        LinearProgressIndicator(value: value),
        const SizedBox(height: 12),
        if (p != null) Text(l.importProgress(p.done, p.total, p.found)),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: () {
            _matcher?.cancel();
            setState(() {}); // shows the button as pressed
          },
          child: Text(_matcher?.cancelled ?? false ? l.importStopping : l.importStop),
        ),
      ]),
    );
  }

  Widget _doneView(AppLocalizations l) {
    final found = _added.fold(0, (sum, p) => sum + p.tracks.length);
    return Column(children: [
      Expanded(
        child: ListView(children: [
          ListTile(
            leading: Icon(
              found > 0 ? Icons.check_circle_rounded : Icons.info_outline_rounded,
              color: found > 0 ? Theme.of(context).colorScheme.primary : null,
            ),
            title: Text(found > 0
                ? l.importDone(_added.map((p) => p.name).join(', '))
                : l.importNoneFound),
            subtitle: Text(l.importResult(found, _missing.length)),
          ),
          if (_missing.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
              child: Row(children: [
                Expanded(
                  child: Text(l.importMissingTitle, style: Theme.of(context).textTheme.titleSmall),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                        ClipboardData(text: _missing.map((e) => e.label).join('\n')));
                    if (mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(l.copied)));
                    }
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text(l.copyList),
                ),
              ]),
            ),
            for (final e in _missing.take(500))
              ListTile(
                dense: true,
                title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: e.artist.isEmpty
                    ? null
                    : Text(e.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            if (_missing.length > 500)
              ListTile(dense: true, title: Text(l.shareMoreSongs(_missing.length - 500))),
          ],
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.done),
          ),
        ),
      ),
    ]);
  }
}

/// Multi-line field for a link or a list of songs.
class _PasteDialog extends StatefulWidget {
  const _PasteDialog();

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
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
      title: Text(l.importFromText),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 3,
        maxLines: 8,
        decoration: InputDecoration(hintText: l.importPasteHint),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            // Read only when the user asks for it.
            final data = await Clipboard.getData(Clipboard.kTextPlain);
            final text = data?.text;
            if (text != null) _controller.text = text;
          },
          child: Text(l.paste),
        ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l.continueAction),
        ),
      ],
    );
  }
}
