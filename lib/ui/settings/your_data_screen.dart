// =============================================================================
// Settings > Your data: what Osound stores, where, and where it goes (or
// doesn't), with the live size of each item and a button to delete it.
//
// Keep these notes in sync with the code when a new storage or a new server
// is added.
// =============================================================================

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/diagnostics.dart';
import '../../data/cache/audio_cache.dart';
import '../../data/cache/loudness_store.dart';
import '../../data/settings/app_settings.dart';
import '../../data/sources/innertube/innertube_client.dart';
import '../../data/sources/innertube/innertube_music_source.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../widgets/artwork.dart';
import 'settings_widgets.dart';

/// Live figures shown on the screen.
class _Usage {
  const _Usage({
    required this.audioBytes,
    required this.artworkBytes,
    required this.hasSession,
  });

  final int audioBytes;
  final int artworkBytes;
  final bool hasSession;
}

/// Folder used by [artworkCacheManager] (flutter_cache_manager keeps its
/// files in the temporary folder, under the cache key).
Future<String> _artworkDir() async =>
    '${(await getTemporaryDirectory()).path}${Platform.pathSeparator}osoundArtwork';

class YourDataScreen extends ConsumerStatefulWidget {
  const YourDataScreen({super.key});

  @override
  ConsumerState<YourDataScreen> createState() => _YourDataScreenState();
}

class _YourDataScreenState extends ConsumerState<YourDataScreen> {
  late Future<_Usage> _usage = _load();

  Future<_Usage> _load() async {
    final cache = ref.read(audioCacheProvider);
    final (audio, artwork, session) = await (
      cache.sizeInBytes(),
      _artworkDir().then((dir) => compute(directorySize, dir)),
      InnerTubeClient.hasStoredSession(),
    ).wait;
    return _Usage(audioBytes: audio, artworkBytes: artwork, hasSession: session);
  }

  void _reload() => setState(() => _usage = _load());

  Future<void> _run(
    String title,
    String message,
    Future<void> Function() action,
    String done,
  ) async {
    final ok = await confirmAction(context,
        title: title, message: message, action: context.l10n.clear);
    if (!ok) return;
    await action();
    if (!mounted) return;
    showSettingsSnack(context, done);
    _reload();
  }

  String? get _playingId => ref.read(audioHandlerProvider).mediaItem.value?.id;

  Future<void> _clearAudio() =>
      ref.read(audioCacheProvider).clear(keepTrackId: _playingId);

  Future<void> _clearArtwork() => artworkCacheManager.emptyCache();

  Future<void> _forgetSession() async {
    final source = ref.read(musicSourceProvider);
    if (source is InnerTubeMusicSource) {
      await source.forgetSession();
    } else {
      await InnerTubeClient.clearStoredSession();
    }
  }

  /// Osound's copies of the phone's music files, and every mention of them.
  Future<void> _clearLocalSongs() async {
    final local = ref.read(localLibraryProvider);
    final library = ref.read(libraryRepositoryProvider);
    final ids = local.tracks.map((t) => t.id).toList();
    await local.clear();
    for (final id in ids) {
      await library.forgetTrack(id);
    }
  }

  Future<void> _clearEverything() async {
    await _clearLocalSongs();
    await Future.wait([
      ref.read(libraryRepositoryProvider).clearLibrary(),
      _clearAudio(),
      _clearArtwork(),
      ref.read(streamUrlStoreProvider).clear(),
      ref.read(pipePipeSourceProvider).forgetResolvedStreams(),
      LoudnessStore.clearIfOpen(),
      _forgetSession(),
    ]);
    diag.clear();
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.read(libraryRepositoryProvider);
    final local = ref.read(localLibraryProvider);
    final streams = ref.read(streamUrlStoreProvider);
    final settings = ref.read(appSettingsProvider);
    final counts = library.counts;
    final logLines = diag.entries.value.length;
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l.yourData)),
      body: FutureBuilder<_Usage>(
        future: _usage,
        builder: (context, snap) {
          final usage = snap.data;
          String size(int Function(_Usage) pick) =>
              usage == null ? '…' : formatBytes(pick(usage), l);

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              SettingsNote(l.yourDataIntro),

              // ---------------------------------------------------------------
              SettingsSection(l.storedOnPhone),
              SettingsNote(l.storedOnPhoneNote, small: true),
              _DataTile(
                icon: Icons.favorite_border,
                title: l.tabLibrary,
                text: l.dataLibraryText(
                  l.favoriteCount(counts.favorites),
                  l.playlistCount(counts.playlists),
                ),
                onDelete: () => _run(
                  l.clearLibraryTitle,
                  l.clearLibraryMessage,
                  library.clearLibrary,
                  l.libraryCleared,
                ),
              ),
              _DataTile(
                icon: Icons.smartphone_rounded,
                title: l.onThisPhone,
                text: l.dataLocalSongsText(
                  l.songCount(local.count),
                  formatBytes(local.totalBytes, l),
                ),
                onDelete: () => _run(
                  l.clearLocalSongsTitle,
                  l.clearLocalSongsMessage,
                  _clearLocalSongs,
                  l.localSongsCleared,
                ),
              ),
              _DataTile(
                icon: Icons.history,
                title: l.listeningHistory,
                text: l.dataHistoryText(
                  l.songCount(counts.recents),
                  '${settings.historySize}',
                  settings.keepHistory ? l.historyUsedFor : l.historyOff,
                ),
                onDelete: () => _run(
                  l.clearHistoryTitle,
                  l.clearHistoryMessage,
                  library.clearRecents,
                  l.historyCleared,
                ),
              ),
              _DataTile(
                icon: Icons.music_note_outlined,
                title: l.audioCache,
                text: l.dataAudioCacheText(
                  size((u) => u.audioBytes),
                  formatMegabytes(settings.audioCacheLimitMb, l),
                ),
                onDelete: () => _run(
                  l.clearAudioCacheTitle,
                  l.clearAudioCacheMessage,
                  _clearAudio,
                  l.audioCacheEmptied,
                ),
              ),
              _DataTile(
                icon: Icons.image_outlined,
                title: l.artwork,
                text: l.dataArtworkText(size((u) => u.artworkBytes)),
                onDelete: () => _run(
                  l.clearArtworkTitle,
                  l.clearArtworkMessage,
                  _clearArtwork,
                  l.artworkCleared,
                ),
              ),
              _DataTile(
                icon: Icons.link,
                title: l.streamAddresses,
                text: l.dataStreamsText(l.addressCount(streams.length)),
                onDelete: () => _run(
                  l.clearStreamsTitle,
                  l.clearStreamsMessage,
                  streams.clear,
                  l.streamsCleared,
                ),
              ),
              _DataTile(
                icon: Icons.badge_outlined,
                title: l.youtubeSession,
                text: l.dataSessionText(usage == null
                    ? '…'
                    : usage.hasSession
                        ? l.sessionPresent
                        : l.sessionNone),
                onDelete: () => _run(
                  l.forgetSessionTitle,
                  l.forgetSessionMessage,
                  _forgetSession,
                  l.sessionForgotten,
                ),
              ),
              _DataTile(
                icon: Icons.bug_report_outlined,
                title: l.diagnosticsLog,
                text: l.dataLogText(l.lineCount(logLines)),
                onDelete: () => _run(
                  l.clearLogTitle,
                  l.clearLogMessage,
                  () async => diag.clear(),
                  l.logCleared,
                ),
              ),
              _DataTile(
                icon: Icons.tune,
                title: l.settingsTitle,
                text: l.dataSettingsText,
              ),
              if (Platform.isAndroid)
                _DataTile(
                  icon: Icons.system_update_alt,
                  title: l.downloadedUpdate,
                  text: l.dataUpdateText,
                ),

              // ---------------------------------------------------------------
              SettingsSection(l.leavesPhone),
              SettingsNote(l.leavesPhoneNote, small: true),
              _DataTile(
                icon: Icons.search,
                title: l.youtubeServers,
                text: l.dataYoutubeText,
              ),
              _DataTile(
                icon: Icons.dns_outlined,
                title: l.streamServerTitle,
                text: switch (settings.streamServerMode) {
                  StreamServerMode.pipepipe => 'PipePipe (prioritaire)',
                  StreamServerMode.auto => l.dataServerAuto,
                  StreamServerMode.manual => l.dataServerManual(
                      settings.streamServer?.host ?? l.yourServer),
                  StreamServerMode.off => l.dataServerOff,
                },
              ),
              _DataTile(
                icon: Icons.image_search,
                title: l.imageServers,
                text: l.dataImagesText,
              ),
              _DataTile(
                icon: Icons.update,
                title: 'GitHub',
                text: settings.updateChannel == UpdateChannel.manual
                    ? l.dataGithubManual
                    : l.dataGithubAuto,
              ),

              // ---------------------------------------------------------------
              SettingsSection(l.neverLeaves),
              SettingsNote(l.neverLeavesNote),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: Text(l.clearEverything),
                  onPressed: () => _run(
                    l.clearEverythingTitle,
                    l.clearEverythingMessage,
                    _clearEverything,
                    l.everythingCleared,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DataTile extends StatelessWidget {
  const _DataTile({
    required this.icon,
    required this.title,
    required this.text,
    this.onDelete,
  });

  final IconData icon;
  final String title;
  final String text;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(text),
      isThreeLine: true,
      trailing: onDelete == null
          ? null
          : IconButton(
              tooltip: context.l10n.clear,
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
    );
  }
}
