// =============================================================================
// Typed domain errors. The UI shows a readable message based on the type,
// never depending on a raw network exception (Dio, Socket, etc.).
// =============================================================================

sealed class SourceException implements Exception {
  const SourceException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  /// Message meant for the user (in French).
  String get userMessage;

  @override
  String toString() => '$runtimeType: $message${cause != null ? ' ($cause)' : ''}';
}

/// No network, timeout, DNS…: the user can retry.
class NetworkException extends SourceException {
  const NetworkException(super.message, [super.cause]);

  @override
  String get userMessage => 'Connexion impossible. Vérifie ton réseau et réessaie.';
}

/// The source answered, but with an error (4xx/5xx, quota, blocking).
class ServerException extends SourceException {
  const ServerException(String message, {this.statusCode, Object? cause})
      : super(message, cause);

  final int? statusCode;

  @override
  String get userMessage => 'Le service musical ne répond pas correctement '
      '${statusCode != null ? '($statusCode) ' : ''}. Réessaie plus tard.';
}

/// The response could not be read: the InnerTube format probably changed.
class ParseException extends SourceException {
  const ParseException(super.message, [super.cause]);

  @override
  String get userMessage =>
      'Réponse inattendue du service. Une mise à jour de l\'app est peut-être nécessaire.';
}

/// No playable audio stream was found (private video, region, etc.).
class StreamUnavailableException extends SourceException {
  const StreamUnavailableException(super.message, [super.cause]);

  @override
  String get userMessage {
    // Add a short technical detail: useful for diagnosing when the source
    // breaks (to copy into a bug report).
    final detail = message.length > 140 ? '${message.substring(0, 140)}…' : message;
    return 'Ce titre n\'est pas disponible à la lecture ($detail).';
  }
}

/// Converts any error into a user-facing message.
String userMessageFor(Object error) =>
    error is SourceException ? error.userMessage : 'Une erreur inattendue est survenue.';
