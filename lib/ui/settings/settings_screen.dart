// =============================================================================
// Settings screen.
//
// Basic mode (default): the essentials, simple and clear. Advanced mode (a
// switch at the bottom) adds every other setting. Detailed screens:
//  - Source audio      (audio_source_screen.dart)
//  - Mises à jour      (updates_screen.dart)
//  - Vos données       (your_data_screen.dart): what is stored, where, and
//                      where it goes
//  - Sécurité          (security_screen.dart): the security layer
// At the bottom: the app version and "By On55db".
//
// No setting here changes the audio quality: it is always the best stream
// the source offers.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_version.dart';
import '../../core/constants.dart';
import '../../core/security.dart';
import '../../data/settings/app_settings.dart';
import '../../data/sources/innertube/innertube_music_source.dart';
import '../../data/update/update_service.dart';
import '../../providers/core_providers.dart';
import 'audio_source_screen.dart';
import 'security_screen.dart';
import 'settings_widgets.dart';
import 'updates_screen.dart';
import 'your_data_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final AppSettings _settings = ref.read(appSettingsProvider);
  late Future<int> _cacheSize = ref.read(audioCacheProvider).sizeInBytes();

  void _refreshCacheSize() =>
      setState(() => _cacheSize = ref.read(audioCacheProvider).sizeInBytes());

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    // A detailed screen may have changed something shown here.
    if (mounted) _refreshCacheSize();
  }

  // ---------------------------------------------------------------------------
  // Actions (each one is saved, then applied right away)
  // ---------------------------------------------------------------------------

  Future<void> _setKeepHistory(bool value) async {
    await _settings.setKeepHistory(value);
    ref.read(libraryRepositoryProvider).recordHistory = value;
    setState(() {});
  }

  Future<void> _pickHistorySize() async {
    final size = await pickChoice<int>(
      context,
      title: 'Taille de l\'historique',
      values: AppSettings.historySizeChoices,
      current: _settings.historySize,
      label: (n) => '$n titres',
    );
    if (size == null) return;
    await _settings.setHistorySize(size);
    final library = ref.read(libraryRepositoryProvider)..maxRecents = size;
    await library.trimRecents();
    setState(() {});
  }

  Future<void> _clearHistory() async {
    final ok = await confirmAction(
      context,
      title: 'Effacer l\'historique ?',
      message: 'La liste des titres récemment écoutés sera supprimée.',
      action: 'Effacer',
    );
    if (!ok) return;
    await ref.read(libraryRepositoryProvider).clearRecents();
    if (mounted) showSettingsSnack(context, 'Historique effacé');
  }

  Future<void> _clearAudioCache() async {
    final ok = await confirmAction(
      context,
      title: 'Vider le cache audio ?',
      message: 'Les titres déjà téléchargés le seront de nouveau à la prochaine '
          'écoute (le titre en cours est gardé).',
      action: 'Vider',
    );
    if (!ok) return;
    final playing = ref.read(audioHandlerProvider).mediaItem.value?.id;
    final freed = await ref.read(audioCacheProvider).clear(keepTrackId: playing);
    if (!mounted) return;
    showSettingsSnack(context, '${formatBytes(freed)} libérés');
    _refreshCacheSize();
  }

  Future<void> _pickCacheLimit() async {
    final mb = await pickChoice<int>(
      context,
      title: 'Taille maximale du cache audio',
      values: AppSettings.audioCacheLimitChoices,
      current: _settings.audioCacheLimitMb,
      label: (mb) => '${formatMegabytes(mb)} (environ ${mb * 500 ~/ 512} titres)',
    );
    if (mb == null) return;
    await _settings.setAudioCacheLimitMb(mb);
    final cache = ref.read(audioCacheProvider)..maxBytes = mb * 1024 * 1024;
    await cache.trim();
    _refreshCacheSize();
  }

  Future<void> _setPrefetch(bool value) async {
    await _settings.setPrefetchNext(value);
    ref.read(audioHandlerProvider).prefetchNextHead = value;
    setState(() {});
  }

  Future<void> _setAdvanced(bool value) async {
    await _settings.setAdvancedMode(value);
    setState(() {});
  }

  Future<void> _resetSettings() async {
    final ok = await confirmAction(
      context,
      title: 'Réinitialiser les réglages ?',
      message: 'Tous les réglages reprennent leur valeur par défaut. Ta '
          'bibliothèque, ton historique et le cache sont gardés.',
      action: 'Réinitialiser',
    );
    if (!ok) return;
    await _settings.resetPreferences();
    // Apply the defaults right away.
    ref.read(libraryRepositoryProvider)
      ..recordHistory = _settings.keepHistory
      ..maxRecents = _settings.historySize;
    ref.read(audioCacheProvider).maxBytes = _settings.audioCacheLimitMb * 1024 * 1024;
    ref.read(audioHandlerProvider).prefetchNextHead = _settings.prefetchNext;
    await setPrivateScreen(_settings.privateScreen);
    ref.read(reduceMotionProvider.notifier).reload();
    final source = ref.read(musicSourceProvider);
    if (source is InnerTubeMusicSource) {
      await source.setRememberSession(_settings.rememberYouTubeSession);
    }
    if (!mounted) return;
    showSettingsSnack(context, 'Réglages réinitialisés');
    setState(() {});
  }

  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final advanced = _settings.advancedMode;

    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 8),
        children: [
          // ---------------------------------------------------------------
          const SettingsSection('Lecture'),
          ListTile(
            leading: const Icon(Icons.graphic_eq),
            title: const Text('Source audio'),
            subtitle: Text(streamServerModeLabel(_settings)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(const AudioSourceScreen()),
          ),
          if (advanced)
            SwitchListTile(
              value: _settings.prefetchNext,
              onChanged: _setPrefetch,
              secondary: const Icon(Icons.skip_next_outlined),
              title: const Text('Précharger le titre suivant'),
              subtitle: const Text(
                'Le début du titre suivant est téléchargé en même temps que le '
                'titre en cours : il démarre sans attendre, sans réveiller la '
                'radio une fois de plus.',
              ),
            ),

          // ---------------------------------------------------------------
          const SettingsSection('Bibliothèque'),
          SwitchListTile(
            value: _settings.keepHistory,
            onChanged: _setKeepHistory,
            secondary: const Icon(Icons.history),
            title: const Text('Historique d\'écoute'),
            subtitle: const Text(
              'Garde les titres écoutés pour « Récemment écoutés » et les '
              'recommandations. Il reste sur ton téléphone.',
            ),
          ),
          if (advanced)
            ListTile(
              leading: const Icon(Icons.format_list_numbered),
              title: const Text('Taille de l\'historique'),
              subtitle: Text('${_settings.historySize} titres'),
              onTap: _pickHistorySize,
            ),
          ListTile(
            leading: const Icon(Icons.delete_sweep_outlined),
            title: const Text('Effacer l\'historique'),
            onTap: _clearHistory,
          ),

          // ---------------------------------------------------------------
          const SettingsSection('Stockage'),
          FutureBuilder<int>(
            future: _cacheSize,
            builder: (context, snap) => ListTile(
              leading: const Icon(Icons.sd_storage_outlined),
              title: const Text('Cache audio'),
              subtitle: Text(
                '${snap.hasData ? formatBytes(snap.data!) : '…'} utilisés sur '
                '${formatMegabytes(_settings.audioCacheLimitMb)}. Les titres '
                'écoutés en entier se rejouent sans réseau.',
              ),
              trailing: TextButton(
                onPressed: _clearAudioCache,
                child: const Text('Vider'),
              ),
            ),
          ),
          if (advanced)
            ListTile(
              leading: const Icon(Icons.data_usage),
              title: const Text('Taille maximale du cache'),
              subtitle: Text(
                '${formatMegabytes(_settings.audioCacheLimitMb)}. Plus grand = '
                'plus de titres rejoués sans réseau (moins de batterie et de '
                'données).',
              ),
              onTap: _pickCacheLimit,
            ),

          // ---------------------------------------------------------------
          if (UpdateService.isSupported) ...[
            const SettingsSection('Mises à jour'),
            ListTile(
              leading: const Icon(Icons.system_update_alt),
              title: const Text('Mises à jour'),
              subtitle: Text(updateChannelLabel(_settings.updateChannel)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(const UpdatesScreen()),
            ),
          ],

          // ---------------------------------------------------------------
          const SettingsSection('Confidentialité et sécurité'),
          ListTile(
            leading: const Icon(Icons.shield_outlined),
            title: const Text('Vos données'),
            subtitle: const Text('Ce qu\'Osound stocke, où, et ce qui sort (ou pas)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(const YourDataScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Sécurité'),
            subtitle: Text(_settings.privateScreen
                ? 'Écran privé activé, protections actives'
                : 'Écran privé, session YouTube, protections actives'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(const SecurityScreen()),
          ),

          // ---------------------------------------------------------------
          const SettingsSection('Général'),
          SwitchListTile(
            value: ref.watch(reduceMotionProvider),
            onChanged: (v) => ref.read(reduceMotionProvider.notifier).set(v),
            secondary: const Icon(Icons.animation),
            title: const Text('Réduire les animations'),
            subtitle: const Text(
              'Les écrans changent sans animation. Le réglage « Supprimer les '
              'animations » du téléphone fait la même chose.',
            ),
          ),
          SwitchListTile(
            value: advanced,
            onChanged: _setAdvanced,
            secondary: const Icon(Icons.tune),
            title: const Text('Mode avancé'),
            subtitle: const Text('Affiche tous les réglages, pour un contrôle complet'),
          ),
          if (advanced)
            ListTile(
              leading: const Icon(Icons.restart_alt),
              title: const Text('Réinitialiser les réglages'),
              subtitle: const Text('Valeurs par défaut, sans toucher à ta bibliothèque'),
              onTap: _resetSettings,
            ),

          const _Footer(),
        ],
      ),
    );
  }
}

/// App version and "By On55db", at the very bottom.
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 40, 16, 24),
      child: Column(
        children: [
          Text(
            '$kAppName $kAppVersion',
            style: theme.textTheme.titleSmall?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 4),
          const Text(
            'By On55db',
            style: TextStyle(color: Colors.white38, fontSize: 12, letterSpacing: 0.4),
          ),
        ],
      ),
    );
  }
}
