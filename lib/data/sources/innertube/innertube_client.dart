// =============================================================================
// Low-level HTTP client for the InnerTube API (YouTube's internal API).
//
// Responsibilities:
//  - build the client "context" InnerTube expects;
//  - send JSON POST requests with short timeouts;
//  - automatically retry transient errors (network, 429, 5xx) with a short
//    exponential backoff;
//  - turn any Dio error into a typed SourceException;
//  - parse the JSON IN AN ISOLATE (responses are 300 KB to 1 MB) so the UI
//    never drops a frame.
//
// ⚠️ The client versions below are values known to work in late
// 2025 / 2026. YouTube invalidates them regularly: they are the first
// things to update if playback breaks.
// =============================================================================

import 'dart:async';
import 'dart:isolate';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import '../../../core/diagnostics.dart';
import '../../../core/http.dart';
import '../../../core/errors.dart';
import 'innertube_parser.dart';

/// Description of an InnerTube client (identity presented to YouTube).
class InnerTubeClientProfile {
  const InnerTubeClientProfile({
    required this.baseUrl,
    required this.context,
    required this.userAgent,
    this.apiKey,
  });

  final String baseUrl;
  final Map<String, dynamic> context;
  final String userAgent;
  final String? apiKey;

  String get clientName => (context['client'] as Map)['clientName'] as String;

  /// YouTube Music web: used for search and radios
  /// (clean results: songs, artists, albums).
  /// ASSUMPTION: clientVersion needs refreshing from time to time.
  static const webRemix = InnerTubeClientProfile(
    baseUrl: 'https://music.youtube.com/youtubei/v1',
    userAgent:
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
    context: {
      'client': {
        'clientName': 'WEB_REMIX',
        'clientVersion': '1.20251119.03.00',
        'hl': 'fr',
        'gl': 'FR',
      },
    },
  );

  /// "Android VR" client (Quest): returns direct audio URLs, with no
  /// signature to decipher. Same values as youtube_explode_dart 3.1.0.
  static const androidVr = InnerTubeClientProfile(
    baseUrl: 'https://www.youtube.com/youtubei/v1',
    userAgent:
        'com.google.android.apps.youtube.vr.oculus/1.56.21 (Linux; U; Android 12; en_US; Quest 3; Build/SQ3A.220605.009.A1; Cronet/132.0.6808.3)',
    context: {
      'client': {
        'clientName': 'ANDROID_VR',
        'clientVersion': '1.56.21',
        'deviceModel': 'Quest 3',
        'osName': 'Android',
        'osVersion': '12',
        'androidSdkVersion': 32,
        'hl': 'en',
        'gl': 'US',
        'timeZone': 'UTC',
        'utcOffsetMinutes': 0,
      },
    },
  );

  /// iOS client: second attempt if Android VR is refused.
  static const ios = InnerTubeClientProfile(
    baseUrl: 'https://www.youtube.com/youtubei/v1',
    userAgent:
        'com.google.ios.youtube/20.10.4 (iPhone16,2; U; CPU iOS 18_3_2 like Mac OS X;)',
    context: {
      'client': {
        'clientName': 'IOS',
        'clientVersion': '20.10.4',
        'deviceMake': 'Apple',
        'deviceModel': 'iPhone16,2',
        'osName': 'IOS',
        'osVersion': '18.3.2.22D82',
        'hl': 'en',
        'gl': 'US',
        'timeZone': 'UTC',
        'utcOffsetMinutes': 0,
      },
    },
  );
}

class InnerTubeClient {
  InnerTubeClient({Dio? dio, this.persistSession = true})
      : _dio = dio ?? _createDio() {
    _dio.interceptors.add(_CookieInterceptor());
  }

  final Dio _dio;

  /// Store the visitor session on the device (false in tests, or when the
  /// user turned it off in Settings).
  bool persistSession;

  /// "visitorData": the visitor identifier YouTube gives to every client on
  /// its first request. Sending it back in the following requests (in
  /// `context.client.visitorData` and the `X-Goog-Visitor-Id` header) keeps
  /// a consistent session, like the official apps do. It is stored on the
  /// device only (Hive box "session") and is never sent anywhere else.
  String? visitorData;

  /// A visitor session is renewed after this age.
  static const _visitorMaxAge = Duration(days: 7);
  static const _sessionBox = 'session';

  Future<String?>? _visitorLoading;

  /// Makes sure a visitorData is available before a /player request:
  /// reuses the stored one if it is recent enough, otherwise asks YouTube
  /// for a new one (`visitor_id` endpoint). Never throws: without
  /// visitorData the request is simply sent as before.
  Future<String?> ensureVisitorData() {
    if (visitorData != null) return Future.value(visitorData);
    return _visitorLoading ??= _loadVisitorData().whenComplete(() {
      _visitorLoading = null;
    });
  }

  Future<String?> _loadVisitorData() async {
    final stored = await _readStoredVisitor();
    if (stored != null) {
      diag.log('Session YouTube réutilisée (visitorData enregistré)');
      return visitorData = stored;
    }
    try {
      final fresh = await post(
        client: InnerTubeClientProfile.androidVr,
        endpoint: 'visitor_id',
        body: const {},
        parser: parseVisitorData,
        maxRetries: 1,
      );
      if (fresh == null) {
        diag.error('Session YouTube : aucun visitorData reçu');
        return null;
      }
      diag.log('Nouvelle session YouTube obtenue (visitorData)');
      await _storeVisitor(fresh);
      return visitorData = fresh;
    } catch (e) {
      diag.error('Session YouTube indisponible : $e');
      return null;
    }
  }

  /// Keeps a visitorData seen in a response, if none is set yet.
  void adoptVisitorData(String? value) {
    if (value == null || value.isEmpty || visitorData != null) return;
    visitorData = value;
    _storeVisitor(value);
  }

  /// Forgets the visitor session: in memory, cookies, and on the device.
  /// The next request starts a fresh one.
  Future<void> forgetSession() async {
    visitorData = null;
    _CookieInterceptor._jar.clear();
    await clearStoredSession();
  }

  /// Deletes the visitor session stored on the device.
  static Future<void> clearStoredSession() async {
    try {
      final box = await Hive.openBox<dynamic>(_sessionBox);
      await box.clear();
    } catch (_) {}
  }

  /// True if a visitor session is stored on the device.
  static Future<bool> hasStoredSession() async {
    try {
      final box = await Hive.openBox<dynamic>(_sessionBox);
      return box.get('visitorData') != null;
    } catch (_) {
      return false;
    }
  }

  Future<String?> _readStoredVisitor() async {
    if (!persistSession) return null;
    try {
      final box = await Hive.openBox<dynamic>(_sessionBox);
      final value = box.get('visitorData') as String?;
      final at = box.get('visitorDataAt') as int?;
      if (value == null || at == null) return null;
      final age = DateTime.now()
          .difference(DateTime.fromMillisecondsSinceEpoch(at));
      return age < _visitorMaxAge ? value : null;
    } catch (_) {
      // Hive not initialized (tests) or unreadable box: start fresh.
      return null;
    }
  }

  Future<void> _storeVisitor(String value) async {
    if (!persistSession) return;
    try {
      final box = await Hive.openBox<dynamic>(_sessionBox);
      await box.putAll({
        'visitorData': value,
        'visitorDataAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (_) {}
  }

  static const _maxRetries = 2;

  static Dio _createDio() => createSharedDio(
        BaseOptions(
          // Short timeouts: better to fail fast and retry than to keep the
          // phone's radio on for a stuck request.
          connectTimeout: const Duration(seconds: 8),
          sendTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 12),
          // Fetch the raw text: JSON decoding happens in an isolate along
          // with parsing (see [post]).
          responseType: ResponseType.plain,
          contentType: Headers.jsonContentType,
          headers: {'Accept-Encoding': 'gzip'},
        ),
      );

  /// Sends `POST {baseUrl}/{endpoint}` and parses the response with [parser]
  /// in an isolate. [parser] MUST be a top-level or static function.
  Future<T> post<T>({
    required InnerTubeClientProfile client,
    required String endpoint,
    required Map<String, dynamic> body,
    required T Function(String body) parser,
    CancelToken? cancelToken,
    int maxRetries = _maxRetries,
    Duration? receiveTimeout,
  }) async {
    final url = StringBuffer('${client.baseUrl}/$endpoint?prettyPrint=false');
    if (client.apiKey != null) url.write('&key=${client.apiKey}');

    final context = {
      ...client.context,
      'client': {
        ...(client.context['client'] as Map<String, dynamic>),
        if (visitorData != null) 'visitorData': visitorData,
      },
    };

    final raw = await _withRetry(maxRetries, () => _dio.post<String>(
          url.toString(),
          data: {'context': context, ...body},
          cancelToken: cancelToken,
          options: Options(receiveTimeout: receiveTimeout, headers: {
            'User-Agent': client.userAgent,
            'X-Goog-Visitor-Id': ?visitorData,
            if (client.baseUrl.contains('music.youtube.com')) ...{
              'Origin': 'https://music.youtube.com',
              'Referer': 'https://music.youtube.com/',
            },
          }),
        ));

    final text = raw.data;
    if (text == null || text.isEmpty) {
      throw const ParseException('Empty response');
    }

    // Parsing off the UI thread. Isolate.run only copies the result
    // (a small list of Tracks) back to the main isolate.
    try {
      return await _parseInIsolate(text, parser);
    } on SourceException {
      rethrow;
    } catch (e) {
      throw ParseException('Failed to parse $endpoint', e);
    }
  }

  /// Deliberately static: a closure created in [post] would capture the
  /// whole method context (Dio, CancelToken…), which can't be sent between
  /// isolates. Here only [text] and [parser] are captured.
  static Future<T> _parseInIsolate<T>(String text, T Function(String) parser) =>
      Isolate.run(() => parser(text));

  /// Retries transient errors: 2 more attempts, backoff 400 ms then
  /// 800 ms (+ a bit of jitter to avoid bursts).
  Future<Response<String>> _withRetry(
      int maxRetries, Future<Response<String>> Function() request) async {
    var attempt = 0;
    while (true) {
      try {
        return await request();
      } on DioException catch (e) {
        final mapped = _mapDioError(e);
        final retryable = mapped is NetworkException ||
            (mapped is ServerException &&
                (mapped.statusCode == 429 || (mapped.statusCode ?? 0) >= 500));
        if (!retryable ||
            attempt >= maxRetries ||
            e.type == DioExceptionType.cancel) {
          throw mapped;
        }
        attempt++;
        final delay = 400 * pow(2, attempt - 1).toInt() + Random().nextInt(150);
        debugPrint('[InnerTube] attempt $attempt after error: $mapped');
        await Future<void>.delayed(Duration(milliseconds: delay));
      }
    }
  }

  static SourceException _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return NetworkException(e.message ?? e.type.name, e);
      case DioExceptionType.badResponse:
        return ServerException('HTTP ${e.response?.statusCode}',
            statusCode: e.response?.statusCode, cause: e);
      case DioExceptionType.cancel:
        return NetworkException('Request cancelled', e);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        // "unknown" covers SocketException / HandshakeException.
        return NetworkException(e.message ?? 'Network error', e);
      default:
        // Types added by future Dio versions (transformTimeout…).
        return NetworkException(e.message ?? e.type.name, e);
    }
  }

  /// Checks that a stream URL is actually playable by downloading only
  /// 2 bytes (Range header). YouTube often returns a "valid" URL in /player
  /// that then answers 403 to the player (missing PoToken, client
  /// refused…): without this test, the player stays stuck loading.
  /// Returns the HTTP status (null if the network failed) and the total
  /// file size read from Content-Range (null if missing).
  Future<({int? status, int? totalLength, String? contentType})> probe(Uri url,
      {Map<String, String> headers = const {}, String range = 'bytes=0-1'}) async {
    try {
      final response = await _dio.getUri<ResponseBody>(
        url,
        options: Options(
          headers: {...headers, 'Range': range},
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 6),
          followRedirects: true,
          // We want to read the status ourselves, no Dio exception on 4xx.
          validateStatus: (_) => true,
        ),
      );
      final body = response.data?.stream;
      if (body != null) {
        if (response.statusCode == 206) {
          // Read the 2 bytes to the end (instead of cancelling) so the
          // connection goes back to the shared pool and the audio download
          // reuses it.
          await body.drain<void>();
        } else {
          // A server that ignores Range sends the whole file (or a page)
          // with a 200: read a little, then hang up instead of downloading
          // megabytes just to check the address.
          var read = 0;
          await for (final chunk in body) {
            read += chunk.length;
            if (read >= 64 * 1024) break;
          }
        }
      }
      // "Content-Range: bytes 0-1/3456789" -> 3456789
      final contentRange = response.headers.value('content-range');
      final total = contentRange == null
          ? (response.statusCode == 200
              ? int.tryParse(response.headers.value('content-length') ?? '')
              : null)
          : int.tryParse(contentRange.split('/').last.trim());
      return (
        status: response.statusCode,
        totalLength: total,
        contentType: response.headers.value('content-type'),
      );
    } on DioException catch (e) {
      debugPrint('[InnerTube] probe failed: ${e.type} ${e.message}');
      return (status: null, totalLength: null, contentType: null);
    }
  }

  /// The connection pool is shared with the rest of the app (core/http.dart):
  /// nothing to close here.
  void close() {}
}

/// Minimal in-memory cookie jar for YouTube's API hosts: keeps the cookies
/// YouTube sets (visitor cookies such as VISITOR_INFO1_LIVE) and sends them
/// back on the next requests, like a browser or the official apps would.
/// Never written to disk, never sent to other hosts.
class _CookieInterceptor extends Interceptor {
  static final _jar = <String, String>{};

  static bool _isYouTube(Uri uri) =>
      uri.host == 'youtube.com' || uri.host.endsWith('.youtube.com');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_jar.isNotEmpty && _isYouTube(options.uri)) {
      options.headers['Cookie'] =
          _jar.entries.map((e) => '${e.key}=${e.value}').join('; ');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (_isYouTube(response.requestOptions.uri)) {
      for (final header in response.headers['set-cookie'] ?? const <String>[]) {
        final pair = header.split(';').first;
        final eq = pair.indexOf('=');
        if (eq <= 0) continue;
        final name = pair.substring(0, eq).trim();
        final value = pair.substring(eq + 1).trim();
        if (value.isEmpty) {
          _jar.remove(name);
        } else {
          _jar[name] = value;
        }
      }
    }
    handler.next(response);
  }
}
