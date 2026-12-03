// =============================================================================
// Settings > Mises à jour: which new releases are offered at
// startup (all, minor, major, or manual = open the GitHub releases page), and
// a button to check now.
// =============================================================================

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_version.dart';
import '../../data/update/update_models.dart';
import '../../data/settings/app_settings.dart';
import '../../providers/core_providers.dart';
import '../update/update_dialog.dart';
import 'settings_widgets.dart';

/// Short label of a channel, for the main Settings screen.
String updateChannelLabel(UpdateChannel channel) => switch (channel) {
      UpdateChannel.all => 'Toutes les versions',
      UpdateChannel.minor => 'Nouvelles fonctions seulement',
      UpdateChannel.major => 'Grandes versions seulement',
      UpdateChannel.manual => 'Manuel (aucune vérification automatique)',
    };

class UpdatesScreen extends ConsumerStatefulWidget {
  const UpdatesScreen({super.key});

  @override
  ConsumerState<UpdatesScreen> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends ConsumerState<UpdatesScreen> {
  late final AppSettings _settings = ref.read(appSettingsProvider);
  late UpdateChannel _channel = _settings.updateChannel;
  late final Future<DateTime?> _signatureExpiry =
      ref.read(updateServiceProvider).signatureExpiry();
  bool _checking = false;
  String? _status;

  Future<void> _setChannel(UpdateChannel channel) async {
    setState(() {
      _channel = channel;
      _status = null;
    });
    await _settings.setUpdateChannel(channel);
  }

  Future<void> _check() async {
    final updater = ref.read(updateServiceProvider);
    if (_channel == UpdateChannel.manual) {
      await updater.openReleasesPage();
      return;
    }
    setState(() {
      _checking = true;
      _status = null;
    });
    try {
      final release = await updater.check(_channel);
      if (!mounted) return;
      if (release == null) {
        setState(() => _status = 'Osound est à jour');
      } else {
        await showUpdateDialog(context, release);
      }
    } catch (e) {
      if (mounted) setState(() => _status = 'Vérification impossible pour le moment');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  /// iOS: adds the Osound source to SideStore (updates listed there too).
  Future<void> _addSideStoreSource() async {
    final updater = ref.read(updateServiceProvider);
    if (!await updater.addSideStoreSource()) {
      await updater.openReleasesPage(kIosInstallGuideUrl);
    }
  }

  Future<void> _forgetSkipped() async {
    await _settings.setSkippedUpdateVersion(null);
    if (!mounted) return;
    setState(() {});
    showSettingsSnack(context, 'Cette version sera de nouveau proposée');
  }

  @override
  Widget build(BuildContext context) {
    final skipped = _settings.skippedUpdateVersion;
    final advanced = _settings.advancedMode;

    return Scaffold(
      appBar: AppBar(title: const Text('Mises à jour')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          SettingsNote(Platform.isIOS
              ? 'Vérifiées au démarrage de l\'app (une fois, pas en continu), '
                  'uniquement depuis le dépôt officiel On55db-F/Osound. Sur '
                  'iPhone, « Mettre à jour » passe la nouvelle version à '
                  'SideStore, qui l\'installe par-dessus l\'app actuelle en '
                  'gardant tes données.'
              : 'Vérifiées au démarrage de l\'app (une fois, pas en continu), '
                  'uniquement depuis le dépôt officiel On55db-F/Osound. Avant '
                  'l\'installation, le fichier est contrôlé : empreinte SHA-256, '
                  'nom du paquet, version et même clé de signature que l\'app '
                  'installée. Tes favoris, playlists et réglages sont conservés.'),
          SettingsNote('Version installée : $kAppVersion', small: true),
          for (final channel in UpdateChannel.values)
            ChoiceTile(
              title: switch (channel) {
                UpdateChannel.all => 'Toutes',
                UpdateChannel.minor => 'Mineures',
                UpdateChannel.major => 'Majeures',
                UpdateChannel.manual => 'Manuel',
              },
              subtitle: switch (channel) {
                UpdateChannel.all =>
                  'Chaque nouvelle version, petits correctifs compris (par défaut)',
                UpdateChannel.minor =>
                  'Les nouvelles fonctions (0.6.0, 1.0.0…), sans les petits correctifs (0.6.1)',
                UpdateChannel.major => 'Seulement les grandes versions (1.0.0, 2.0.0…)',
                UpdateChannel.manual =>
                  'Aucune vérification automatique : le bouton ouvre la page des versions sur GitHub',
              },
              selected: _channel == channel,
              onTap: () => _setChannel(channel),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: OutlinedButton.icon(
              onPressed: _checking ? null : _check,
              icon: Icon(_channel == UpdateChannel.manual
                  ? Icons.open_in_new
                  : Icons.system_update_alt),
              label: Text(_channel == UpdateChannel.manual
                  ? 'Ouvrir les versions sur GitHub'
                  : 'Rechercher une mise à jour'),
            ),
          ),
          if (_checking)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_status != null) SettingsNote(_status!),
          if (Platform.isIOS) ...[
            const SettingsSection('SideStore'),
            FutureBuilder<DateTime?>(
              future: _signatureExpiry,
              builder: (context, snap) {
                final expiry = snap.data;
                if (expiry == null) return const SizedBox.shrink();
                final now = DateTime.now();
                final date = '${expiry.day.toString().padLeft(2, '0')}/'
                    '${expiry.month.toString().padLeft(2, '0')}';
                return ListTile(
                  leading: Icon(needsRenewal(expiry, now)
                      ? Icons.warning_amber_rounded
                      : Icons.verified_outlined),
                  title: Text('Signature valable jusqu\'au $date '
                      '(${renewalDelayLabel(expiry, now)})'),
                  subtitle: const Text(
                    'SideStore la renouvelle tout seul avant la fin (LocalDevVPN '
                    'connecté). Touche pour ouvrir SideStore et la renouveler.',
                  ),
                  onTap: () => ref.read(updateServiceProvider).openSideStore(),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_link),
              title: const Text('Ajouter la source Osound à SideStore'),
              subtitle: const Text(
                'SideStore affichera Osound et ses mises à jour, et renouvelle '
                'la signature de l\'app tous les 7 jours.',
              ),
              onTap: _addSideStoreSource,
            ),
          ],
          if (advanced && skipped != null) ...[
            const SettingsSection('Avancé'),
            ListTile(
              leading: const Icon(Icons.undo),
              title: const Text('Ne plus ignorer la version ignorée'),
              subtitle: Text('Version $skipped : elle sera de nouveau proposée'),
              onTap: _forgetSkipped,
            ),
          ],
        ],
      ),
    );
  }
}
