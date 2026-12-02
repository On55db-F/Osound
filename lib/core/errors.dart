// =============================================================================
// Erreurs métier typées. L'UI affiche un message lisible selon le type, sans
// jamais dépendre d'une exception réseau brute (Dio, Socket, etc.).
// =============================================================================

sealed class SourceException implements Exception {
  const SourceException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  /// Message destiné à l'utilisateur (en français).
  String get userMessage;

  @override
  String toString() => '$runtimeType: $message${cause != null ? ' ($cause)' : ''}';
}

/// Pas de réseau, timeout, DNS… : l'utilisateur peut réessayer.
class NetworkException extends SourceException {
  const NetworkException(super.message, [super.cause]);

  @override
  String get userMessage => 'Connexion impossible. Vérifie ton réseau et réessaie.';
}

/// La source a répondu mais avec une erreur (4xx/5xx, quota, blocage).
class ServerException extends SourceException {
  const ServerException(String message, {this.statusCode, Object? cause})
      : super(message, cause);

  final int? statusCode;

  @override
  String get userMessage => 'Le service musical ne répond pas correctement '
      '${statusCode != null ? '($statusCode) ' : ''}. Réessaie plus tard.';
}

/// La réponse n'a pas pu être lue : le format InnerTube a probablement changé.
class ParseException extends SourceException {
  const ParseException(super.message, [super.cause]);

  @override
  String get userMessage =>
      'Réponse inattendue du service. Une mise à jour de l\'app est peut-être nécessaire.';
}

/// Aucun flux audio jouable n'a été trouvé (vidéo privée, région, etc.).
class StreamUnavailableException extends SourceException {
  const StreamUnavailableException(super.message, [super.cause]);

  @override
  String get userMessage {
    // On ajoute un court détail technique : utile pour diagnostiquer quand la
    // source casse (à copier dans un rapport de bug).
    final detail = message.length > 140 ? '${message.substring(0, 140)}…' : message;
    return 'Ce titre n\'est pas disponible à la lecture ($detail).';
  }
}

/// Convertit n'importe quelle erreur en message utilisateur.
String userMessageFor(Object error) =>
    error is SourceException ? error.userMessage : 'Une erreur inattendue est survenue.';
