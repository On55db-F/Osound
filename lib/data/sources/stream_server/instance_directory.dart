// =============================================================================
// InstanceDirectory: the up-to-date list of public Invidious instances,
// fetched from their official source instead of being hardcoded (instances
// come and go): https://api.invidious.io/instances.json (only HTTPS
// instances with their API open and not reported down).
// Piped was removed in 2.1.0: no public Piped instance could play anything.
// The list is kept on the device for 24 h (AppSettings).
// =============================================================================

import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/diagnostics.dart';
import '../../../core/http.dart';
import '../../settings/app_settings.dart';

class InstanceDirectory {
  InstanceDirectory(this._settings, {Dio? dio})
      : _dio = dio ??
            createSharedDio(BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 15),
              responseType: ResponseType.plain,
            ));

  final AppSettings _settings;
  final Dio _dio;

  static final invidiousList =
      Uri.parse('https://api.invidious.io/instances.json?sort_by=health');

  static const _maxAge = Duration(hours: 24);

  Future<List<String>>? _refreshing;

  /// Instances to try, the last one that worked first.
  Future<List<String>> instances({bool forceRefresh = false}) async {
    final cached = _settings.publicInstances;
    final fresh = cached.fetchedAt != null &&
        DateTime.now().difference(cached.fetchedAt!) < _maxAge;
    var urls = cached.urls;
    if (forceRefresh || urls.isEmpty) {
      final fetched = await _refresh();
      if (fetched.isNotEmpty) urls = fetched;
    } else if (!fresh) {
      // Old list: use it right away (playback doesn't wait for the download)
      // and refresh it in the background for next time.
      _refresh().ignore();
    }
    final last = _settings.lastWorkingInstance;
    if (last != null && urls.contains(last)) {
      urls = [last, ...urls.where((u) => u != last)];
    }
    return urls;
  }

  Future<List<String>> _refresh() =>
      _refreshing ??= _fetch().whenComplete(() => _refreshing = null);

  Future<List<String>> _fetch() async {
    final List<String> urls;
    try {
      urls = parseInvidiousInstances(await _get(invidiousList));
    } catch (e) {
      diag.error('Liste Invidious indisponible : $e');
      return const [];
    }
    diag.log('Instances publiques : ${urls.length} Invidious');
    if (urls.isNotEmpty) await _settings.setPublicInstances(urls);
    return urls;
  }

  Future<String> _get(Uri url) async {
    final response = await _dio.getUri<String>(url);
    return response.data ?? '';
  }

  /// Shared connection pool (core/http.dart): nothing to close.
  void close() {}
}

/// Parses api.invidious.io's instances.json: `[[name, {uri, type, api,
/// monitor: {down}}], …]`. Keeps HTTPS instances whose API is open and that
/// are not reported down, in the list's order (sorted by health).
List<String> parseInvidiousInstances(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! List) return const [];
  final urls = <String>[];
  for (final entry in decoded) {
    if (entry is! List || entry.length < 2 || entry[1] is! Map) continue;
    final info = entry[1] as Map;
    final monitor = info['monitor'];
    final down = monitor is Map && monitor['down'] == true;
    final uri = info['uri'];
    if (info['type'] == 'https' && info['api'] == true && !down && uri is String) {
      urls.add(uri.endsWith('/') ? uri.substring(0, uri.length - 1) : uri);
    }
  }
  return urls;
}
