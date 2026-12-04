// =============================================================================
// MusicSource interface: THE decoupling point from the audio provider.
//
// Why? YouTube/InnerTube extraction breaks regularly (client changes,
// signatures, PoToken…) and goes against YouTube's terms of service. The
// whole app (audio handler, providers, UI) depends ONLY on this interface:
// another source can be plugged in later (Jamendo, Funkwhale,
// Navidrome/Subsonic, local files…) by writing a new implementation and
// changing a single line in
// `lib/providers/core_providers.dart`.
// =============================================================================

import '../models/track.dart';

/// Resolved audio stream, ready to be handed to just_audio.
class ResolvedStream {
  const ResolvedStream({
    required this.url,
    this.headers = const {},
    this.mimeType,
    this.bitrate,
    this.expiresAt,
    this.contentLength,
    this.strategy = '',
    this.loudnessDb,
    this.origin,
  });

  final Uri url;

  /// HTTP headers to send with the audio request (User-Agent, etc.).
  final Map<String, String> headers;

  final String? mimeType;
  final int? bitrate;

  /// Signed URLs expire (≈ 6 h for YouTube). null = no expiry.
  final DateTime? expiresAt;

  /// Total size of the audio file in bytes, if known (needed for chunked
  /// playback, see ChunkedAudioSource).
  final int? contentLength;

  /// Name of the strategy that found this stream (diagnostics, and to skip
  /// it if the player ends up unable to play it).
  final String strategy;

  /// Loudness of the track relative to YouTube's reference level, in dB
  /// (positive = louder), when the source reports it. Used by volume
  /// normalization (audio/sound_settings.dart).
  final double? loudnessDb;

  /// The Invidious/Piped instance that gave this stream (its base address),
  /// when it came from one: if the stream can't be played, that instance
  /// goes last for this track and another one is tried.
  final String? origin;

  ResolvedStream copyWith(
          {Map<String, String>? headers,
          int? contentLength,
          String? strategy,
          String? origin}) =>
      ResolvedStream(
        url: url,
        headers: headers ?? this.headers,
        mimeType: mimeType,
        bitrate: bitrate,
        expiresAt: expiresAt,
        contentLength: contentLength ?? this.contentLength,
        strategy: strategy ?? this.strategy,
        loudnessDb: loudnessDb,
        origin: origin ?? this.origin,
      );

  /// The URL is treated as stale 5 min before the real expiry (margin).
  bool get isExpired =>
      expiresAt != null &&
      DateTime.now().isAfter(expiresAt!.subtract(const Duration(minutes: 5)));
}

abstract interface class MusicSource {
  /// Display name of the source (settings, about…).
  String get name;

  /// Text search for tracks.
  Future<List<Track>> search(String query);

  /// Fetches the direct audio stream URL for a track identifier.
  /// [prefetch]: background resolution of the next track. Only the first,
  /// cheap strategy is tried; if it fails, the full search runs when the
  /// track actually starts (saves battery and network, and avoids hammering
  /// servers for a track that may never be played).
  Future<ResolvedStream> resolveStream(String trackId, {bool prefetch = false});

  /// A public playlist of the source (name and songs), for importing it.
  /// [playlistId] is the source's own id (YouTube "PL…", "OLAK5uy_…").
  Future<({String name, List<Track> tracks})> playlist(String playlistId);

  /// "Radio" recommendations from a seed track.
  Future<List<Track>> related(String trackId);

  /// Forgets a cached URL (e.g. the player got a 403: the URL expired or
  /// was refused; the next resolution will make a new request).
  /// With [failedStrategy], the next resolution of this track tries the
  /// OTHER strategies first (this one produced an unplayable stream).
  /// [failed] is that unplayable stream and [error] why it failed: the
  /// server that gave it is tried last next time (or set aside for a while
  /// if it sent something that isn't audio at all).
  void invalidate(String trackId,
      {String? failedStrategy, ResolvedStream? failed, Object? error});

  /// Forgets every resolved URL (the audio quality changed: the next
  /// resolution picks a format again).
  Future<void> forgetResolvedStreams();

  /// How many audio servers worked recently and can share the load (public
  /// instances). Under 2, rapid skips are slowed down so the one server
  /// doesn't start refusing Osound.
  int get workingServers;

  /// Releases resources (HTTP clients…).
  void dispose();
}
