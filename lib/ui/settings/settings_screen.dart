// =============================================================================
// Settings screen.
//
// Basic mode (default): the essentials, simple and clear. Advanced mode (a
// switch at the bottom) adds every other setting. Detailed screens:
//  - Audio source      (audio_source_screen.dart)
//  - Updates           (updates_screen.dart)
//  - Your data         (your_data_screen.dart): what is stored, where, and
//                      where it goes
//  - Security          (security_screen.dart): the security layer
//  - Equalizer         (equalizer_screen.dart)
//  - Volume limiter    (limiter_screen.dart)
//  - Settings presets  (presets_screen.dart): ready-made and custom
//                      presets, export / import as a file
//  - Library backup    (library_backup_actions.dart): favorites,
//                      playlists, history and settings to a file, and back
// Settings is a tab of its own in the bottom bar.
// The language is a basic setting (first tile of "General").
// At the bottom: the app version and "By On55db".
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../audio/audio_quality.dart';
import '../../core/app_version.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../data/settings/app_settings.dart';
import '../../data/update/update_service.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../../providers/settings_apply.dart';
import '../../providers/theme_providers.dart';
import '../shell/tab_scroll.dart';
import 'audio_source_screen.dart';
import 'equalizer_screen.dart';
import 'library_backup_actions.dart';
import 'limiter_screen.dart';
import 'presets_screen.dart';
import 'security_screen.dart';
import 'settings_widgets.dart';
import 'sound_labels.dart';
import 'theme_screen.dart';
import 'transitions_screen.dart';
import 'updates_screen.dart';
import 'your_data_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final AppSettings _settings = ref.read(appSettingsProvider);
  late Future<int> _cacheSize = ref.read(audioCacheProvider).sizeInBytes();

  void _refreshCacheSize() =>
      setState(() => _cacheSize = ref.read(audioCacheProvider).sizeInBytes());

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    // A detailed screen may have changed something shown here.
    if (mounted) _refreshCacheSize();
  }

  // ---------------------------------------------------------------------------
  // Actions (each one is saved, then applied right away)
  // ---------------------------------------------------------------------------

  Future<void> _setKeepHistory(bool value) async {
    await _settings.setKeepHistory(value);
    ref.read(libraryRepositoryProvider).recordHistory = value;
    setState(() {});
  }

  Future<void> _pickHistorySize() async {
    final l = context.l10n;
    final size = await pickChoice<int>(
      context,
      title: l.historySize,
      values: AppSettings.historySizeChoices,
      current: _settings.historySize,
      label: l.songCount,
    );
    if (size == null) return;
    await _settings.setHistorySize(size);
    final library = ref.read(libraryRepositoryProvider)..maxRecents = size;
    await library.trimRecents();
    setState(() {});
  }

  Future<void> _clearHistory() async {
    final l = context.l10n;
    final ok = await confirmAction(
      context,
      title: l.clearHistoryTitle,
      message: l.clearHistoryMessage,
      action: l.clear,
    );
    if (!ok) return;
    await ref.read(libraryRepositoryProvider).clearRecents();
    if (mounted) showSettingsSnack(context, l.historyCleared);
  }

  Future<void> _clearAudioCache() async {
    final l = context.l10n;
    final ok = await confirmAction(
      context,
      title: l.clearAudioCacheTitle,
      message: l.clearAudioCacheMessage,
      action: l.emptyAction,
    );
    if (!ok) return;
    final playing = ref.read(audioHandlerProvider).mediaItem.value?.id;
    final freed = await ref.read(audioCacheProvider).clear(keepTrackId: playing);
    if (!mounted) return;
    showSettingsSnack(context, l.bytesFreed(formatBytes(freed, l)));
    _refreshCacheSize();
  }

  Future<void> _pickCacheLimit() async {
    final l = context.l10n;
    final mb = await pickChoice<int>(
      context,
      title: l.maxAudioCacheSize,
      values: AppSettings.audioCacheLimitChoices,
      current: _settings.audioCacheLimitMb,
      label: (mb) => l.cacheLimitChoice(formatMegabytes(mb, l), '${mb * 500 ~/ 512}'),
    );
    if (mb == null) return;
    await _settings.setAudioCacheLimitMb(mb);
    final cache = ref.read(audioCacheProvider)..maxBytes = mb * 1024 * 1024;
    await cache.trim();
    _refreshCacheSize();
  }

  Future<void> _setPrefetch(bool value) async {
    await _settings.setPrefetchNext(value);
    ref.read(audioHandlerProvider).prefetchNextHead = value;
    setState(() {});
  }

  Future<void> _pickAudioQuality() async {
    final l = context.l10n;
    final quality = await pickChoice<AudioQuality>(
      context,
      title: l.audioQuality,
      values: AudioQuality.values,
      current: _settings.audioQuality,
      label: (q) => audioQualityLabel(q, l),
      description: (q) => audioQualityDesc(q, l),
    );
    if (quality == null || quality == _settings.audioQuality) return;
    await _settings.setAudioQuality(quality);
    await applyAudioQuality(ref);
    if (mounted) showSettingsSnack(context, l.qualityNote);
    setState(() {});
  }

  Future<void> _setNormalization(bool value) async {
    await _settings.setNormalization(value);
    await applySoundSettings(ref);
    setState(() {});
  }

  Future<void> _pickCloseBehavior() async {
    final l = context.l10n;
    final behavior = await pickChoice<CloseBehavior>(
      context,
      title: l.closeBehavior,
      values: CloseBehavior.values,
      current: _settings.closeBehavior,
      label: (b) => closeBehaviorLabel(b, l),
      description: (b) => closeBehaviorDesc(b, l),
    );
    if (behavior == null) return;
    await _settings.setCloseBehavior(behavior);
    applyCloseBehavior(ref);
    setState(() {});
  }

  Future<void> _setInfinitePlay(bool value) async {
    await _settings.setInfinitePlay(value);
    ref.read(audioHandlerProvider).infinitePlay = value;
    setState(() {});
  }

  Future<void> _setAdvanced(bool value) async {
    await _settings.setAdvancedMode(value);
    setState(() {});
  }

  Future<void> _pickLanguage() async {
    final code = await pickChoice<String>(
      context,
      title: context.l10n.language,
      values: kLanguageNames.keys.toList(),
      current: ref.read(languageProvider) ?? deviceLanguage(),
      label: (code) => kLanguageNames[code]!,
    );
    if (code == null) return;
    // The whole app switches right away, this screen included.
    await ref.read(languageProvider.notifier).set(code);
  }

  Future<void> _resetSettings() async {
    final l = context.l10n;
    final ok = await confirmAction(
      context,
      title: l.resetSettingsTitle,
      message: l.resetSettingsMessage,
      action: l.resetAction,
    );
    if (!ok) return;
    await _settings.resetPreferences();
    // Apply the defaults right away.
    await applyAllSettings(ref);
    if (!mounted) return;
    showSettingsSnack(context, l.settingsWereReset);
    setState(() {});
  }

  String _transitionsSummary(AppLocalizations l) {
    final fades = _settings.fadeConfig;
    if (fades.crossfade) return l.transitionsSummary(fades.crossfadeSeconds);
    return fades.smoothControls ? l.transitionsSmoothOnly : l.transitionsOff;
  }

  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final advanced = _settings.advancedMode;
    final l = context.l10n;
    final language = ref.watch(languageProvider) ?? deviceLanguage();

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        controller: TabScroll.maybeOf(context),
        padding: const EdgeInsets.only(bottom: 8),
        children: [
          // ---------------------------------------------------------------
          SettingsSection(l.sectionPlayback),
          ListTile(
            leading: const Icon(Icons.graphic_eq),
            title: Text(l.audioSource),
            subtitle: Text(streamServerModeLabel(_settings, l)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(const AudioSourceScreen()),
          ),
          SwitchListTile(
            value: _settings.infinitePlay,
            onChanged: _setInfinitePlay,
            secondary: const Icon(Icons.all_inclusive_rounded),
            title: Text(l.infinitePlay),
            subtitle: Text(l.infinitePlayDesc),
          ),
          if (advanced)
            SwitchListTile(
              value: _settings.prefetchNext,
              onChanged: _setPrefetch,
              secondary: const Icon(Icons.skip_next_outlined),
              title: Text(l.prefetchNext),
              subtitle: Text(l.prefetchNextDesc),
            ),

          // ---------------------------------------------------------------
          SettingsSection(l.sectionSound),
          ListTile(
            leading: const Icon(Icons.high_quality_outlined),
            title: Text(l.audioQuality),
            subtitle: Text(audioQualityLabel(_settings.audioQuality, l)),
            onTap: _pickAudioQuality,
          ),
          SwitchListTile(
            value: _settings.normalization,
            onChanged: _setNormalization,
            secondary: const Icon(Icons.volume_down_alt),
            title: Text(l.volumeNormalization),
            subtitle: Text(l.volumeNormalizationDesc),
          ),
          ListTile(
            leading: const Icon(Icons.equalizer),
            title: Text(l.equalizer),
            subtitle: Text(!EqualizerScreen.supported
                ? l.equalizerUnsupported
                : _settings.equalizerEnabled
                    ? l.equalizerOnPreset(eqPresetLabel(_settings.equalizerPreset, l))
                    : l.equalizerOff),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(const EqualizerScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.compare_arrows_rounded),
            title: Text(l.transitions),
            subtitle: Text(_transitionsSummary(l)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(const TransitionsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.hearing_outlined),
            title: Text(l.volumeLimiter),
            subtitle: Text(limiterLabel(_settings.limiterDb, l)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(const LimiterScreen()),
          ),

          // ---------------------------------------------------------------
          SettingsSection(l.sectionBattery),
          ListTile(
            leading: const Icon(Icons.battery_saver_outlined),
            title: Text(l.closeBehavior),
            subtitle: Text(closeBehaviorLabel(_settings.closeBehavior, l)),
            onTap: _pickCloseBehavior,
          ),

          // ---------------------------------------------------------------
          SettingsSection(l.tabLibrary),
          SwitchListTile(
            value: _settings.keepHistory,
            onChanged: _setKeepHistory,
            secondary: const Icon(Icons.history),
            title: Text(l.listeningHistory),
            subtitle: Text(l.listeningHistoryDesc),
          ),
          if (advanced)
            ListTile(
              leading: const Icon(Icons.format_list_numbered),
              title: Text(l.historySize),
              subtitle: Text(l.songCount(_settings.historySize)),
              onTap: _pickHistorySize,
            ),
          ListTile(
            leading: const Icon(Icons.delete_sweep_outlined),
            title: Text(l.clearHistory),
            onTap: _clearHistory,
          ),
          ListTile(
            leading: const Icon(Icons.save_alt_rounded),
            title: Text(l.backupLibrary),
            subtitle: Text(l.backupLibraryDesc),
            onTap: () => backupLibrary(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.settings_backup_restore_rounded),
            title: Text(l.restoreLibrary),
            subtitle: Text(l.restoreLibraryDesc),
            onTap: () async {
              if (await restoreLibrary(context, ref) && mounted) setState(() {});
            },
          ),
          SettingsNote(l.backupNote, small: true),

          // ---------------------------------------------------------------
          SettingsSection(l.sectionStorage),
          FutureBuilder<int>(
            future: _cacheSize,
            builder: (context, snap) => ListTile(
              leading: const Icon(Icons.sd_storage_outlined),
              title: Text(l.audioCache),
              subtitle: Text(l.audioCacheUsage(
                snap.hasData ? formatBytes(snap.data!, l) : '…',
                formatMegabytes(_settings.audioCacheLimitMb, l),
              )),
              trailing: TextButton(
                onPressed: _clearAudioCache,
                child: Text(l.emptyAction),
              ),
            ),
          ),
          if (advanced)
            ListTile(
              leading: const Icon(Icons.data_usage),
              title: Text(l.maxCacheSize),
              subtitle: Text(
                  l.maxCacheSizeDesc(formatMegabytes(_settings.audioCacheLimitMb, l))),
              onTap: _pickCacheLimit,
            ),

          // ---------------------------------------------------------------
          if (UpdateService.isSupported) ...[
            SettingsSection(l.updatesTitle),
            ListTile(
              leading: const Icon(Icons.system_update_alt),
              title: Text(l.updatesTitle),
              subtitle: Text(updateChannelLabel(_settings.updateChannel, l)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(const UpdatesScreen()),
            ),
          ],

          // ---------------------------------------------------------------
          SettingsSection(l.sectionPrivacy),
          ListTile(
            leading: const Icon(Icons.shield_outlined),
            title: Text(l.yourData),
            subtitle: Text(l.yourDataDesc),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(const YourDataScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(l.security),
            subtitle: Text(_settings.privateScreen ? l.securityDescOn : l.securityDescOff),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(const SecurityScreen()),
          ),

          // ---------------------------------------------------------------
          SettingsSection(l.sectionGeneral),
          ListTile(
            leading: const Icon(Icons.tune_outlined),
            title: Text(l.settingsPresets),
            subtitle: Text(l.settingsPresetsDesc),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(const PresetsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(l.theme),
            subtitle: Text(themeKindLabel(ref.watch(themeConfigProvider).kind, l)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(const ThemeScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l.language),
            subtitle: Text(kLanguageNames[language]!),
            onTap: _pickLanguage,
          ),
          SwitchListTile(
            value: ref.watch(reduceMotionProvider),
            onChanged: (v) => ref.read(reduceMotionProvider.notifier).set(v),
            secondary: const Icon(Icons.animation),
            title: Text(l.reduceAnimations),
            subtitle: Text(l.reduceAnimationsDesc),
          ),
          SwitchListTile(
            value: advanced,
            onChanged: _setAdvanced,
            secondary: const Icon(Icons.tune),
            title: Text(l.advancedMode),
            subtitle: Text(l.advancedModeDesc),
          ),
          if (advanced)
            ListTile(
              leading: const Icon(Icons.restart_alt),
              title: Text(l.resetSettings),
              subtitle: Text(l.resetSettingsDesc),
              onTap: _resetSettings,
            ),

          const _Footer(),
        ],
      ),
    );
  }
}

/// App version and "By On55db", at the very bottom.
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 40, 16, 24),
      child: Column(
        children: [
          Text(
            '$kAppName $kAppVersion',
            style: theme.textTheme.titleSmall?.copyWith(color: context.muted(0.70)),
          ),
          const SizedBox(height: 4),
          Text(
            'By On55db',
            style: TextStyle(color: context.muted(0.38), fontSize: 12, letterSpacing: 0.4),
          ),
        ],
      ),
    );
  }
}
