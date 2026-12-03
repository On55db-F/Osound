// =============================================================================
// Settings > Vos données: what Osound stores, where, and where it goes (or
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
import '../../data/settings/app_settings.dart';
import '../../data/sources/innertube/innertube_client.dart';
import '../../data/sources/innertube/innertube_music_source.dart';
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
    final ok = await confirmAction(context, title: title, message: message, action: 'Effacer');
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

  Future<void> _clearEverything() async {
    await Future.wait([
      ref.read(libraryRepositoryProvider).clearLibrary(),
      _clearAudio(),
      _clearArtwork(),
      ref.read(streamUrlStoreProvider).clear(),
      _forgetSession(),
    ]);
    diag.clear();
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.read(libraryRepositoryProvider);
    final streams = ref.read(streamUrlStoreProvider);
    final settings = ref.read(appSettingsProvider);
    final counts = library.counts;
    final logLines = diag.entries.value.length;
    String plural(int n, String one, String many) => '$n ${n > 1 ? many : one}';

    return Scaffold(
      appBar: AppBar(title: const Text('Vos données')),
      body: FutureBuilder<_Usage>(
        future: _usage,
        builder: (context, snap) {
          final usage = snap.data;
          String size(int Function(_Usage) pick) =>
              usage == null ? '…' : formatBytes(pick(usage));

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              const SettingsNote(
                'Osound n\'a ni compte, ni publicité, ni statistiques. Rien '
                'n\'est envoyé à On55db ni à personne d\'autre que les serveurs '
                'listés plus bas, et seulement ce qu\'il faut pour la musique.',
              ),

              // ---------------------------------------------------------------
              const SettingsSection('Ce qui est stocké sur ton téléphone'),
              const SettingsNote(
                'Tout est dans l\'espace privé de l\'app : les autres applis n\'y '
                'ont pas accès, rien n\'est sauvegardé dans le cloud, et tout '
                'disparaît si tu désinstalles Osound.',
                small: true,
              ),
              _DataTile(
                icon: Icons.favorite_border,
                title: 'Bibliothèque',
                text: '${plural(counts.favorites, 'favori', 'favoris')}, '
                    '${plural(counts.playlists, 'playlist', 'playlists')}. '
                    'Stockage privé de l\'app.',
                onDelete: () => _run(
                  'Effacer la bibliothèque ?',
                  'Tes favoris, playlists et ton historique seront supprimés '
                      'définitivement.',
                  library.clearLibrary,
                  'Bibliothèque effacée',
                ),
              ),
              _DataTile(
                icon: Icons.history,
                title: 'Historique d\'écoute',
                text: '${plural(counts.recents, 'titre', 'titres')} '
                    '(${settings.historySize} au maximum). '
                    '${settings.keepHistory ? 'Sert à « Récemment écoutés » et aux recommandations.' : 'Enregistrement désactivé.'}',
                onDelete: () => _run(
                  'Effacer l\'historique ?',
                  'La liste des titres récemment écoutés sera supprimée.',
                  library.clearRecents,
                  'Historique effacé',
                ),
              ),
              _DataTile(
                icon: Icons.music_note_outlined,
                title: 'Cache audio',
                text: '${size((u) => u.audioBytes)} sur '
                    '${formatMegabytes(settings.audioCacheLimitMb)}. Les titres '
                    'écoutés, pour les rejouer sans réseau. Dossier cache : '
                    'le système peut le vider s\'il manque de place.',
                onDelete: () => _run(
                  'Vider le cache audio ?',
                  'Les titres déjà téléchargés le seront de nouveau à la '
                      'prochaine écoute (le titre en cours est gardé).',
                  _clearAudio,
                  'Cache audio vidé',
                ),
              ),
              _DataTile(
                icon: Icons.image_outlined,
                title: 'Pochettes',
                text: '${size((u) => u.artworkBytes)}. Images des titres, '
                    'gardées 60 jours. Dossier cache.',
                onDelete: () => _run(
                  'Vider le cache des pochettes ?',
                  'Les images seront téléchargées de nouveau quand elles '
                      's\'afficheront.',
                  _clearArtwork,
                  'Pochettes effacées',
                ),
              ),
              _DataTile(
                icon: Icons.link,
                title: 'Adresses des flux audio',
                text: '${plural(streams.length, 'adresse', 'adresses')}. '
                    'Pour relancer un titre récent sans nouvelle recherche. '
                    'Elles expirent d\'elles-mêmes après quelques heures.',
                onDelete: () => _run(
                  'Effacer les adresses des flux ?',
                  'Les prochains titres seront cherchés de nouveau.',
                  streams.clear,
                  'Adresses effacées',
                ),
              ),
              _DataTile(
                icon: Icons.badge_outlined,
                title: 'Session YouTube',
                text: '${usage == null ? '…' : usage.hasSession ? 'Présente' : 'Aucune'}. '
                    'Identifiant de visiteur anonyme que YouTube donne à chaque '
                    'appli, gardé 7 jours au maximum. Aucun compte.',
                onDelete: () => _run(
                  'Oublier la session YouTube ?',
                  'Une nouvelle session anonyme sera demandée à la prochaine '
                      'recherche.',
                  _forgetSession,
                  'Session oubliée',
                ),
              ),
              _DataTile(
                icon: Icons.bug_report_outlined,
                title: 'Journal de diagnostic',
                text: '${plural(logLines, 'ligne', 'lignes')}. Étapes de '
                    'chargement des titres, pour comprendre un problème (bouton '
                    '🐞). Noms des serveurs seulement, sans adresse complète. '
                    'Il ne quitte le téléphone que si tu le copies toi-même.',
                onDelete: () => _run(
                  'Effacer le journal ?',
                  'Le journal de diagnostic sera vidé.',
                  () async => diag.clear(),
                  'Journal effacé',
                ),
              ),
              const _DataTile(
                icon: Icons.tune,
                title: 'Réglages',
                text: 'Tes choix sur cet écran. Stockage privé de l\'app. '
                    'Pour les remettre à zéro : mode avancé, « Réinitialiser '
                    'les réglages ».',
              ),
              if (Platform.isAndroid)
                const _DataTile(
                  icon: Icons.system_update_alt,
                  title: 'Mise à jour téléchargée',
                  text: 'Le fichier d\'une nouvelle version, le temps de '
                      'l\'installer. Supprimé dès qu\'Android l\'a copié, et '
                      'au démarrage suivant au plus tard.',
                ),

              // ---------------------------------------------------------------
              const SettingsSection('Ce qui sort du téléphone'),
              const SettingsNote(
                'Comme pour toute connexion, chacun de ces serveurs voit ton '
                'adresse IP. Tout passe en HTTPS.',
                small: true,
              ),
              const _DataTile(
                icon: Icons.search,
                title: 'YouTube et YouTube Music',
                text: 'Tes recherches, l\'identifiant des titres écoutés (pour '
                    'les infos, les suggestions et le son) et la session '
                    'anonyme. Quand le son ne passe pas par un serveur '
                    'Invidious ou Piped, il vient directement de YouTube '
                    '(googlevideo.com). Jamais ta bibliothèque ni ton historique.',
              ),
              _DataTile(
                icon: Icons.dns_outlined,
                title: 'Serveur Invidious ou Piped',
                text: switch (settings.streamServerMode) {
                  StreamServerMode.auto =>
                    'Mode Automatique : l\'identifiant du titre écouté, envoyé '
                        'à une instance publique. La liste des instances vient de '
                        'api.invidious.io et de la documentation Piped sur GitHub '
                        '(une fois par jour au plus).',
                  StreamServerMode.manual =>
                    'Mode Mon serveur : l\'identifiant du titre écouté, envoyé '
                        'à ${settings.streamServer?.host ?? 'ton serveur'}.',
                  StreamServerMode.off =>
                    'Désactivé : aucun serveur intermédiaire n\'est contacté.',
                },
              ),
              const _DataTile(
                icon: Icons.image_search,
                title: 'Serveurs d\'images de YouTube',
                text: 'L\'adresse de chaque pochette affichée (i.ytimg.com, '
                    'lh3.googleusercontent.com), une seule fois grâce au cache.',
              ),
              _DataTile(
                icon: Icons.update,
                title: 'GitHub',
                text: settings.updateChannel == UpdateChannel.manual
                    ? 'Mises à jour en mode Manuel : contacté seulement quand tu '
                        'ouvres la page des versions.'
                    : 'Une demande de la liste des versions d\'Osound au '
                        'démarrage, puis le téléchargement si tu installes une '
                        'mise à jour. Aucun identifiant envoyé.',
              ),

              // ---------------------------------------------------------------
              const SettingsSection('Ce qui ne sort jamais'),
              const SettingsNote(
                'Ta bibliothèque, ton historique, tes réglages et le journal de '
                'diagnostic restent sur le téléphone. Pas de sauvegarde cloud, '
                'pas de transfert vers un nouveau téléphone, pas de statistiques '
                'd\'usage, pas de rapport de plantage envoyé.',
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: const Text('Tout effacer'),
                  onPressed: () => _run(
                    'Tout effacer ?',
                    'Bibliothèque, historique, caches, adresses des flux, '
                        'session YouTube et journal seront supprimés. Tes '
                        'réglages sont gardés.',
                    _clearEverything,
                    'Toutes les données ont été effacées',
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
              tooltip: 'Effacer',
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
    );
  }
}
