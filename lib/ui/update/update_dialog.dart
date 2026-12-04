// =============================================================================
// Update popup: new version, its patch notes, and the install flow.
// Android: download with progress -> checks -> Android's confirmation screen.
// iOS: "Update" hands the new .ipa to SideStore (release page if
// SideStore isn't installed).
// =============================================================================

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/desktop.dart';
import '../../core/theme.dart';
import '../../data/update/update_models.dart';
import '../../data/update/update_service.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';

/// Shows the popup for [release]. [fromStartup]: offered automatically, so
/// the user can also ignore this version.
Future<void> showUpdateDialog(
  BuildContext context,
  UpdateRelease release, {
  bool fromStartup = false,
}) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _UpdateDialog(release: release, fromStartup: fromStartup),
    );

enum _Step { offer, downloading, verifying, installing, needsPermission, error }

class _UpdateDialog extends ConsumerStatefulWidget {
  const _UpdateDialog({required this.release, required this.fromStartup});

  final UpdateRelease release;
  final bool fromStartup;

  @override
  ConsumerState<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends ConsumerState<_UpdateDialog> {
  late final UpdateService _service = ref.read(updateServiceProvider);
  _Step _step = _Step.offer;
  double _progress = 0;
  String? _error;
  CancelToken? _cancel;
  StreamSubscription<InstallOutcome>? _results;

  @override
  void initState() {
    super.initState();
    _results = _service.installResults.listen((outcome) {
      if (!mounted) return;
      final l = context.l10n;
      setState(() {
        _step = _Step.error;
        _error = switch (outcome) {
          InstallOutcome.cancelled => l.installCancelled,
          InstallOutcome.conflict => l.installConflict,
          InstallOutcome.storage => l.installStorage,
          InstallOutcome.failure => l.installFailed,
        };
      });
    });
  }

  @override
  void dispose() {
    _cancel?.cancel();
    _results?.cancel();
    super.dispose();
  }

  Future<void> _install() async {
    if (isDesktop) {
      // Computers: the user downloads the installer from the release page.
      await _service.openReleasesPage(widget.release.pageUrl);
      if (mounted) Navigator.of(context).pop();
      return;
    }
    if (!UpdateService.canInstallInApp) {
      await _service.installWithSideStore(widget.release);
      if (mounted) Navigator.of(context).pop();
      return;
    }
    if (!await _service.canInstall()) {
      setState(() => _step = _Step.needsPermission);
      return;
    }
    setState(() {
      _step = _Step.downloading;
      _progress = 0;
      _error = null;
    });
    final cancel = _cancel = CancelToken();
    try {
      final asset = await _service.assetFor(widget.release);
      final file = await _service.download(
        asset,
        cancelToken: cancel,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      if (!mounted) return;
      setState(() => _step = _Step.verifying);
      await _service.verify(file, asset, widget.release);
      if (!mounted) return;
      setState(() => _step = _Step.installing);
      await _service.install(file);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) return;
      _fail(currentL10n.downloadFailed(e.message ?? e.type.name));
    } on UpdateException catch (e) {
      _fail(e.message);
    } catch (e) {
      _fail(currentL10n.unexpectedErrorDetail(e.toString()));
    }
  }

  void _fail(String message) {
    if (mounted) {
      setState(() {
        _step = _Step.error;
        _error = message;
      });
    }
  }

  Future<void> _skip() async {
    await ref
        .read(appSettingsProvider)
        .setSkippedUpdateVersion(widget.release.version.toString());
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notes = plainReleaseNotes(widget.release.notes);
    final l = context.l10n;

    final Widget body = switch (_step) {
      _Step.offer => ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FutureBuilder(
                  future: _service.deviceInfo(),
                  builder: (_, snap) => Text(
                    snap.hasData
                        ? l.installedVersion(snap.data!.version.toString())
                        : '',
                    style: TextStyle(color: context.muted(0.54), fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),
                Text(l.whatsNew, style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(notes.isEmpty ? l.noReleaseNotes : notes),
                const SizedBox(height: 12),
                Text(
                  UpdateService.canInstallInApp
                      ? l.updateKeepsData
                      : isDesktop
                          ? l.updateDesktopKeepsData
                          : l.updateSideStoreKeepsData,
                  style: TextStyle(color: context.muted(0.54), fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      _Step.downloading => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.downloadingPercent((_progress * 100).round().toString())),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: _progress > 0 ? _progress : null),
          ],
        ),
      _Step.verifying => _Busy(l.verifyingUpdate),
      _Step.installing => Text(l.installingUpdate),
      _Step.needsPermission => Text(l.needsInstallPermission),
      _Step.error => Text(_error ?? l.error,
          style: TextStyle(color: theme.colorScheme.error)),
    };

    final actions = <Widget>[
      switch (_step) {
        _Step.offer => TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.later),
          ),
        _ => TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_step == _Step.downloading ? l.cancel : l.close),
          ),
      },
      if (_step == _Step.offer && widget.fromStartup)
        TextButton(onPressed: _skip, child: Text(l.skipThisVersion)),
      if (_step == _Step.needsPermission) ...[
        TextButton(
          onPressed: _service.openInstallSettings,
          child: Text(l.allow),
        ),
        FilledButton(onPressed: _install, child: Text(l.install)),
      ],
      if (_step == _Step.error)
        TextButton(
          onPressed: () => _service.openReleasesPage(widget.release.pageUrl),
          child: Text(l.viewOnGitHub),
        ),
      if (_step == _Step.offer || _step == _Step.error)
        FilledButton(
          onPressed: _install,
          child: Text(_step == _Step.error
              ? l.retry
              : UpdateService.canInstallInApp
                  ? l.install
                  : isDesktop
                      ? l.downloadUpdate
                      : l.updateAction),
        ),
    ];

    return AlertDialog(
      title: Text(l.updateAvailable(widget.release.version.toString())),
      content: body,
      actions: actions,
    );
  }
}

class _Busy extends StatelessWidget {
  const _Busy(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          const SizedBox(
              width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 16),
          Expanded(child: Text(label)),
        ],
      );
}
