// =============================================================================
// Settings > General > Settings presets.
//
//  - Ready-made presets: battery saver, performance, compatibility (one tap).
//  - Your presets: three slots (#1, #2, #3) saved from the current settings.
//  - Export / import as a file (osound-presets.json), through the system's
//    file picker: no storage permission, nothing sent anywhere.
// See lib/data/settings/settings_presets.dart for what a preset holds.
// =============================================================================

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_version.dart';
import '../../core/diagnostics.dart';
import '../../data/settings/app_settings.dart';
import '../../data/settings/settings_presets.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../../providers/settings_apply.dart';
import 'settings_widgets.dart';

class PresetsScreen extends ConsumerStatefulWidget {
  const PresetsScreen({super.key});

  @override
  ConsumerState<PresetsScreen> createState() => _PresetsScreenState();
}

class _PresetsScreenState extends ConsumerState<PresetsScreen> {
  late final AppSettings _settings = ref.read(appSettingsProvider);
  late List<CustomPreset?> _slots = loadCustomPresets(_settings);

  String _nameOf(int index) {
    final name = _slots[index]?.name ?? '';
    return name.isEmpty ? context.l10n.customPresetName(index + 1) : name;
  }

  Future<void> _apply(PresetValues values, String name) async {
    await values.applyTo(_settings);
    await applyPresetSettings(ref);
    if (!mounted) return;
    showSettingsSnack(context, context.l10n.presetApplied(name));
    setState(() {});
  }

  Future<void> _store() async {
    await saveCustomPresets(_settings, _slots);
    setState(() => _slots = loadCustomPresets(_settings));
  }

  Future<void> _saveCurrent(int index) async {
    final l = context.l10n;
    final name = await _askName(_slots[index]?.name ?? l.customPresetName(index + 1));
    if (name == null) return;
    _slots[index] = CustomPreset(
      name: name,
      values: PresetValues.capture(_settings, reduceMotion: ref.read(reduceMotionProvider)),
    );
    await _store();
    if (mounted) showSettingsSnack(context, l.presetSaved(_nameOf(index)));
  }

  Future<void> _rename(int index) async {
    final preset = _slots[index];
    if (preset == null) return;
    final name = await _askName(_nameOf(index));
    if (name == null) return;
    _slots[index] = CustomPreset(name: name, values: preset.values);
    await _store();
  }

  Future<void> _delete(int index) async {
    _slots[index] = null;
    await _store();
    if (mounted) showSettingsSnack(context, context.l10n.presetDeleted);
  }

  Future<String?> _askName(String initial) async {
    final l = context.l10n;
    final controller = TextEditingController(text: initial);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.presetNameTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: CustomPreset.maxNameLength,
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(l.save),
          ),
        ],
      ),
    );
    controller.dispose();
    return name == null ? null : CustomPreset.cleanName(name);
  }

  // ---------------------------------------------------------------------------
  // File
  // ---------------------------------------------------------------------------

  Future<void> _export() async {
    final l = context.l10n;
    if (_slots.every((p) => p == null)) {
      showSettingsSnack(context, l.presetsNothingToExport);
      return;
    }
    final text = encodePresetsFile(_slots, appVersion: kAppVersion);
    try {
      final saved = await FilePicker.saveFile(
        fileName: kPresetsFileName,
        bytes: Uint8List.fromList(utf8.encode(text)),
        mimeType: 'application/json',
        dialogTitle: l.presetsExport,
      );
      if (saved != null && mounted) showSettingsSnack(context, l.presetsExported);
    } catch (e) {
      diag.error('Export des préréglages impossible : $e');
      if (mounted) showSettingsSnack(context, l.presetsFileError);
    }
  }

  Future<void> _import() async {
    final l = context.l10n;
    final Map<int, CustomPreset>? imported;
    try {
      final file = await FilePicker.pickFile(dialogTitle: l.presetsImport);
      if (file == null) return;
      final length = file.lengthSync() ?? await file.length();
      if (length == null || length > kMaxPresetsFileBytes) {
        imported = null;
      } else {
        imported = decodePresetsFile(await file.readAsBytes());
      }
    } catch (e) {
      diag.error('Import des préréglages impossible : $e');
      if (mounted) showSettingsSnack(context, l.presetsFileError);
      return;
    }
    if (!mounted) return;
    if (imported == null) {
      showSettingsSnack(context, l.presetsImportInvalid);
      return;
    }
    final slots = (imported.keys.toList()..sort()).map((s) => '#$s').join(', ');
    final ok = await confirmAction(
      context,
      title: l.presetsImportTitle,
      message: l.presetsImportMessage(slots),
      action: l.importAction,
    );
    if (!ok) return;
    imported.forEach((slot, preset) => _slots[slot - 1] = preset);
    await _store();
    if (mounted) showSettingsSnack(context, l.presetsImported(imported.length));
  }

  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ready = <(ReadyPreset, IconData, String, String)>[
      (ReadyPreset.batterySaver, Icons.battery_saver_outlined, l.presetBattery, l.presetBatteryDesc),
      (ReadyPreset.performance, Icons.speed, l.presetPerformance, l.presetPerformanceDesc),
      (ReadyPreset.compatibility, Icons.verified_outlined, l.presetCompatibility,
          l.presetCompatibilityDesc),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsPresets)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SettingsSection(l.readyPresets),
          for (final (preset, icon, title, desc) in ready)
            ListTile(
              leading: Icon(icon),
              title: Text(title),
              subtitle: Text(desc),
              trailing: TextButton(
                onPressed: () => _apply(readyPresetValues(preset), title),
                child: Text(l.presetApply),
              ),
            ),
          SettingsSection(l.yourPresets),
          for (var i = 0; i < kCustomPresetSlots; i++) _slotTile(i, l),
          SettingsSection(l.presetsExportImport),
          ListTile(
            leading: const Icon(Icons.upload_file),
            title: Text(l.presetsExport),
            onTap: _export,
          ),
          ListTile(
            leading: const Icon(Icons.file_open_outlined),
            title: Text(l.presetsImport),
            onTap: _import,
          ),
          SettingsNote(l.presetsShareNote, small: true),
        ],
      ),
    );
  }

  Widget _slotTile(int i, AppLocalizations l) {
    final preset = _slots[i];
    return ListTile(
      leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
      title: Text(_nameOf(i)),
      subtitle: Text(preset == null ? l.presetEmpty : '#${i + 1}'),
      onTap: () => preset == null ? _saveCurrent(i) : _apply(preset.values, _nameOf(i)),
      trailing: PopupMenuButton<String>(
        onSelected: (action) => switch (action) {
          'apply' => _apply(preset!.values, _nameOf(i)),
          'save' => _saveCurrent(i),
          'rename' => _rename(i),
          _ => _delete(i),
        },
        itemBuilder: (_) => [
          if (preset != null) PopupMenuItem(value: 'apply', child: Text(l.presetApply)),
          PopupMenuItem(value: 'save', child: Text(l.presetSaveCurrent)),
          if (preset != null) ...[
            PopupMenuItem(value: 'rename', child: Text(l.presetRename)),
            PopupMenuItem(value: 'delete', child: Text(l.delete)),
          ],
        ],
      ),
    );
  }
}
