// =============================================================================
// Display names of the 1.0.0 sound and battery choices.
// =============================================================================

import '../../audio/audio_quality.dart';
import '../../audio/sound_settings.dart';
import '../../core/desktop.dart';
import '../../data/settings/app_settings.dart';
import '../../l10n/l10n.dart';

String audioQualityLabel(AudioQuality q, AppLocalizations l) => switch (q) {
      AudioQuality.auto => l.qualityAuto,
      AudioQuality.max => l.qualityMax,
      AudioQuality.high => l.qualityHigh,
      AudioQuality.medium => l.qualityMedium,
      AudioQuality.low => l.qualityLow,
    };

String audioQualityDesc(AudioQuality q, AppLocalizations l) => switch (q) {
      AudioQuality.auto => l.qualityAutoDesc,
      AudioQuality.max => l.qualityMaxDesc,
      AudioQuality.high => l.qualityHighDesc,
      AudioQuality.medium => l.qualityMediumDesc,
      AudioQuality.low => l.qualityLowDesc,
    };

String eqPresetLabel(EqPreset p, AppLocalizations l) => switch (p) {
      EqPreset.flat => l.eqPresetFlat,
      EqPreset.bassBoost => l.eqPresetBassBoost,
      EqPreset.trebleBoost => l.eqPresetTrebleBoost,
      EqPreset.vocal => l.eqPresetVocal,
      EqPreset.rock => l.eqPresetRock,
      EqPreset.pop => l.eqPresetPop,
      EqPreset.electronic => l.eqPresetElectronic,
      EqPreset.classical => l.eqPresetClassical,
      EqPreset.acoustic => l.eqPresetAcoustic,
      EqPreset.custom => l.eqPresetCustom,
    };

String closeBehaviorLabel(CloseBehavior b, AppLocalizations l) => switch (b) {
      CloseBehavior.idle => l.closeIdle,
      CloseBehavior.windowClosed => l.closeWindow,
      CloseBehavior.leaveScreen => l.closeLeave,
    };

String closeBehaviorDesc(CloseBehavior b, AppLocalizations l) => isDesktop
    ? switch (b) {
        CloseBehavior.idle => l.closeIdleDescDesktop,
        CloseBehavior.windowClosed => l.closeWindowDescDesktop,
        CloseBehavior.leaveScreen => l.closeLeaveDescDesktop,
      }
    : switch (b) {
        CloseBehavior.idle => l.closeIdleDesc,
        CloseBehavior.windowClosed => l.closeWindowDesc,
        CloseBehavior.leaveScreen => l.closeLeaveDesc,
      };

/// "−6" (with a real minus sign), "0".
String formatDb(num db) => db < 0 ? '−${-db}' : '$db';

String limiterLabel(int db, AppLocalizations l) =>
    db == 0 ? l.limiterOff : l.limiterValue(formatDb(db));
