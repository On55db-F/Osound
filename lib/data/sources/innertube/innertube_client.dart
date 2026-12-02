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

import '../../../core/errors.dart';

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
  InnerTubeClient({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;

  /// "visitorData" returned by YouTube: sending it back in the following
  /// requests greatly reduces anti-bot blocking. Kept in memory only
  /// (never persisted, never sent anywhere else).
  String? visitorData;

  static const _maxRetries = 2;

  static Dio _createDio() => Dio(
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
  Future<({int? status, int? totalLength})> probe(Uri url,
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
      // Only the headers are needed: close the stream right away.
      await response.data?.stream.listen((_) {}).cancel();
      // "Content-Range: bytes 0-1/3456789" -> 3456789
      final contentRange = response.headers.value('content-range');
      final total = contentRange == null
          ? null
          : int.tryParse(contentRange.split('/').last.trim());
      return (status: response.statusCode, totalLength: total);
    } on DioException catch (e) {
      debugPrint('[InnerTube] probe failed: ${e.type} ${e.message}');
      return (status: null, totalLength: null);
    }
  }

  void close() => _dio.close(force: true);
}
