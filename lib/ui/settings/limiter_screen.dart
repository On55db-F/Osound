// =============================================================================
// Settings > Sound > Volume limiter.
//
// A ceiling on Osound's own digital output (dBFS), and an honest note on
// what an app can and can't measure. The system's hearing protection
// (Android "sound dose", iOS Headphone Safety) works on its own; this screen
// points to it.
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../audio/sound_settings.dart';
import '../../core/desktop.dart';
import '../../core/system_sound.dart';
import '../../data/settings/app_settings.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../../providers/settings_apply.dart';
import 'settings_widgets.dart';
import 'sound_labels.dart';

class LimiterScreen extends ConsumerStatefulWidget {
  const LimiterScreen({super.key});

  @override
  ConsumerState<LimiterScreen> createState() => _LimiterScreenState();
}

class _LimiterScreenState extends ConsumerState<LimiterScreen> {
  late final AppSettings _settings = ref.read(appSettingsProvider);

  Future<void> _set(int db) async {
    await _settings.setLimiterDb(db);
    await applySoundSettings(ref);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final current = _settings.limiterDb;
    final ios = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    return Scaffold(
      appBar: AppBar(title: Text(l.volumeLimiter)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SettingsNote(l.limiterExplain),
          SettingsSection(l.limiterLevel),
          for (final db in limiterChoices)
            ChoiceTile(
              title: db == 0 ? l.limiterNone : l.limiterChoice(formatDb(db)),
              selected: db == current,
              onTap: () => _set(db),
            ),
          SettingsNote(l.limiterHonest, small: true),
          SettingsSection(l.hearingProtection),
          SettingsNote(isDesktop
              ? l.soundDoseDesktop
              : ios
                  ? l.soundDoseIos
                  : l.soundDoseAndroid),
          if (canOpenSoundSettings)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: TextButton.icon(
                  onPressed: openSoundSettings,
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l.openSoundSettings),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
