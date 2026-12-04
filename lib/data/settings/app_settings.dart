// =============================================================================
// AppSettings: the user settings, stored on the device (Hive box
// "settings"). Nothing here is ever sent anywhere.
//
// Hardening: every value is read defensively. An unknown, corrupted or
// out-of-range value (old version, damaged file) falls back to its default
// instead of reaching the player: a choice is always one of a fixed set
// (enums, [audioCacheLimitChoices], [historySizeChoices]).
// =============================================================================

import 'package:hive_ce/hive.dart';

import '../../audio/audio_quality.dart';
import '../../audio/fade_config.dart';
import '../../audio/sound_settings.dart';
import '../../core/theme_config.dart';

/// Where audio streams come from.
enum StreamServerMode {
  /// PipePipe (NewPipe extractor, Android) first; the public Invidious
  /// instances only once PipePipe failed twice for a track (default,
  /// recommended). Elsewhere than Android: the public Invidious instances.
  pipepipe,

  /// "Automatic classic" (secondary): public Invidious instances, picked
  /// from their official list.
  auto,

  /// One server chosen by the user (often self-hosted).
  manual,

  /// No server: YouTube directly (InnerTube) only.
  off,
}

/// Which new releases the built-in updater offers at startup.
enum UpdateChannel {
  /// Every newer release, small fixes included (default).
  all,

  /// Only when the second number changes or more (0.5.0, 1.0.0), not the
  /// small fixes (0.5.1).
  minor,

  /// Only when the first number changes (1.0.0, 2.0.0).
  major,

  /// No automatic check: the Settings button opens the GitHub releases page.
  manual,
}

/// What Osound does once it is out of sight (Settings > Battery).
enum CloseBehavior {
  /// In the background with nothing playing: stops after 5 minutes
  /// (default).
  idle,

  /// Stops completely when its window is closed (swiped away from the recent
  /// apps), even if music is playing.
  windowClosed,

  /// Stops as soon as it leaves the screen (home button, other app, screen
  /// off), music included.
  leaveScreen,
}

class AppSettings {
  AppSettings._(this._box);

  final Box<dynamic> _box;

  static const _modeKey = 'streamServerMode';
  static const _serverKey = 'streamServer';
  // New keys in 2.1.0: the old list mixed in Piped instances (removed).
  static const _instancesKey = 'publicInvidiousInstances';
  static const _instancesAtKey = 'publicInvidiousInstancesAt';
  static const _lastWorkingKey = 'lastWorkingInstance';
  static const _poTokenVisitorDataKey = 'poTokenVisitorData';
  static const _poTokenKey = 'poTokenValue';
  static const _updateChannelKey = 'updateChannel';
  static const _skippedVersionKey = 'skippedUpdateVersion';
  static const _lastRunVersionKey = 'lastRunVersion';
  static const _advancedModeKey = 'advancedMode';
  static const _audioCacheLimitKey = 'audioCacheLimitMb';
  static const _prefetchNextKey = 'prefetchNext';
  static const _keepHistoryKey = 'keepHistory';
  static const _historySizeKey = 'historySize';
  static const _rememberSessionKey = 'rememberYouTubeSession';
  static const _privateScreenKey = 'privateScreen';
  static const _reduceMotionKey = 'reduceMotion';
  static const _languageKey = 'language';
  static const _closeBehaviorKey = 'closeBehavior';
  static const _audioQualityKey = 'audioQuality';
  static const _normalizationKey = 'volumeNormalization';
  static const _eqEnabledKey = 'equalizerEnabled';
  static const _eqPresetKey = 'equalizerPreset';
  static const _eqCustomKey = 'equalizerCustom';
  static const _limiterKey = 'volumeLimiterDb';
  static const _customPresetsKey = 'customPresets';
  static const _infinitePlayKey = 'infinitePlay';
  static const _crossfadeKey = 'crossfade';
  static const _crossfadeSecondsKey = 'crossfadeSeconds';
  static const _smoothControlsKey = 'smoothControls';
  static const _controlFadeKey = 'controlFadeMs';
  static const _themeKindKey = 'themeKind';
  static const _themeAccentKey = 'themeAccent';
  static const _themeBackgroundKey = 'themeBackground';
  static const _themeImageKey = 'themeImage';
  static const _themeBlurKey = 'themeBlur';

  /// Keys reset by [resetPreferences]. The bookkeeping keys (public instance
  /// list, last run version…) are not user choices and are kept. The language
  /// is kept too: resetting it would bring back the first-launch screen.
  static const _preferenceKeys = [
    _modeKey,
    _serverKey,
    _poTokenVisitorDataKey,
    _poTokenKey,
    _updateChannelKey,
    _skippedVersionKey,
    _advancedModeKey,
    _reduceMotionKey,
    _audioCacheLimitKey,
    _prefetchNextKey,
    _keepHistoryKey,
    _historySizeKey,
    _rememberSessionKey,
    _privateScreenKey,
    _closeBehaviorKey,
    _audioQualityKey,
    _normalizationKey,
    _eqEnabledKey,
    _eqPresetKey,
    _eqCustomKey,
    _limiterKey,
    _infinitePlayKey,
    _crossfadeKey,
    _crossfadeSecondsKey,
    _smoothControlsKey,
    _controlFadeKey,
    _themeKindKey,
    _themeAccentKey,
    _themeBackgroundKey,
    _themeImageKey,
    _themeBlurKey,
  ];

  /// Allowed sizes of the on-disk audio cache, in MB. 512 MB ≈ 500 tracks.
  static const audioCacheLimitChoices = [128, 256, 512, 1024, 2048];
  static const defaultAudioCacheLimitMb = 512;

  /// Allowed lengths of the listening history.
  static const historySizeChoices = [25, 50, 100, 200];
  static const defaultHistorySize = 50;

  /// Call once at startup (after Hive.initFlutter()).
  static Future<AppSettings> open() async =>
      AppSettings._(await Hive.openBox<dynamic>('settings'));

  StreamServerMode get streamServerMode => StreamServerMode.values.firstWhere(
        (m) => m.name == _box.get(_modeKey),
        orElse: () => StreamServerMode.pipepipe,
      );

  Future<void> setStreamServerMode(StreamServerMode mode) =>
      _box.put(_modeKey, mode.name);

  /// Optional manual visitorData / poToken override for PipePipe.
  String? get poTokenVisitorData {
    final raw = _box.get(_poTokenVisitorDataKey) as String?;
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Future<void> setPoTokenVisitorData(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty)
        ? _box.delete(_poTokenVisitorDataKey)
        : _box.put(_poTokenVisitorDataKey, trimmed);
  }

  String? get poToken {
    final raw = _box.get(_poTokenKey) as String?;
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Future<void> setPoToken(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty)
        ? _box.delete(_poTokenKey)
        : _box.put(_poTokenKey, trimmed);
  }

  /// Address of the server typed by the user (manual mode).
  Uri? get streamServer {
    final raw = _box.get(_serverKey) as String?;
    return raw == null ? null : Uri.tryParse(raw);
  }

  Future<void> setStreamServer(Uri? url) => url == null
      ? _box.delete(_serverKey)
      : _box.put(_serverKey, url.toString());

  /// Last fetched list of public instances, with its date.
  ({List<String> urls, DateTime? fetchedAt}) get publicInstances {
    final urls = (_box.get(_instancesKey) as List?)?.cast<String>() ?? const [];
    final at = _box.get(_instancesAtKey) as int?;
    return (
      urls: urls,
      fetchedAt: at == null ? null : DateTime.fromMillisecondsSinceEpoch(at),
    );
  }

  Future<void> setPublicInstances(List<String> urls) => _box.putAll({
        _instancesKey: urls,
        _instancesAtKey: DateTime.now().millisecondsSinceEpoch,
      });

  /// Public instance that served the last stream: tried first next time.
  String? get lastWorkingInstance => _box.get(_lastWorkingKey) as String?;

  Future<void> setLastWorkingInstance(String? url) => url == null
      ? _box.delete(_lastWorkingKey)
      : _box.put(_lastWorkingKey, url);

  UpdateChannel get updateChannel => UpdateChannel.values.firstWhere(
        (c) => c.name == _box.get(_updateChannelKey),
        orElse: () => UpdateChannel.all,
      );

  Future<void> setUpdateChannel(UpdateChannel channel) =>
      _box.put(_updateChannelKey, channel.name);

  /// Release the user chose to ignore ("Ignorer cette version"): not offered
  /// again at startup. A later release is offered as usual.
  String? get skippedUpdateVersion => _box.get(_skippedVersionKey) as String?;

  Future<void> setSkippedUpdateVersion(String? version) => version == null
      ? _box.delete(_skippedVersionKey)
      : _box.put(_skippedVersionKey, version);

  /// App version of the previous launch, to notice that an update happened.
  String? get lastRunVersion => _box.get(_lastRunVersionKey) as String?;

  Future<void> setLastRunVersion(String version) =>
      _box.put(_lastRunVersionKey, version);

  // ---------------------------------------------------------------------------
  // Settings screen
  // ---------------------------------------------------------------------------

  bool _bool(String key, bool fallback) {
    final value = _box.get(key);
    return value is bool ? value : fallback;
  }

  int _choice(String key, List<int> allowed, int fallback) {
    final value = _box.get(key);
    return value is int && allowed.contains(value) ? value : fallback;
  }

  /// Shows every setting instead of the essentials only.
  bool get advancedMode => _bool(_advancedModeKey, false);

  Future<void> setAdvancedMode(bool value) => _box.put(_advancedModeKey, value);

  /// Size limit of the on-disk audio cache, in MB.
  int get audioCacheLimitMb => _choice(
      _audioCacheLimitKey, audioCacheLimitChoices, defaultAudioCacheLimitMb);

  Future<void> setAudioCacheLimitMb(int mb) {
    if (!audioCacheLimitChoices.contains(mb)) {
      throw ArgumentError.value(mb, 'mb', 'not an allowed cache size');
    }
    return _box.put(_audioCacheLimitKey, mb);
  }

  /// Download the start of the next track ahead of time (instant start, in
  /// the same network burst as the current track).
  bool get prefetchNext => _bool(_prefetchNextKey, true);

  Future<void> setPrefetchNext(bool value) => _box.put(_prefetchNextKey, value);

  /// Record played tracks in the history (home screen "Recently played").
  bool get keepHistory => _bool(_keepHistoryKey, true);

  Future<void> setKeepHistory(bool value) => _box.put(_keepHistoryKey, value);

  /// Number of tracks kept in the history.
  int get historySize =>
      _choice(_historySizeKey, historySizeChoices, defaultHistorySize);

  Future<void> setHistorySize(int size) {
    if (!historySizeChoices.contains(size)) {
      throw ArgumentError.value(size, 'size', 'not an allowed history size');
    }
    return _box.put(_historySizeKey, size);
  }

  /// Keep the YouTube visitor session (visitorData) across launches. Off: a
  /// new one is requested at each launch (a bit slower first search).
  bool get rememberYouTubeSession => _bool(_rememberSessionKey, true);

  Future<void> setRememberYouTubeSession(bool value) =>
      _box.put(_rememberSessionKey, value);

  /// Hide the app's content in the recent apps screen and block screenshots
  /// (Android FLAG_SECURE).
  bool get privateScreen => _bool(_privateScreenKey, false);

  Future<void> setPrivateScreen(bool value) => _box.put(_privateScreenKey, value);

  /// Interface animations reduced to the minimum (instant changes). The
  /// system "remove animations" setting has the same effect.
  bool get reduceMotion => _bool(_reduceMotionKey, false);

  Future<void> setReduceMotion(bool value) => _box.put(_reduceMotionKey, value);

  /// App language ('en', 'fr', 'es', 'de'), or null until the user picked
  /// one on the first-launch screen. Any other stored value reads as null.
  String? get language {
    final value = _box.get(_languageKey);
    return value is String && supportedLanguages.contains(value) ? value : null;
  }

  Future<void> setLanguage(String code) {
    if (!supportedLanguages.contains(code)) {
      throw ArgumentError.value(code, 'code', 'not a supported language');
    }
    return _box.put(_languageKey, code);
  }

  // ---------------------------------------------------------------------------
  // Battery and sound (1.0.0)
  // ---------------------------------------------------------------------------

  T _enum<T extends Enum>(String key, List<T> values, T fallback) {
    final value = _box.get(key);
    return values.firstWhere((v) => v.name == value, orElse: () => fallback);
  }

  CloseBehavior get closeBehavior =>
      _enum(_closeBehaviorKey, CloseBehavior.values, CloseBehavior.idle);

  Future<void> setCloseBehavior(CloseBehavior value) =>
      _box.put(_closeBehaviorKey, value.name);

  AudioQuality get audioQuality =>
      _enum(_audioQualityKey, AudioQuality.values, AudioQuality.high);

  Future<void> setAudioQuality(AudioQuality value) =>
      _box.put(_audioQualityKey, value.name);

  /// Same loudness for every track (on by default).
  bool get normalization => _bool(_normalizationKey, true);

  Future<void> setNormalization(bool value) => _box.put(_normalizationKey, value);

  bool get equalizerEnabled => _bool(_eqEnabledKey, false);

  Future<void> setEqualizerEnabled(bool value) => _box.put(_eqEnabledKey, value);

  EqPreset get equalizerPreset =>
      _enum(_eqPresetKey, EqPreset.values, EqPreset.flat);

  Future<void> setEqualizerPreset(EqPreset value) =>
      _box.put(_eqPresetKey, value.name);

  /// The user's own equalizer curve (preset "Custom").
  List<EqPoint> get equalizerCustom => sanitizeCurve(_box.get(_eqCustomKey)) ?? const [];

  Future<void> setEqualizerCustom(List<EqPoint> curve) =>
      _box.put(_eqCustomKey, curveToJson(curve));

  /// Output ceiling in dBFS, 0 = no limiter.
  int get limiterDb => _choice(_limiterKey, limiterChoices, 0);

  Future<void> setLimiterDb(int db) {
    if (!limiterChoices.contains(db)) {
      throw ArgumentError.value(db, 'db', 'not an allowed limiter level');
    }
    return _box.put(_limiterKey, db);
  }

  /// Everything the player needs to shape the sound.
  SoundConfig get soundConfig => SoundConfig(
        normalization: normalization,
        eqEnabled: equalizerEnabled,
        eqPreset: equalizerPreset,
        eqCustom: equalizerCustom,
        limiterDb: limiterDb,
      );

  // ---------------------------------------------------------------------------
  // Playback and transitions (1.9.0)
  // ---------------------------------------------------------------------------

  /// When the queue ends, keep going with similar songs (on by default).
  bool get infinitePlay => _bool(_infinitePlayKey, true);

  Future<void> setInfinitePlay(bool value) => _box.put(_infinitePlayKey, value);

  FadeConfig get fadeConfig => FadeConfig(
        crossfade: _bool(_crossfadeKey, true),
        crossfadeSeconds: _choice(_crossfadeSecondsKey, FadeConfig.crossfadeChoices,
            FadeConfig.defaultCrossfadeSeconds),
        smoothControls: _bool(_smoothControlsKey, true),
        controlFadeMs: _choice(
            _controlFadeKey, FadeConfig.controlFadeChoices, FadeConfig.defaultControlFadeMs),
      );

  Future<void> setFadeConfig(FadeConfig value) {
    if (!FadeConfig.crossfadeChoices.contains(value.crossfadeSeconds) ||
        !FadeConfig.controlFadeChoices.contains(value.controlFadeMs)) {
      throw ArgumentError.value(value, 'value', 'not an allowed fade length');
    }
    return _box.putAll({
      _crossfadeKey: value.crossfade,
      _crossfadeSecondsKey: value.crossfadeSeconds,
      _smoothControlsKey: value.smoothControls,
      _controlFadeKey: value.controlFadeMs,
    });
  }

  // ---------------------------------------------------------------------------
  // Theme (1.9.0)
  // ---------------------------------------------------------------------------

  ThemeConfig get themeConfig {
    int color(String key, int fallback) {
      final value = _box.get(key);
      return value is int ? (value | 0xFF000000) : fallback;
    }

    final image = _box.get(_themeImageKey);
    return ThemeConfig(
      kind: _enum(_themeKindKey, ThemeKind.values, ThemeKind.classic),
      accent: color(_themeAccentKey, ThemeConfig.defaultAccent),
      background: color(_themeBackgroundKey, ThemeConfig.defaultBackground),
      image: image is String && ThemeConfig.isValidImage(image)
          ? image
          : ThemeConfig.defaultImage,
      blur: _bool(_themeBlurKey, true),
    );
  }

  Future<void> setThemeConfig(ThemeConfig value) {
    if (!ThemeConfig.isValidImage(value.image)) {
      throw ArgumentError.value(value.image, 'image', 'not a theme picture');
    }
    return _box.putAll({
      _themeKindKey: value.kind.name,
      _themeAccentKey: value.accent,
      _themeBackgroundKey: value.background,
      _themeImageKey: value.image,
      _themeBlurKey: value.blur,
    });
  }

  /// The three custom presets, as stored (validated by SettingsPresets).
  /// Kept by [resetPreferences]: they are the user's saved work.
  List<Object?> get customPresetsRaw {
    final raw = _box.get(_customPresetsKey);
    return raw is List ? raw : const [];
  }

  Future<void> setCustomPresetsRaw(List<Object?> value) =>
      _box.put(_customPresetsKey, value);

  /// Languages Osound is translated into (lib/l10n).
  static const supportedLanguages = ['en', 'fr', 'es', 'de'];

  /// Puts every user choice back to its default.
  Future<void> resetPreferences() => _box.deleteAll(_preferenceKeys);
}

/// Normalizes what the user typed into a server address: adds https:// if
/// missing and drops a trailing slash. Returns null if it is not a usable
/// address.
///
/// Hardening: HTTPS only, except for a server on the local network (a
/// self-hosted instance at home: 192.168.x.x, 10.x.x.x, 172.16-31.x.x,
/// localhost, *.local), where plain HTTP never crosses the Internet. No
/// credentials in the address (they would end up in logs), no query or
/// fragment, no whitespace, bounded length.
Uri? normalizeServerUrl(String input) {
  var text = input.trim();
  if (text.isEmpty || text.length > 512) return null;
  if (text.contains(RegExp(r'\s'))) return null;
  if (!text.contains('://')) text = 'https://$text';
  while (text.endsWith('/')) {
    text = text.substring(0, text.length - 1);
  }
  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty) return null;
  if (uri.scheme != 'https' && !(uri.scheme == 'http' && isLocalHost(uri.host))) {
    return null;
  }
  if (uri.userInfo.isNotEmpty || uri.hasQuery || uri.hasFragment) return null;
  return uri;
}

/// True for an address that can only be on the user's own network.
bool isLocalHost(String host) {
  final h = host.toLowerCase();
  if (h == 'localhost' || h.endsWith('.local') || h.endsWith('.lan')) return true;
  final parts = h.split('.');
  if (parts.length != 4) return false;
  final n = parts.map(int.tryParse).toList();
  if (n.any((v) => v == null || v < 0 || v > 255)) return false;
  final a = n[0]!, b = n[1]!;
  return a == 10 ||
      a == 127 ||
      (a == 192 && b == 168) ||
      (a == 172 && b >= 16 && b <= 31);
}
