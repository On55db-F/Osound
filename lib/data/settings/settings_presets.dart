// =============================================================================
// Settings presets: groups of settings applied in one tap.
//
//  - Ready-made: battery saver, performance, compatibility. They only set
//    what they are about and leave the rest (equalizer curve, limiter…) as
//    it is.
//  - Custom #1, #2, #3: a full copy of the user's playback, sound, battery
//    and display settings, saved from the current settings.
//  - Export / import as a JSON file (osound-presets.json): nothing is stored
//    on a server, so a file is how presets move to a new phone or get
//    shared with others.
//
// Since 1.9.1 a preset also holds infinite play, transitions and the theme
// (only the themes that come with Osound, never one with the user's photo).
//
// What a preset never contains: language, audio source / servers, history,
// privacy and security settings, update channel. Those are personal or
// sensitive, and a shared file must not change them.
//
// Hardening: an imported file is untrusted. It is size-limited, every value
// is checked against the fixed set of allowed values, unknown keys are
// ignored, and a file with nothing valid is refused.
// =============================================================================

import 'dart:convert';

import '../../audio/audio_quality.dart';
import '../../audio/fade_config.dart';
import '../../audio/sound_settings.dart';
import '../../core/theme_config.dart';
import 'app_settings.dart';

/// The settings a preset can hold. A null field means "leave as it is".
class PresetValues {
  const PresetValues({
    this.closeBehavior,
    this.audioQuality,
    this.normalization,
    this.equalizerEnabled,
    this.equalizerPreset,
    this.equalizerCustom,
    this.limiterDb,
    this.prefetchNext,
    this.audioCacheLimitMb,
    this.reduceMotion,
    this.infinitePlay,
    this.fades,
    this.theme,
  });

  final CloseBehavior? closeBehavior;
  final AudioQuality? audioQuality;
  final bool? normalization;
  final bool? equalizerEnabled;
  final EqPreset? equalizerPreset;
  final List<EqPoint>? equalizerCustom;
  final int? limiterDb;
  final bool? prefetchNext;
  final int? audioCacheLimitMb;
  final bool? reduceMotion;

  /// Infinite play and transitions (1.9.0).
  final bool? infinitePlay;
  final FadeConfig? fades;

  /// Theme (1.9.1). Only themes that come with Osound: a theme with the
  /// user's own photo is never put in a preset or a backup (the photo stays
  /// on the phone), so [theme] is null then.
  final ThemeConfig? theme;

  /// Full copy of the current settings.
  factory PresetValues.capture(AppSettings s, {required bool reduceMotion}) =>
      PresetValues(
        closeBehavior: s.closeBehavior,
        audioQuality: s.audioQuality,
        normalization: s.normalization,
        equalizerEnabled: s.equalizerEnabled,
        equalizerPreset: s.equalizerPreset,
        equalizerCustom: s.equalizerCustom,
        limiterDb: s.limiterDb,
        prefetchNext: s.prefetchNext,
        audioCacheLimitMb: s.audioCacheLimitMb,
        reduceMotion: reduceMotion,
        infinitePlay: s.infinitePlay,
        fades: s.fadeConfig,
        theme: shareableTheme(s.themeConfig),
      );

  bool get isEmpty => toJson().isEmpty;

  /// Saves every non-null value.
  Future<void> applyTo(AppSettings s) async {
    if (closeBehavior != null) await s.setCloseBehavior(closeBehavior!);
    if (audioQuality != null) await s.setAudioQuality(audioQuality!);
    if (normalization != null) await s.setNormalization(normalization!);
    if (equalizerEnabled != null) await s.setEqualizerEnabled(equalizerEnabled!);
    if (equalizerPreset != null) await s.setEqualizerPreset(equalizerPreset!);
    if (equalizerCustom != null) await s.setEqualizerCustom(equalizerCustom!);
    if (limiterDb != null) await s.setLimiterDb(limiterDb!);
    if (prefetchNext != null) await s.setPrefetchNext(prefetchNext!);
    if (audioCacheLimitMb != null) await s.setAudioCacheLimitMb(audioCacheLimitMb!);
    if (reduceMotion != null) await s.setReduceMotion(reduceMotion!);
    if (infinitePlay != null) await s.setInfinitePlay(infinitePlay!);
    if (fades != null) await s.setFadeConfig(fades!);
    if (theme != null) await s.setThemeConfig(theme!);
  }

  Map<String, Object> toJson() => {
        if (closeBehavior != null) 'closeBehavior': closeBehavior!.name,
        if (audioQuality != null) 'audioQuality': audioQuality!.name,
        'normalization': ?normalization,
        'equalizerEnabled': ?equalizerEnabled,
        if (equalizerPreset != null) 'equalizerPreset': equalizerPreset!.name,
        if (equalizerCustom != null) 'equalizerCustom': curveToJson(equalizerCustom!),
        'limiterDb': ?limiterDb,
        'prefetchNext': ?prefetchNext,
        'audioCacheLimitMb': ?audioCacheLimitMb,
        'reduceMotion': ?reduceMotion,
        'infinitePlay': ?infinitePlay,
        if (fades != null)
          'transitions': {
            'crossfade': fades!.crossfade,
            'crossfadeSeconds': fades!.crossfadeSeconds,
            'smoothControls': fades!.smoothControls,
            'controlFadeMs': fades!.controlFadeMs,
          },
        if (theme != null)
          'theme': {
            'kind': theme!.kind.name,
            'accent': colorToHex(theme!.accent),
            'background': colorToHex(theme!.background),
            'image': theme!.image,
            'blur': theme!.blur,
          },
      };

  /// Reads stored or imported values; anything invalid is dropped.
  factory PresetValues.fromJson(Object? raw) {
    if (raw is! Map) return const PresetValues();
    T? pick<T extends Enum>(String key, List<T> values) {
      final v = raw[key];
      for (final e in values) {
        if (e.name == v) return e;
      }
      return null;
    }

    bool? flag(String key) => raw[key] is bool ? raw[key] as bool : null;
    int? oneOf(String key, List<int> allowed) {
      final v = raw[key];
      return v is int && allowed.contains(v) ? v : null;
    }

    return PresetValues(
      closeBehavior: pick('closeBehavior', CloseBehavior.values),
      audioQuality: pick('audioQuality', AudioQuality.values),
      normalization: flag('normalization'),
      equalizerEnabled: flag('equalizerEnabled'),
      equalizerPreset: pick('equalizerPreset', EqPreset.values),
      equalizerCustom: sanitizeCurve(raw['equalizerCustom']),
      limiterDb: oneOf('limiterDb', limiterChoices),
      prefetchNext: flag('prefetchNext'),
      audioCacheLimitMb: oneOf('audioCacheLimitMb', AppSettings.audioCacheLimitChoices),
      reduceMotion: flag('reduceMotion'),
      infinitePlay: flag('infinitePlay'),
      fades: _fadesFromJson(raw['transitions']),
      theme: _themeFromJson(raw['theme']),
    );
  }
}

/// [theme] if it can go in a preset or a backup (null for a theme with the
/// user's own photo).
ThemeConfig? shareableTheme(ThemeConfig theme) {
  if (theme.image != ThemeConfig.customImage) return theme;
  if (theme.kind == ThemeKind.image) return null;
  // Another theme is in use: the photo is just not mentioned.
  return theme.copyWith(image: ThemeConfig.defaultImage);
}

/// "#RRGGBB".
String colorToHex(int argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

int? _hexToColor(Object? raw) {
  if (raw is! String || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(raw)) return null;
  return 0xFF000000 | int.parse(raw.substring(1), radix: 16);
}

FadeConfig? _fadesFromJson(Object? raw) {
  if (raw is! Map) return null;
  final seconds = raw['crossfadeSeconds'], ms = raw['controlFadeMs'];
  final crossfade = raw['crossfade'], smooth = raw['smoothControls'];
  if (crossfade is! bool || smooth is! bool) return null;
  if (seconds is! int || !FadeConfig.crossfadeChoices.contains(seconds)) return null;
  if (ms is! int || !FadeConfig.controlFadeChoices.contains(ms)) return null;
  return FadeConfig(
      crossfade: crossfade, crossfadeSeconds: seconds, smoothControls: smooth, controlFadeMs: ms);
}

ThemeConfig? _themeFromJson(Object? raw) {
  if (raw is! Map) return null;
  ThemeKind? kind;
  for (final k in ThemeKind.values) {
    if (k.name == raw['kind']) kind = k;
  }
  final accent = _hexToColor(raw['accent']);
  final background = _hexToColor(raw['background']);
  final image = raw['image'];
  final blur = raw['blur'];
  // Built-in pictures only: a file never points Osound at a photo.
  if (kind == null || accent == null || background == null || blur is! bool) return null;
  if (image is! String || !ThemeConfig.builtInImages.contains(image)) return null;
  return ThemeConfig(kind: kind, accent: accent, background: background, image: image, blur: blur);
}

/// Ready-made presets.
enum ReadyPreset { batterySaver, performance, compatibility }

PresetValues readyPresetValues(ReadyPreset preset) => switch (preset) {
      // Smaller downloads (less radio time), no audio effects so the CPU
      // can sleep, fewer animations, more songs replayed from disk.
      ReadyPreset.batterySaver => const PresetValues(
          closeBehavior: CloseBehavior.idle,
          audioQuality: AudioQuality.medium,
          equalizerEnabled: false,
          prefetchNext: true,
          audioCacheLimitMb: 1024,
          reduceMotion: true,
        ),
      // Best sound, next song always ready, biggest cache, app kept alive
      // in the background until its window is closed.
      ReadyPreset.performance => const PresetValues(
          closeBehavior: CloseBehavior.windowClosed,
          audioQuality: AudioQuality.max,
          prefetchNext: true,
          audioCacheLimitMb: 2048,
          reduceMotion: false,
        ),
      // For phones where playback has trouble: AAC 128 (plays everywhere,
      // hardware-decoded) and no audio effects attached to the player.
      ReadyPreset.compatibility => const PresetValues(
          closeBehavior: CloseBehavior.idle,
          audioQuality: AudioQuality.high,
          normalization: false,
          equalizerEnabled: false,
        ),
    };

/// One custom preset slot.
class CustomPreset {
  const CustomPreset({required this.name, required this.values});

  final String name;
  final PresetValues values;

  static const maxNameLength = 40;

  Map<String, Object> toJson() => {'name': name, 'settings': values.toJson()};

  static CustomPreset? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final values = PresetValues.fromJson(raw['settings']);
    if (values.isEmpty) return null;
    return CustomPreset(name: cleanName(raw['name']), values: values);
  }

  /// Single line, no control characters, bounded length ('' if unusable).
  static String cleanName(Object? raw) {
    if (raw is! String) return '';
    final text = raw.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ').trim();
    return text.length > maxNameLength ? text.substring(0, maxNameLength) : text;
  }
}

/// Number of custom slots.
const kCustomPresetSlots = 3;

/// The custom slots stored in [settings] (null = empty slot).
List<CustomPreset?> loadCustomPresets(AppSettings settings) {
  final raw = settings.customPresetsRaw;
  return [
    for (var i = 0; i < kCustomPresetSlots; i++)
      i < raw.length ? CustomPreset.fromJson(raw[i]) : null,
  ];
}

Future<void> saveCustomPresets(AppSettings settings, List<CustomPreset?> slots) =>
    settings.setCustomPresetsRaw([for (final p in slots) p?.toJson()]);

// -----------------------------------------------------------------------------
// File format
// -----------------------------------------------------------------------------

const kPresetsFileFormat = 'osound-presets';
const kPresetsFileVersion = 1;
const kPresetsFileName = 'osound-presets.json';

/// Bigger files are refused without being parsed.
const kMaxPresetsFileBytes = 64 * 1024;

/// The export file: every non-empty custom slot, with its number.
String encodePresetsFile(List<CustomPreset?> slots, {required String appVersion}) {
  const encoder = JsonEncoder.withIndent('  ');
  return encoder.convert({
    'format': kPresetsFileFormat,
    'version': kPresetsFileVersion,
    'app': 'Osound $appVersion',
    'presets': [
      for (var i = 0; i < slots.length; i++)
        if (slots[i] != null) {'slot': i + 1, ...slots[i]!.toJson()},
    ],
  });
}

/// Reads an imported file: slot number (1 to 3) → preset. Presets without
/// a valid slot take the free numbers in order. Null if the file isn't a
/// usable Osound presets file.
Map<int, CustomPreset>? decodePresetsFile(List<int> bytes) {
  if (bytes.isEmpty || bytes.length > kMaxPresetsFileBytes) return null;
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(bytes));
  } on FormatException {
    return null;
  }
  if (json is! Map || json['format'] != kPresetsFileFormat) return null;
  final version = json['version'];
  if (version is! int || version < 1 || version > kPresetsFileVersion) return null;
  final list = json['presets'];
  if (list is! List) return null;

  final result = <int, CustomPreset>{};
  final unnumbered = <CustomPreset>[];
  for (final item in list.take(kCustomPresetSlots * 2)) {
    final preset = CustomPreset.fromJson(item);
    if (preset == null) continue;
    final slot = item is Map ? item['slot'] : null;
    if (slot is int && slot >= 1 && slot <= kCustomPresetSlots && !result.containsKey(slot)) {
      result[slot] = preset;
    } else {
      unnumbered.add(preset);
    }
  }
  for (final preset in unnumbered) {
    final free = [for (var s = 1; s <= kCustomPresetSlots; s++) s]
        .where((s) => !result.containsKey(s));
    if (free.isEmpty) break;
    result[free.first] = preset;
  }
  return result.isEmpty ? null : result;
}
