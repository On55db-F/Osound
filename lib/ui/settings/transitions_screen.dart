// =============================================================================
// Settings > Sound > Transitions: crossfade between songs and gentle fades
// on play, pause and skip (both on by default).
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../audio/fade_config.dart';
import '../../data/settings/app_settings.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import 'settings_widgets.dart';

class TransitionsScreen extends ConsumerStatefulWidget {
  const TransitionsScreen({super.key});

  @override
  ConsumerState<TransitionsScreen> createState() => _TransitionsScreenState();
}

class _TransitionsScreenState extends ConsumerState<TransitionsScreen> {
  late final AppSettings _settings = ref.read(appSettingsProvider);

  Future<void> _save(FadeConfig value) async {
    await _settings.setFadeConfig(value);
    ref.read(audioHandlerProvider).fades = value;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fades = _settings.fadeConfig;
    FadeConfig copy({bool? crossfade, int? seconds, bool? smooth, int? ms}) => FadeConfig(
          crossfade: crossfade ?? fades.crossfade,
          crossfadeSeconds: seconds ?? fades.crossfadeSeconds,
          smoothControls: smooth ?? fades.smoothControls,
          controlFadeMs: ms ?? fades.controlFadeMs,
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.transitions)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SwitchListTile(
            value: fades.crossfade,
            onChanged: (v) => _save(copy(crossfade: v)),
            secondary: const Icon(Icons.compare_arrows_rounded),
            title: Text(l.crossfade),
            subtitle: Text(l.crossfadeDesc),
          ),
          ListTile(
            enabled: fades.crossfade,
            leading: const Icon(Icons.timelapse_rounded),
            title: Text(l.crossfadeLength),
            subtitle: Text(l.secondsValue(fades.crossfadeSeconds)),
            onTap: () async {
              final seconds = await pickChoice<int>(
                context,
                title: l.crossfadeLength,
                values: FadeConfig.crossfadeChoices,
                current: fades.crossfadeSeconds,
                label: l.secondsValue,
              );
              if (seconds != null) await _save(copy(seconds: seconds));
            },
          ),
          const Divider(height: 24),
          SwitchListTile(
            value: fades.smoothControls,
            onChanged: (v) => _save(copy(smooth: v)),
            secondary: const Icon(Icons.graphic_eq_rounded),
            title: Text(l.smoothControls),
            subtitle: Text(l.smoothControlsDesc),
          ),
          ListTile(
            enabled: fades.smoothControls,
            leading: const Icon(Icons.av_timer_rounded),
            title: Text(l.fadeLength),
            subtitle: Text(l.millisecondsValue(fades.controlFadeMs)),
            onTap: () async {
              final ms = await pickChoice<int>(
                context,
                title: l.fadeLength,
                values: FadeConfig.controlFadeChoices,
                current: fades.controlFadeMs,
                label: l.millisecondsValue,
              );
              if (ms != null) await _save(copy(ms: ms));
            },
          ),
          SettingsNote(l.transitionsNote, small: true),
        ],
      ),
    );
  }
}
