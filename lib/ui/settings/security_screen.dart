// =============================================================================
// Settings > Security: the switches of the security layer, and the list of
// protections that are always on.
// =============================================================================

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/desktop.dart';
import '../../core/security.dart';
import '../../data/settings/app_settings.dart';
import '../../data/sources/innertube/innertube_music_source.dart';
import '../../l10n/l10n.dart';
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
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.security)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (privateScreenSupported)
            SwitchListTile(
              value: _settings.privateScreen,
              onChanged: _setPrivateScreen,
              secondary: const Icon(Icons.visibility_off_outlined),
              title: Text(l.privateScreen),
              subtitle: Text(Platform.isIOS
                  ? l.privateScreenDescIos
                  : l.privateScreenDescAndroid),
            ),
          SwitchListTile(
            value: _settings.rememberYouTubeSession,
            onChanged: _setRememberSession,
            secondary: const Icon(Icons.history_toggle_off),
            title: Text(l.rememberSession),
            subtitle: Text(l.rememberSessionDesc),
          ),
          SettingsSection(l.alwaysOnProtections),
          _Protection(
            icon: Icons.lock_outline,
            title: l.protEncryptedTitle,
            text: l.protEncrypted,
          ),
          _Protection(
            icon: Icons.verified_outlined,
            title: l.protUpdatesTitle,
            text: isDesktop
                ? l.protUpdatesDesktop
                : Platform.isIOS
                    ? l.protUpdatesIos
                    : l.protUpdatesAndroid,
          ),
          _Protection(
            icon: Icons.cloud_off_outlined,
            title: l.protBackupTitle,
            text: isDesktop
                ? l.protBackupDesktop
                : Platform.isIOS
                    ? l.protBackupIos
                    : l.protBackupAndroid,
          ),
          _Protection(
            icon: Icons.block,
            title: l.protTrackersTitle,
            text: l.protTrackers,
          ),
          _Protection(
            icon: Icons.rule,
            title: l.protSettingsTitle,
            text: l.protSettings,
          ),
          _Protection(
            icon: Icons.bug_report_outlined,
            title: l.protLogTitle,
            text: l.protLog,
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
