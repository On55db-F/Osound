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

class AppSettings {
  AppSettings._(this._box);

  final Box<dynamic> _box;

  static const _modeKey = 'streamServerMode';
  static const _serverKey = 'streamServer';
  static const _instancesKey = 'publicInstances';
  static const _instancesAtKey = 'publicInstancesAt';
  static const _lastWorkingKey = 'lastWorkingInstance';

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
