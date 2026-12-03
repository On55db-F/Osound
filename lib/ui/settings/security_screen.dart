// =============================================================================
// Settings > Sécurité: the switches of the security layer, and the list of
// protections that are always on.
// =============================================================================

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/security.dart';
import '../../data/settings/app_settings.dart';
import '../../data/sources/innertube/innertube_music_source.dart';
import '../../providers/core_providers.dart';
import 'settings_widgets.dart';

class SecurityScreen extends ConsumerStatefulWidget {
  const SecurityScreen({super.key});

  @override
  ConsumerState<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends ConsumerState<SecurityScreen> {
  late final AppSettings _settings = ref.read(appSettingsProvider);

  Future<void> _setPrivateScreen(bool value) async {
    await _settings.setPrivateScreen(value);
    await setPrivateScreen(value);
    if (mounted) setState(() {});
  }

  Future<void> _setRememberSession(bool value) async {
    await _settings.setRememberYouTubeSession(value);
    final source = ref.read(musicSourceProvider);
    if (source is InnerTubeMusicSource) await source.setRememberSession(value);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sécurité')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (privateScreenSupported)
            SwitchListTile(
              value: _settings.privateScreen,
              onChanged: _setPrivateScreen,
              secondary: const Icon(Icons.visibility_off_outlined),
              title: const Text('Écran privé'),
              subtitle: Text(Platform.isIOS
                  ? 'Masque le contenu d\'Osound dans le sélecteur d\'applis. '
                      'iOS ne permet pas de bloquer les captures d\'écran. Ne '
                      'change rien à la lecture.'
                  : 'Masque Osound dans les applis récentes et bloque les '
                      'captures d\'écran. Ne change rien à la lecture.'),
            ),
          SwitchListTile(
            value: _settings.rememberYouTubeSession,
            onChanged: _setRememberSession,
            secondary: const Icon(Icons.history_toggle_off),
            title: const Text('Mémoriser la session YouTube'),
            subtitle: const Text(
              'Garde l\'identifiant de visiteur anonyme que YouTube donne à '
              'chaque appli (7 jours max). Désactivé : il est effacé et un '
              'nouveau est demandé à chaque démarrage (première recherche un '
              'peu plus lente).',
            ),
          ),
          const SettingsSection('Protections toujours actives'),
          const _Protection(
            icon: Icons.lock_outline,
            title: 'Connexions chiffrées',
            text: 'Tout le trafic Internet passe en HTTPS. Le HTTP non chiffré '
                'n\'est accepté que pour un serveur de ton réseau local.',
          ),
          _Protection(
            icon: Icons.verified_outlined,
            title: 'Mises à jour vérifiées',
            text: Platform.isIOS
                ? 'Proposées uniquement depuis le dépôt officiel. Sur iPhone, '
                    'tu installes toi-même le fichier depuis GitHub.'
                : 'Uniquement depuis le dépôt officiel, avec contrôle de '
                    'l\'empreinte SHA-256 et de la clé de signature. Android '
                    'demande toujours ta confirmation.',
          ),
          _Protection(
            icon: Icons.cloud_off_outlined,
            title: 'Aucune sauvegarde cloud',
            text: Platform.isIOS
                ? 'Les données d\'Osound sont exclues des sauvegardes iCloud et '
                    'ordinateur.'
                : 'Les données d\'Osound ne sont ni sauvegardées dans le cloud '
                    'ni copiées vers un nouveau téléphone par Android.',
          ),
          const _Protection(
            icon: Icons.block,
            title: 'Aucun traceur',
            text: 'Pas d\'identifiant publicitaire, pas de statistiques, pas '
                'de compte. Permissions réduites au strict nécessaire.',
          ),
          const _Protection(
            icon: Icons.rule,
            title: 'Réglages contrôlés',
            text: 'Une valeur inconnue ou abîmée est remplacée par sa valeur '
                'par défaut. L\'adresse d\'un serveur est vérifiée (pas '
                'd\'identifiant ni de mot de passe dedans).',
          ),
          const _Protection(
            icon: Icons.bug_report_outlined,
            title: 'Journal de diagnostic discret',
            text: 'Il reste sur le téléphone et ne garde que le nom des '
                'serveurs, jamais les adresses complètes ni les jetons.',
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Protection extends StatelessWidget {
  const _Protection({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(text),
    );
  }
}
