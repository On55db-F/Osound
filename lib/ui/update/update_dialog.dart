// =============================================================================
// Update popup: new version, its patch notes, and the install flow.
// Android: download with progress -> checks -> Android's confirmation screen.
// iOS: "Télécharger" opens the release page (the .ipa is sideloaded again).
// =============================================================================

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/update/update_models.dart';
import '../../data/update/update_service.dart';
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
      setState(() {
        _step = _Step.error;
        _error = switch (outcome) {
          InstallOutcome.cancelled => 'Installation annulée.',
          InstallOutcome.conflict =>
            'Android a refusé la mise à jour : la version installée n\'est pas '
                'signée avec la clé officielle. Installe cette version à la main '
                'depuis GitHub (une dernière désinstallation sera nécessaire).',
          InstallOutcome.storage => 'Espace de stockage insuffisant.',
          InstallOutcome.failure => 'L\'installation a échoué.',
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
    if (!UpdateService.canInstallInApp) {
      await _service.openReleasesPage(widget.release.pageUrl);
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
      _fail('Téléchargement impossible (${e.message ?? e.type.name})');
    } on UpdateException catch (e) {
      _fail(e.message);
    } catch (e) {
      _fail('Erreur inattendue : $e');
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
                        ? 'Version installée : ${snap.data!.version}'
                        : '',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Nouveautés', style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(notes.isEmpty ? 'Pas de notes pour cette version.' : notes),
                const SizedBox(height: 12),
                Text(
                  UpdateService.canInstallInApp
                      ? 'Tes favoris, playlists, historique et réglages sont conservés.'
                      : 'Sur iPhone : télécharge le fichier .ipa sur GitHub et '
                          'installe-le avec ton outil habituel (AltStore, '
                          'Sideloadly…) par-dessus l\'app actuelle, avec le même '
                          'identifiant Apple, pour garder tes favoris, playlists '
                          'et réglages.',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      _Step.downloading => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Téléchargement… ${(_progress * 100).round()} %'),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: _progress > 0 ? _progress : null),
          ],
        ),
      _Step.verifying => const _Busy('Vérification du fichier et de sa signature…'),
      _Step.installing => const Text(
          'Android va te demander de confirmer la mise à jour. '
          'L\'application se fermera pendant l\'installation : rouvre-la ensuite.'),
      _Step.needsPermission => const Text(
          'Pour installer la mise à jour, autorise Osound à installer des '
          'applications (« Sources inconnues »), puis reviens ici et appuie sur '
          '« Installer ».'),
      _Step.error => Text(_error ?? 'Erreur',
          style: TextStyle(color: theme.colorScheme.error)),
    };

    final actions = <Widget>[
      switch (_step) {
        _Step.offer => TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Plus tard'),
          ),
        _ => TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_step == _Step.downloading ? 'Annuler' : 'Fermer'),
          ),
      },
      if (_step == _Step.offer && widget.fromStartup)
        TextButton(onPressed: _skip, child: const Text('Ignorer cette version')),
      if (_step == _Step.needsPermission) ...[
        TextButton(
          onPressed: _service.openInstallSettings,
          child: const Text('Autoriser'),
        ),
        FilledButton(onPressed: _install, child: const Text('Installer')),
      ],
      if (_step == _Step.error)
        TextButton(
          onPressed: () => _service.openReleasesPage(widget.release.pageUrl),
          child: const Text('Voir sur GitHub'),
        ),
      if (_step == _Step.offer || _step == _Step.error)
        FilledButton(
          onPressed: _install,
          child: Text(_step == _Step.error
              ? 'Réessayer'
              : UpdateService.canInstallInApp
                  ? 'Installer'
                  : 'Télécharger'),
        ),
    ];

    return AlertDialog(
      title: Text('Osound ${widget.release.version} est disponible'),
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
