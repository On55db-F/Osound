// =============================================================================
// Typed domain errors. The UI shows a readable message based on the type,
// never depending on a raw network exception (Dio, Socket, etc.).
//
// [message] is technical (diagnostics log); [userMessage] is in the app's
// language.
// =============================================================================

import '../l10n/l10n.dart';

sealed class SourceException implements Exception {
  const SourceException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  /// Message meant for the user, in the app's language.
  String get userMessage;

  @override
  String toString() => '$runtimeType: $message${cause != null ? ' ($cause)' : ''}';
}

/// No network, timeout, DNS…: the user can retry.
class NetworkException extends SourceException {
  const NetworkException(super.message, [super.cause]);

  @override
  String get userMessage => currentL10n.errorNetwork;
}

/// The source answered, but with an error (4xx/5xx, quota, blocking).
class ServerException extends SourceException {
  const ServerException(String message, {this.statusCode, Object? cause})
      : super(message, cause);

  final int? statusCode;

  @override
  String get userMessage => statusCode == null
      ? currentL10n.errorServer
      : currentL10n.errorServerCode(statusCode.toString());
}

/// The response could not be read: the InnerTube format probably changed.
class ParseException extends SourceException {
  const ParseException(super.message, [super.cause]);

  @override
  String get userMessage => currentL10n.errorParse;
}

/// No playable audio stream was found (private video, region, etc.).
class StreamUnavailableException extends SourceException {
  const StreamUnavailableException(super.message, [super.cause]);

  @override
  String get userMessage {
    // Add a short technical detail: useful for diagnosing when the source
    // breaks (to copy into a bug report).
    final detail = message.length > 140 ? '${message.substring(0, 140)}…' : message;
    return currentL10n.errorUnavailable(detail);
  }
}

/// Every way to get audio failed because the servers themselves are blocked
/// or down (all public instances tried were set aside, and YouTube blocks
/// the direct strategies), not because of this one song. Playback stops
/// instead of running through the queue: the next songs would fail the
/// same way.
class NoServerAvailableException extends StreamUnavailableException {
  const NoServerAvailableException(super.message, [super.cause]);

  @override
  String get userMessage => currentL10n.errorNoServer;
}

/// A server answered a request for audio with something else: a web page
/// (often a bot-protection challenge or an error page), JSON or plain text.
/// Says the server itself is unusable right now, not just this track.
class NotAudioResponseException extends StreamUnavailableException {
  const NotAudioResponseException(super.message, [super.cause]);
}

/// A song from the phone's files whose copy is gone (storage cleared,
/// restored from another phone's backup).
class LocalFileMissingException extends SourceException {
  const LocalFileMissingException(super.message);

  @override
  String get userMessage => currentL10n.errorLocalFileMissing;
}

/// Converts any error into a user-facing message.
String userMessageFor(Object error) =>
    error is SourceException ? error.userMessage : currentL10n.errorUnexpected;
