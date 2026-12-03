// =============================================================================
// Settings: where audio streams come from.
//  - Automatic: public Invidious / Piped instances, from their official
//    lists (refreshed every 24 h);
//  - My server: an Invidious or Piped address typed by the user (often
//    self-hosted), with a "Test" button;
//  - Off: YouTube directly only.
//
// Updates (Android): which new releases are offered at startup (all, minor,
// major, or manual = open the GitHub releases page), and a button to check
// now.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors.dart';
import '../../data/settings/app_settings.dart';
import '../../data/sources/stream_server/instance_directory.dart';
import '../../data/sources/stream_server/stream_server_client.dart';
import '../../data/update/update_service.dart';
import '../../providers/core_providers.dart';
import '../update/update_dialog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final AppSettings _settings = ref.read(appSettingsProvider);
  late StreamServerMode _mode = _settings.streamServerMode;
  late final _controller =
      TextEditingController(text: _settings.streamServer?.toString() ?? '');

  bool _busy = false;
  String? _status;
  bool _statusIsError = false;

  late UpdateChannel _updateChannel = _settings.updateChannel;
  bool _checkingUpdate = false;
  String? _updateStatus;

  Future<void> _setUpdateChannel(UpdateChannel channel) async {
    setState(() {
      _updateChannel = channel;
      _updateStatus = null;
    });
    await _settings.setUpdateChannel(channel);
  }

  Future<void> _checkUpdate() async {
    final updater = ref.read(updateServiceProvider);
    if (_updateChannel == UpdateChannel.manual) {
      await updater.openReleasesPage();
      return;
    }
    setState(() {
      _checkingUpdate = true;
      _updateStatus = null;
    });
    try {
      final release = await updater.check(_updateChannel);
      if (!mounted) return;
      if (release == null) {
        setState(() => _updateStatus = 'Osound est à jour');
      } else {
        await showUpdateDialog(context, release);
      }
    } catch (e) {
      if (mounted) setState(() => _updateStatus = 'Vérification impossible pour le moment');
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _setMode(StreamServerMode mode) async {
    setState(() {
      _mode = mode;
      _status = null;
    });
    await _settings.setStreamServerMode(mode);
  }

  Future<void> _testAndSave() async {
    final url = normalizeServerUrl(_controller.text);
    if (url == null) {
      setState(() {
        _status = 'Adresse invalide (exemple : https://invidious.exemple.org)';
        _statusIsError = true;
      });
      return;
    }
    setState(() {
      _busy = true;
      _status = null;
    });
    final client = StreamServerClient();
    try {
      final name = await client.identify(url);
      await _settings.setStreamServer(url);
      _controller.text = url.toString();
      _status = 'Serveur enregistré : $name';
      _statusIsError = false;
    } on SourceException catch (e) {
      _status = 'Serveur non reconnu : ${e.message}';
      _statusIsError = true;
    } finally {
      client.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refreshInstances() async {
    setState(() {
      _busy = true;
      _status = null;
    });
    final directory = InstanceDirectory(_settings);
    try {
      final list = await directory.instances(forceRefresh: true);
      _status = list.isEmpty
          ? 'Impossible de récupérer la liste pour le moment'
          : '${list.length} instances disponibles';
      _statusIsError = list.isEmpty;
    } finally {
      directory.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final instances = _settings.publicInstances;
    final last = _settings.lastWorkingInstance;

    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text('Source audio', style: theme.textTheme.titleMedium),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'La recherche et les pochettes viennent de YouTube Music. '
              'Le son peut passer par un serveur Invidious ou Piped, '
              'des projets libres qui gèrent les protections de YouTube de leur côté.',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          _ModeTile(
            title: 'Automatique',
            subtitle: 'Instances publiques Invidious et Piped, choisies dans leurs listes officielles',
            selected: _mode == StreamServerMode.auto,
            onTap: () => _setMode(StreamServerMode.auto),
          ),
          _ModeTile(
            title: 'Mon serveur',
            subtitle: 'Une instance Invidious ou Piped que tu choisis (par exemple la tienne)',
            selected: _mode == StreamServerMode.manual,
            onTap: () => _setMode(StreamServerMode.manual),
          ),
          _ModeTile(
            title: 'Désactivé',
            subtitle: 'YouTube directement, sans serveur intermédiaire',
            selected: _mode == StreamServerMode.off,
            onTap: () => _setMode(StreamServerMode.off),
          ),
          const Divider(height: 32),
          if (_mode == StreamServerMode.auto) ...[
            ListTile(
              title: Text(instances.urls.isEmpty
                  ? 'Liste pas encore récupérée'
                  : '${instances.urls.length} instances connues'),
              subtitle: Text(last == null
                  ? 'La liste est mise à jour automatiquement chaque jour'
                  : 'Dernière instance utilisée : ${Uri.parse(last).host}'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _refreshInstances,
                icon: const Icon(Icons.refresh),
                label: const Text('Actualiser la liste'),
              ),
            ),
          ],
          if (_mode == StreamServerMode.manual)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _controller,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Adresse du serveur',
                      hintText: 'https://invidious.exemple.org',
                      helperText: 'Pour Piped, mets l\'adresse de son API (souvent pipedapi.…)',
                    ),
                    onSubmitted: (_) => _testAndSave(),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _busy ? null : _testAndSave,
                    child: const Text('Tester et enregistrer'),
                  ),
                ],
              ),
            ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_status != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _status!,
                style: TextStyle(
                    color: _statusIsError ? theme.colorScheme.error : Colors.white70),
              ),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Text(
              'Vie privée : le serveur choisi voit quels titres tu écoutes, '
              'comme YouTube. Osound ne lui envoie rien d\'autre.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
          if (UpdateService.isSupported) ..._updateSection(theme),
        ],
      ),
    );
  }

  List<Widget> _updateSection(ThemeData theme) {
    final updater = ref.read(updateServiceProvider);
    return [
      const Divider(height: 32),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
        child: Text('Mises à jour', style: theme.textTheme.titleMedium),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: FutureBuilder(
          future: updater.deviceInfo(),
          builder: (_, snap) => Text(
            'Vérifiées au démarrage de l\'app (pas en continu), uniquement '
            'depuis le dépôt officiel On55db-F/Osound.'
            '${snap.hasData ? ' Version installée : ${snap.data!.version}.' : ''}',
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      ),
      _ModeTile(
        title: 'Toutes',
        subtitle: 'Chaque nouvelle version, petits correctifs compris (par défaut)',
        selected: _updateChannel == UpdateChannel.all,
        onTap: () => _setUpdateChannel(UpdateChannel.all),
      ),
      _ModeTile(
        title: 'Mineures',
        subtitle: 'Les nouvelles fonctions (0.5.0, 1.0.0…), sans les petits correctifs (0.5.1)',
        selected: _updateChannel == UpdateChannel.minor,
        onTap: () => _setUpdateChannel(UpdateChannel.minor),
      ),
      _ModeTile(
        title: 'Majeures',
        subtitle: 'Seulement les grandes versions (1.0.0, 2.0.0…)',
        selected: _updateChannel == UpdateChannel.major,
        onTap: () => _setUpdateChannel(UpdateChannel.major),
      ),
      _ModeTile(
        title: 'Manuel',
        subtitle: 'Aucune vérification automatique : le bouton ouvre la page des versions sur GitHub',
        selected: _updateChannel == UpdateChannel.manual,
        onTap: () => _setUpdateChannel(UpdateChannel.manual),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: OutlinedButton.icon(
          onPressed: _checkingUpdate ? null : _checkUpdate,
          icon: Icon(_updateChannel == UpdateChannel.manual
              ? Icons.open_in_new
              : Icons.system_update_alt),
          label: Text(_updateChannel == UpdateChannel.manual
              ? 'Ouvrir les versions sur GitHub'
              : 'Rechercher une mise à jour'),
        ),
      ),
      if (_checkingUpdate)
        const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      if (_updateStatus != null)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(_updateStatus!, style: const TextStyle(color: Colors.white70)),
        ),
      const SizedBox(height: 24),
    ];
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}
