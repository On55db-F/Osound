// =============================================================================
// AppSettings: the few user settings, stored on the device (Hive box
// "settings"). Nothing here is ever sent anywhere.
// =============================================================================

import 'package:hive_ce/hive.dart';

/// Where audio streams come from.
enum StreamServerMode {
  /// Public Invidious / Piped instances, picked from their official lists.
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

class AppSettings {
  AppSettings._(this._box);

  final Box<dynamic> _box;

  static const _modeKey = 'streamServerMode';
  static const _serverKey = 'streamServer';
  static const _instancesKey = 'publicInstances';
  static const _instancesAtKey = 'publicInstancesAt';
  static const _lastWorkingKey = 'lastWorkingInstance';
  static const _updateChannelKey = 'updateChannel';
  static const _skippedVersionKey = 'skippedUpdateVersion';
  static const _lastRunVersionKey = 'lastRunVersion';

  /// Call once at startup (after Hive.initFlutter()).
  static Future<AppSettings> open() async =>
      AppSettings._(await Hive.openBox<dynamic>('settings'));

  StreamServerMode get streamServerMode => StreamServerMode.values.firstWhere(
        (m) => m.name == _box.get(_modeKey),
        orElse: () => StreamServerMode.auto,
      );

  Future<void> setStreamServerMode(StreamServerMode mode) =>
      _box.put(_modeKey, mode.name);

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
}

/// Normalizes what the user typed into a server address: adds https:// if
/// missing and drops a trailing slash. Returns null if it is not a usable
/// http(s) address.
Uri? normalizeServerUrl(String input) {
  var text = input.trim();
  if (text.isEmpty) return null;
  if (!text.contains('://')) text = 'https://$text';
  while (text.endsWith('/')) {
    text = text.substring(0, text.length - 1);
  }
  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty) return null;
  if (uri.scheme != 'https' && uri.scheme != 'http') return null;
  return uri;
}
