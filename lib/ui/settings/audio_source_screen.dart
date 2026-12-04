// =============================================================================
// Settings > Source audio: where audio streams come from.
//  - PipePipe (recommended, default): PipePipe extractors first on Android,
//    the public Invidious instances after 2 failed attempts;
//  - Automatic classic (secondary): public Invidious instances from their
//    official list (refreshed every 24 h);
//  - My server: an Invidious address typed by the user (often
//    self-hosted), with a "Test" button;
//  - Off: YouTube directly only.
// =============================================================================

import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../data/settings/app_settings.dart';
import '../../data/sources/stream_server/instance_directory.dart';
import '../../data/sources/stream_server/stream_server_client.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import 'settings_widgets.dart';

/// Short label of a mode, for the main Settings screen.
String streamServerModeLabel(AppSettings settings, AppLocalizations l) =>
    switch (settings.streamServerMode) {
      StreamServerMode.pipepipe => l.sourcePipePipeLabel,
      StreamServerMode.auto => l.sourceAutoLabel,
      StreamServerMode.manual => settings.streamServer == null
          ? l.sourceManualUnset
          : l.sourceManualHost(settings.streamServer!.host),
      StreamServerMode.off => l.sourceOffLabel,
    };

class AudioSourceScreen extends ConsumerStatefulWidget {
  const AudioSourceScreen({super.key});

  @override
  ConsumerState<AudioSourceScreen> createState() => _AudioSourceScreenState();
}

class _AudioSourceScreenState extends ConsumerState<AudioSourceScreen> {
  late final AppSettings _settings = ref.read(appSettingsProvider);
  late StreamServerMode _mode = _settings.streamServerMode;
  late final _controller =
      TextEditingController(text: _settings.streamServer?.toString() ?? '');
  late final _visitorDataController =
      TextEditingController(text: _settings.poTokenVisitorData ?? '');
  late final _poTokenController =
      TextEditingController(text: _settings.poToken ?? '');

  bool _busy = false;
  String? _status;
  bool _statusIsError = false;

  @override
  void dispose() {
    _controller.dispose();
    _visitorDataController.dispose();
    _poTokenController.dispose();
    super.dispose();
  }

  Future<void> _setMode(StreamServerMode mode) async {
    setState(() {
      _mode = mode;
      _status = null;
    });
    await _settings.setStreamServerMode(mode);
  }

  Future<void> _savePoTokenOverride() async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final visitorData = _visitorDataController.text.trim();
      final poToken = _poTokenController.text.trim();
      await _settings.setPoTokenVisitorData(visitorData);
      await _settings.setPoToken(poToken);

      if (visitorData.isNotEmpty && poToken.isNotEmpty) {
        await ref.read(pipePipeSourceProvider).setManualPoToken(
              visitorData: visitorData,
              poToken: poToken,
            );
      } else {
        await ref.read(pipePipeSourceProvider).refreshPoToken(force: true);
      }

      if (mounted) {
        setState(() {
          _status = 'PoToken mis à jour';
          _statusIsError = false;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _testAndSave() async {
    final l = context.l10n;
    final url = normalizeServerUrl(_controller.text);
    if (url == null) {
      setState(() {
        _status = l.serverAddressRefused;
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
      _status = l.serverSaved(name);
      _statusIsError = false;
    } on SourceException catch (e) {
      _status = l.serverNotRecognized(e.message);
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
    final l = context.l10n;
    final directory = InstanceDirectory(_settings);
    try {
      final list = await directory.instances(forceRefresh: true);
      _status =
          list.isEmpty ? l.instancesFetchFailed : l.instancesAvailable(list.length);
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
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l.audioSource)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          SettingsNote(l.audioSourceNote),
          ChoiceTile(
            title: l.sourcePipePipeTitle,
            subtitle: l.sourcePipePipeDesc,
            selected: _mode == StreamServerMode.pipepipe,
            onTap: () => _setMode(StreamServerMode.pipepipe),
          ),
          ChoiceTile(
            title: l.sourceAutoTitle,
            subtitle: l.sourceAutoDesc,
            selected: _mode == StreamServerMode.auto,
            onTap: () => _setMode(StreamServerMode.auto),
          ),
          ChoiceTile(
            title: l.sourceManualTitle,
            subtitle: l.sourceManualDesc,
            selected: _mode == StreamServerMode.manual,
            onTap: () => _setMode(StreamServerMode.manual),
          ),
          ChoiceTile(
            title: l.sourceOffTitle,
            subtitle: l.sourceOffDesc,
            selected: _mode == StreamServerMode.off,
            onTap: () => _setMode(StreamServerMode.off),
          ),
          const Divider(height: 32),
          if (_mode == StreamServerMode.pipepipe) ...[
            ListTile(
              title: Text(l.sourcePipePipeInfo),
              subtitle: Text([
                Platform.isAndroid ? l.sourcePipePipeInfoDesc : l.sourcePipePipeNotHere,
                if (last != null) l.lastInstance(Uri.parse(last).host),
              ].join('\n')),
            ),
            if (_settings.advancedMode && Platform.isAndroid)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _visitorDataController,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: const InputDecoration(
                        labelText: 'Visitor Data (optionnel)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _poTokenController,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: const InputDecoration(
                        labelText: 'PoToken manuel (optionnel)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _busy ? null : _savePoTokenOverride,
                      child: const Text('Appliquer / Rafraîchir PoToken'),
                    ),
                  ],
                ),
              ),
          ],
          if (_mode == StreamServerMode.auto) ...[
            ListTile(
              title: Text(instances.urls.isEmpty
                  ? l.instancesNotFetched
                  : l.instancesKnown(instances.urls.length)),
              subtitle: Text(last == null
                  ? l.instancesAutoUpdated
                  : l.lastInstance(Uri.parse(last).host)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _refreshInstances,
                icon: const Icon(Icons.refresh),
                label: Text(l.refreshList),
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
                    enableSuggestions: false,
                    maxLength: 512,
                    decoration: InputDecoration(
                      labelText: l.serverAddress,
                      hintText: l.serverAddressHint,
                      helperText: l.serverAddressHelper,
                      counterText: '',
                    ),
                    onSubmitted: (_) => _testAndSave(),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _busy ? null : _testAndSave,
                    child: Text(l.testAndSave),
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
                    color: _statusIsError ? theme.colorScheme.error : context.muted(0.70)),
              ),
            ),
          SettingsNote(l.audioSourcePrivacy, small: true),
        ],
      ),
    );
  }
}
