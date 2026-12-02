// =============================================================================
// Interface MusicSource : LE point de découplage avec le fournisseur audio.
//
// Pourquoi ? L'extraction YouTube/InnerTube casse régulièrement (changements
// de clients, signatures, PoToken…) et va à l'encontre des conditions
// d'utilisation de YouTube. Toute l'app (handler audio, providers, UI) ne
// dépend QUE de cette interface : on peut brancher demain une autre source
// (Jamendo, Funkwhale, Navidrome/Subsonic, fichiers locaux…) en écrivant une
// nouvelle implémentation et en changeant une seule ligne dans
// `lib/providers/core_providers.dart`.
// =============================================================================

import '../models/track.dart';

/// Flux audio résolu, prêt à être passé à just_audio.
class ResolvedStream {
  const ResolvedStream({
    required this.url,
    this.headers = const {},
    this.mimeType,
    this.bitrate,
    this.expiresAt,
    this.contentLength,
    this.strategy = '',
  });

  final Uri url;

  /// En-têtes HTTP à envoyer avec la requête audio (User-Agent, etc.).
  final Map<String, String> headers;

  final String? mimeType;
  final int? bitrate;

  /// Les URLs signées expirent (≈ 6 h pour YouTube). null = pas d'expiration.
  final DateTime? expiresAt;

  /// Taille totale du fichier audio en octets, si connue (nécessaire pour
  /// la lecture par morceaux, voir ChunkedAudioSource).
  final int? contentLength;

  /// Nom de la stratégie qui a trouvé ce flux (diagnostic, et pour l'écarter
  /// si le lecteur n'arrive finalement pas à le lire).
  final String strategy;

  ResolvedStream copyWith(
          {Map<String, String>? headers, int? contentLength, String? strategy}) =>
      ResolvedStream(
        url: url,
        headers: headers ?? this.headers,
        mimeType: mimeType,
        bitrate: bitrate,
        expiresAt: expiresAt,
        contentLength: contentLength ?? this.contentLength,
        strategy: strategy ?? this.strategy,
      );

  /// On considère l'URL périmée 5 min avant l'expiration réelle (marge).
  bool get isExpired =>
      expiresAt != null &&
      DateTime.now().isAfter(expiresAt!.subtract(const Duration(minutes: 5)));
}

abstract interface class MusicSource {
  /// Nom affichable de la source (paramètres, à propos…).
  String get name;

  /// Recherche de pistes par texte.
  Future<List<Track>> search(String query);

  /// Récupère l'URL directe du flux audio pour un identifiant de piste.
  Future<ResolvedStream> resolveStream(String trackId);

  /// Recommandations "radio" à partir d'une piste de départ.
  Future<List<Track>> related(String trackId);

  /// Oublie une URL mise en cache (ex. le lecteur a reçu un 403 : l'URL a
  /// expiré ou a été refusée ; la prochaine résolution refera une requête).
  /// Avec [failedStrategy], la prochaine résolution de ce titre essaiera
  /// d'abord les AUTRES stratégies (celle-ci a donné un flux illisible).
  void invalidate(String trackId, {String? failedStrategy});

  /// Libère les ressources (clients HTTP…).
  void dispose();
}
