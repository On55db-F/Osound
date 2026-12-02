// =============================================================================
// Client HTTP bas niveau pour l'API InnerTube (l'API interne de YouTube).
//
// Responsabilités :
//  - construire le "context" client attendu par InnerTube ;
//  - envoyer les requêtes POST JSON avec timeouts courts ;
//  - réessayer automatiquement les erreurs transitoires (réseau, 429, 5xx)
//    avec un backoff exponentiel court ;
//  - convertir toute erreur Dio en SourceException typée ;
//  - parser le JSON DANS UN ISOLATE (les réponses font 300 Ko à 1 Mo) pour
//    ne jamais faire sauter d'image dans l'UI.
//
// ⚠️ Les versions de clients ci-dessous sont des valeurs connues pour
// fonctionner fin 2025 / 2026. YouTube les invalide régulièrement : ce sont
// les premières choses à mettre à jour si la lecture casse.
// =============================================================================

import 'dart:async';
import 'dart:isolate';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/errors.dart';

/// Description d'un client InnerTube (identité présentée à YouTube).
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

  /// YouTube Music web : utilisé pour la recherche et les radios
  /// (résultats propres : titres musicaux, artistes, albums).
  /// HYPOTHÈSE : clientVersion à rafraîchir de temps en temps.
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

  /// Client "Android VR" (Quest) : renvoie des URLs audio directes, sans
  /// signature à déchiffrer. Même valeurs que youtube_explode_dart 3.1.0.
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

  /// Client iOS : second essai si Android VR est refusé.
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

  /// "visitorData" renvoyé par YouTube : le renvoyer dans les requêtes
  /// suivantes réduit fortement les blocages anti-bot. Gardé en mémoire
  /// uniquement (jamais persisté, jamais envoyé ailleurs).
  String? visitorData;

  static const _maxRetries = 2;

  static Dio _createDio() => Dio(
        BaseOptions(
          // Timeouts courts : mieux vaut échouer vite et réessayer que
          // laisser la radio du téléphone allumée sur une requête bloquée.
          connectTimeout: const Duration(seconds: 8),
          sendTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 12),
          // On récupère le texte brut : le décodage JSON se fait dans un
          // isolate avec le parsing (voir [post]).
          responseType: ResponseType.plain,
          contentType: Headers.jsonContentType,
          headers: {'Accept-Encoding': 'gzip'},
        ),
      );

  /// Envoie `POST {baseUrl}/{endpoint}` et parse la réponse avec [parser]
  /// dans un isolate. [parser] DOIT être une fonction top-level ou statique.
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
      throw const ParseException('Réponse vide');
    }

    // Parsing hors du thread UI. Isolate.run copie seulement le résultat
    // (une petite liste de Track) vers l'isolate principal.
    try {
      return await _parseInIsolate(text, parser);
    } on SourceException {
      rethrow;
    } catch (e) {
      throw ParseException('Échec du parsing $endpoint', e);
    }
  }

  /// Méthode statique volontaire : une closure créée dans [post] capturerait
  /// tout le contexte de la méthode (Dio, CancelToken…), non transférable
  /// entre isolates. Ici, seuls [text] et [parser] sont capturés.
  static Future<T> _parseInIsolate<T>(String text, T Function(String) parser) =>
      Isolate.run(() => parser(text));

  /// Réessaie les erreurs transitoires : 2 nouvelles tentatives, backoff
  /// 400 ms puis 800 ms (+ un peu d'aléatoire pour éviter les rafales).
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
        debugPrint('[InnerTube] tentative $attempt après erreur : $mapped');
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
        return NetworkException('Requête annulée', e);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        // "unknown" couvre SocketException / HandshakeException.
        return NetworkException(e.message ?? 'Erreur réseau', e);
      default:
        // Types ajoutés par les futures versions de Dio (transformTimeout…).
        return NetworkException(e.message ?? e.type.name, e);
    }
  }

  /// Vérifie qu'une URL de flux est réellement lisible en téléchargeant
  /// seulement 2 octets (en-tête Range). YouTube renvoie souvent une URL
  /// "valide" dans /player qui répond ensuite 403 au lecteur (jeton PoToken
  /// manquant, client refusé…) : sans ce test, le lecteur reste bloqué en
  /// chargement. Renvoie le code HTTP (null si le réseau a échoué) et la
  /// taille totale du fichier lue dans Content-Range (null si absente).
  Future<({int? status, int? totalLength})> probe(Uri url,
      {Map<String, String> headers = const {}}) async {
    try {
      final response = await _dio.getUri<ResponseBody>(
        url,
        options: Options(
          headers: {...headers, 'Range': 'bytes=0-1'},
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 6),
          followRedirects: true,
          // On veut lire le code nous-mêmes, sans exception Dio sur 4xx.
          validateStatus: (_) => true,
        ),
      );
      // On n'a besoin que des en-têtes : on ferme le flux tout de suite.
      await response.data?.stream.listen((_) {}).cancel();
      // "Content-Range: bytes 0-1/3456789" -> 3456789
      final range = response.headers.value('content-range');
      final total = range == null ? null : int.tryParse(range.split('/').last.trim());
      return (status: response.statusCode, totalLength: total);
    } on DioException catch (e) {
      debugPrint('[InnerTube] probe échoué : ${e.type} ${e.message}');
      return (status: null, totalLength: null);
    }
  }

  void close() => _dio.close(force: true);
}
