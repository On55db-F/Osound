// =============================================================================
// Track model: the internal (source-independent) representation of a
// track. The whole app works with Tracks; only the "source" layer knows
// where they come from (InnerTube today, something else tomorrow).
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';

@immutable
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.thumbnailUrl,
    this.duration,
  });

  /// Source-specific identifier (e.g. YouTube videoId).
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String? thumbnailUrl;
  final Duration? duration;

  // ---------------------------------------------------------------------------
  // Conversion <-> MediaItem (audio_service).
  // The MediaItem is what the OS sees (lock screen, Bluetooth, etc.).
  // ---------------------------------------------------------------------------

  MediaItem toMediaItem() => MediaItem(
        id: id,
        title: title,
        artist: artist,
        album: album,
        duration: duration,
        artUri: thumbnailUrl != null ? Uri.tryParse(thumbnailUrl!) : null,
      );

  factory Track.fromMediaItem(MediaItem item) => Track(
        id: item.id,
        title: item.title,
        artist: item.artist ?? '',
        album: item.album,
        // The Osound logo shown in the notification for songs without
        // artwork is not the song's own artwork.
        thumbnailUrl: item.extras?[fallbackArtKey] == true ? null : item.artUri?.toString(),
        duration: item.duration,
      );

  /// MediaItem extra set when [MediaItem.artUri] is the Osound logo used as
  /// a stand-in (song with no artwork).
  static const fallbackArtKey = 'osoundFallbackArt';

  // ---------------------------------------------------------------------------
  // Serialization to a Map for Hive (no code generation needed: we store
  // plain Maps, which avoids build_runner and adapters).
  // ---------------------------------------------------------------------------

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'thumbnailUrl': thumbnailUrl,
        'durationMs': duration?.inMilliseconds,
      };

  /// Hive returns `Map<dynamic, dynamic>`, so a raw `Map` is accepted.
  factory Track.fromMap(Map<dynamic, dynamic> map) => Track(
        id: map['id'] as String,
        title: (map['title'] as String?) ?? '',
        artist: (map['artist'] as String?) ?? '',
        album: map['album'] as String?,
        thumbnailUrl: map['thumbnailUrl'] as String?,
        duration: map['durationMs'] is int
            ? Duration(milliseconds: map['durationMs'] as int)
            : null,
      );

  /// High-resolution version of the artwork (Google thumbnails accept a
  /// "=wNNN-hNNN" size suffix). Only used on the Now Playing screen so that
  /// large images aren't downloaded everywhere.
  String? artworkUrl({int size = 544}) {
    final url = thumbnailUrl;
    if (url == null) return null;
    final googleSized = RegExp(r'=w\d+-h\d+[^/]*$');
    if (googleSized.hasMatch(url)) {
      return url.replaceFirst(googleSized, '=w$size-h$size-l90-rj');
    }
    return url;
  }

  @override
  bool operator ==(Object other) => other is Track && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Track($id, $title — $artist)';
}
