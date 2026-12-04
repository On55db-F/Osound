// =============================================================================
// Settings > Sound > Equalizer.
//
// On/off, presets, and one slider per band of the phone's equalizer
// (Android). Moving a slider switches to the "Custom" preset, whose curve is
// saved as (frequency, gain) points so it also works on a phone with other
// bands. Changes are heard right away.
//
// iOS: just_audio's iOS player has no audio effects; the screen says so.
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../audio/sound_settings.dart';
import '../../core/desktop.dart';
import '../../core/theme.dart';
import '../../data/settings/app_settings.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../../providers/settings_apply.dart';
import 'settings_widgets.dart';
import 'sound_labels.dart';

class EqualizerScreen extends ConsumerStatefulWidget {
  const EqualizerScreen({super.key});

  /// The equalizer exists on Android only.
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  ConsumerState<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends ConsumerState<EqualizerScreen> {
  late final AppSettings _settings = ref.read(appSettingsProvider);

  /// Center frequencies shown (the phone's own once known).
  List<double> _frequencies = kDefaultEqFrequencies;
  double _min = -kMaxEqGainDb, _max = kMaxEqGainDb;

  /// Gains shown, one per entry of [_frequencies].
  late List<double> _gains = _gainsFor(_settings.soundConfig.curve);

  bool _effectsAvailable = true;

  @override
  void initState() {
    super.initState();
    if (EqualizerScreen.supported) _loadBands();
  }

  Future<void> _loadBands() async {
    final handler = ref.read(audioHandlerProvider);
    _effectsAvailable = handler.equalizerAvailable;
    final bands = await handler.equalizerBands();
    if (!mounted) return;
    setState(() {
      if (bands != null && bands.frequencies.isNotEmpty) {
        _frequencies = bands.frequencies;
        _min = bands.min.clamp(-kMaxEqGainDb, 0);
        _max = bands.max.clamp(0, kMaxEqGainDb);
      }
      _gains = _gainsFor(_settings.soundConfig.curve);
    });
  }

  List<double> _gainsFor(List<EqPoint> curve) => [
        for (final hz in _frequencies)
          eqGainAt(curve, hz).clamp(-kMaxEqGainDb, kMaxEqGainDb).toDouble(),
      ];

  Future<void> _setEnabled(bool value) async {
    await _settings.setEqualizerEnabled(value);
    await applySoundSettings(ref);
    setState(() {});
  }

  Future<void> _setPreset(EqPreset preset) async {
    await _settings.setEqualizerPreset(preset);
    if (!_settings.equalizerEnabled) await _settings.setEqualizerEnabled(true);
    await applySoundSettings(ref);
    setState(() => _gains = _gainsFor(_settings.soundConfig.curve));
  }

  /// While dragging: only the screen moves.
  void _dragBand(int index, double gain) => setState(() => _gains[index] = gain);

  /// Slider released: saved as the custom curve and heard.
  Future<void> _commitBands() async {
    final curve = [
      for (var i = 0; i < _frequencies.length; i++)
        (hz: _frequencies[i].clamp(20.0, 22000.0), db: (_gains[i] * 2).round() / 2),
    ];
    await _settings.setEqualizerCustom(curve);
    await _settings.setEqualizerPreset(EqPreset.custom);
    if (!_settings.equalizerEnabled) await _settings.setEqualizerEnabled(true);
    await applySoundSettings(ref);
    setState(() {});
  }

  Future<void> _resetFlat() => _setPreset(EqPreset.flat);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (!EqualizerScreen.supported) {
      return Scaffold(
        appBar: AppBar(title: Text(l.equalizer)),
        body: ListView(children: [
          SettingsNote(isDesktop ? l.equalizerDesktopNote : l.equalizerIosNote),
        ]),
      );
    }
    final enabled = _settings.equalizerEnabled;
    final preset = _settings.equalizerPreset;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.equalizer)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SwitchListTile(
            value: enabled,
            onChanged: _setEnabled,
            secondary: const Icon(Icons.equalizer),
            title: Text(l.useEqualizer),
          ),
          if (!_effectsAvailable) SettingsNote(l.equalizerRestartNote),
          SettingsSection(l.equalizerPresets),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final p in EqPreset.values)
                  if (p != EqPreset.custom || _settings.equalizerCustom.isNotEmpty)
                    ChoiceChip(
                      label: Text(eqPresetLabel(p, l)),
                      selected: enabled && p == preset,
                      onSelected: (_) => _setPreset(p),
                    ),
              ],
            ),
          ),
          SettingsSection(l.equalizerBands),
          for (var i = 0; i < _frequencies.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    child: Text(_hz(_frequencies[i]),
                        style: theme.textTheme.bodyMedium?.copyWith(color: context.muted(0.70))),
                  ),
                  Expanded(
                    child: Slider(
                      value: _gains[i].clamp(_min, _max),
                      min: _min,
                      max: _max,
                      divisions: ((_max - _min) * 2).round(),
                      onChanged: (v) => _dragBand(i, v),
                      onChangeEnd: (_) => _commitBands(),
                    ),
                  ),
                  SizedBox(
                    width: 56,
                    child: Text(
                      '${_gains[i] > 0 ? '+' : ''}${formatDb(_round(_gains[i]))} dB',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextButton.icon(
                onPressed: _resetFlat,
                icon: const Icon(Icons.restart_alt),
                label: Text(l.equalizerResetFlat),
              ),
            ),
          ),
          SettingsNote(l.equalizerNote, small: true),
        ],
      ),
    );
  }

  static num _round(double db) {
    final half = (db * 2).round() / 2;
    return half == half.roundToDouble() ? half.round() : half;
  }

  static String _hz(double hz) => hz >= 1000
      ? '${(hz / 1000).toStringAsFixed(hz % 1000 == 0 || hz >= 10000 ? 0 : 1)} kHz'
      : '${hz.round()} Hz';
}
