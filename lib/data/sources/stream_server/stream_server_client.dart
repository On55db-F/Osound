// =============================================================================
// StreamServerClient: gets audio streams from a server the USER chooses in
// the settings: an Invidious instance (open-source YouTube front-end with a
// public API), self-hosted or public. Piped was removed in 2.1.0: no public
// Piped instance could play anything any more.
//
// InnerTube is still used for search, radios, artwork and metadata. Only
// the audio stream comes from this server, which deals with YouTube on its
// own side. Osound is just a client of its public API:
//  - Invidious: GET /api/v1/videos/{id}?local=true  (audio proxied by the
//    instance).
// =============================================================================

import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../audio/audio_quality.dart';
import '../../../core/errors.dart';
import '../../../core/http.dart';
import '../music_source.dart';

class StreamServerClient {
  StreamServerClient({Dio? dio})
      : _dio = dio ??
            createSharedDio(BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 15),
              responseType: ResponseType.plain,
            ));

  final Dio _dio;

  /// Resolves the audio stream of [videoId] on the server [base].
  /// [choice]: which audio format to pick (Settings > Audio quality).
  Future<ResolvedStream> resolve(Uri base, String videoId,
      {FormatChoice choice = kDefaultFormatChoice}) async {
    final json = await _getJson(base.replace(
      path: '${base.path}/api/v1/videos/$videoId',
      queryParameters: {'local': 'true', 'fields': 'adaptiveFormats,error'},
    ));
    return parseInvidiousAudio(json, base, choice: choice);
  }

  /// Checks [base] and returns a short description for the settings screen,
  /// such as "Invidious 2.2025.x". Throws a SourceException otherwise.
  Future<String> identify(Uri base) async {
    try {
      final stats = await _getJson(base.replace(path: '${base.path}/api/v1/stats'));
      final software = stats['software'];
      if (software is Map && software['name'] != null) {
        return '${software['name']} ${software['version'] ?? ''}'.trim();
      }
    } on SourceException {
      // Not Invidious.
    }
    throw const ServerException("ce n'est pas un serveur Invidious");
  }

  Future<Map<String, dynamic>> _getJson(Uri url) async {
    try {
      final response = await _dio.getUri<String>(url);
      final decoded = jsonDecode(response.data ?? '');
      if (decoded is Map<String, dynamic>) return decoded;
      throw const ServerException('réponse inattendue du serveur');
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == null && e.type != DioExceptionType.badResponse) {
        throw NetworkException('serveur de lecture injoignable', e);
      }
      // The instance itself is blocked by YouTube (bot check on its side):
      // it will fail the same way for every song for a while.
      if (isBotBlockedBody('${e.response?.data ?? ''}')) {
        throw ServerException(
            'serveur de lecture : $kBlockedByYouTube (HTTP $status)',
            statusCode: status,
            cause: e);
      }
      throw ServerException('serveur de lecture : HTTP $status',
          statusCode: status, cause: e);
    } on FormatException {
      // HTML page or other non-JSON answer.
      throw const ServerException('réponse non JSON du serveur');
    }
  }

  /// Shared connection pool (core/http.dart): nothing to close.
  void close() {}
}

/// Marker put in the error message when an instance says YouTube blocks it.
/// [isInstanceWideFailure] looks for it.
const kBlockedByYouTube = 'bloqué par YouTube';

/// Whether an error answer from an instance says YouTube blocks the
/// instance itself ("Sign in to confirm you're not a bot",
/// `SignInConfirmNotBotException`…), rather than this one song being
/// unavailable.
bool isBotBlockedBody(String body) {
  final text = body.toLowerCase();
  return text.contains('signinconfirmnotbot') ||
      text.contains('not a bot') ||
      text.contains('temporarily blocked') ||
      text.contains('login_required');
}

/// Picks the audio format of an Invidious `/api/v1/videos` answer for
/// [choice] (AAC/MP4 first at equal quality: hardware decoding, plays on iOS
/// too). Relative URLs (local=true) are resolved against [base].
ResolvedStream parseInvidiousAudio(Map<String, dynamic> json, Uri base,
    {FormatChoice choice = kDefaultFormatChoice}) {
  final error = json['error'];
  if (error != null) {
    throw StreamUnavailableException(isBotBlockedBody('$error')
        ? 'serveur : $kBlockedByYouTube ($error)'
        : 'serveur : $error');
  }
  final formats = (json['adaptiveFormats'] as List? ?? const [])
      .whereType<Map>()
      .where((f) => '${f['type'] ?? ''}'.startsWith('audio/') && f['url'] != null)
      .toList();
  if (formats.isEmpty) {
    throw const StreamUnavailableException('aucun flux audio sur le serveur');
  }
  final best = _best(
    formats,
    mime: (f) => '${f['type']}',
    bitrate: (f) => int.tryParse('${f['bitrate'] ?? ''}') ?? 0,
    choice: choice,
  );
  final url = base.resolve('${best['url']}');
  return ResolvedStream(
    url: url,
    mimeType: '${best['type']}',
    bitrate: int.tryParse('${best['bitrate'] ?? ''}'),
    contentLength: int.tryParse('${best['clen'] ?? ''}') ??
        int.tryParse(url.queryParameters['clen'] ?? ''),
    expiresAt: _expiry(url),
  );
}

Map _best(List<Map> items,
        {required String Function(Map) mime,
        required int Function(Map) bitrate,
        required FormatChoice choice}) =>
    pickAudioFormat(items,
        mime: mime,
        bitrate: bitrate,
        quality: choice.quality,
        allowWebm: choice.allowWebm);

DateTime _expiry(Uri url) {
  final expire = int.tryParse(url.queryParameters['expire'] ?? '');
  return expire != null
      ? DateTime.fromMillisecondsSinceEpoch(expire * 1000)
      : DateTime.now().add(const Duration(hours: 5));
}
