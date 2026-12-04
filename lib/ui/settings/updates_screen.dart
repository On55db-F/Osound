// =============================================================================
// Settings > Updates: which new releases are offered at
// startup (all, minor, major, or manual = open the GitHub releases page), and
// a button to check now.
// =============================================================================

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_version.dart';
import '../../core/desktop.dart';
import '../../data/update/update_models.dart';
import '../../data/settings/app_settings.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../update/update_dialog.dart';
import 'settings_widgets.dart';

/// Short label of a channel, for the main Settings screen.
String updateChannelLabel(UpdateChannel channel, AppLocalizations l) =>
    switch (channel) {
      UpdateChannel.all => l.channelAllShort,
      UpdateChannel.minor => l.channelMinorShort,
      UpdateChannel.major => l.channelMajorShort,
      UpdateChannel.manual => l.channelManualShort,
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
        setState(() => _status = context.l10n.upToDate);
      } else {
        await showUpdateDialog(context, release);
      }
    } catch (e) {
      if (mounted) setState(() => _status = context.l10n.checkFailed);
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
    showSettingsSnack(context, context.l10n.skippedForgotten);
  }

  @override
  Widget build(BuildContext context) {
    final skipped = _settings.skippedUpdateVersion;
    final advanced = _settings.advancedMode;
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l.updatesTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          SettingsNote(isDesktop
              ? l.updatesNoteDesktop
              : Platform.isIOS
                  ? l.updatesNoteIos
                  : l.updatesNoteAndroid),
          SettingsNote(l.installedVersion(kAppVersion), small: true),
          for (final channel in UpdateChannel.values)
            ChoiceTile(
              title: switch (channel) {
                UpdateChannel.all => l.channelAll,
                UpdateChannel.minor => l.channelMinor,
                UpdateChannel.major => l.channelMajor,
                UpdateChannel.manual => l.channelManual,
              },
              subtitle: switch (channel) {
                UpdateChannel.all => l.channelAllDesc,
                UpdateChannel.minor => l.channelMinorDesc,
                UpdateChannel.major => l.channelMajorDesc,
                UpdateChannel.manual => l.channelManualDesc,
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
                  ? l.openReleasesOnGitHub
                  : l.checkForUpdate),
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
                final date =
                    MaterialLocalizations.of(context).formatShortMonthDay(expiry);
                return ListTile(
                  leading: Icon(needsRenewal(expiry, now)
                      ? Icons.warning_amber_rounded
                      : Icons.verified_outlined),
                  title: Text(l.signatureValidUntil(
                      date, renewalDelayLabel(expiry, now, l))),
                  subtitle: Text(l.signatureRenewHint),
                  onTap: () => ref.read(updateServiceProvider).openSideStore(),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_link),
              title: Text(l.addSideStoreSource),
              subtitle: Text(l.addSideStoreSourceDesc),
              onTap: _addSideStoreSource,
            ),
          ],
          if (advanced && skipped != null) ...[
            SettingsSection(l.advanced),
            ListTile(
              leading: const Icon(Icons.undo),
              title: Text(l.unskipVersion),
              subtitle: Text(l.unskipVersionDesc(skipped)),
              onTap: _forgetSkipped,
            ),
          ],
        ],
      ),
    );
  }
}
