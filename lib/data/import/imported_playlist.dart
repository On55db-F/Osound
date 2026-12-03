// =============================================================================
// A playlist brought into Osound from outside: a shared Osound playlist, an
// export file from another music app, or a public playlist link.
//
// Each entry is either already an Osound track (it has a YouTube id: shared
// Osound playlists, YouTube Music links) or just a description (title,
// artist, album, duration) that still has to be matched with a track
// through the search (see track_matcher.dart).
// =============================================================================

import '../models/track.dart';

/// Longest playlist accepted from outside (matching costs one search per
/// song, so this also bounds the network use of one import).
const kMaxImportTracks = 5000;

/// Most playlists taken from one file (account data exports hold many).
const kMaxImportPlaylists = 200;

class ImportEntry {
  const ImportEntry({
    required this.title,
    this.artist = '',
    this.album,
    this.duration,
    this.track,
    this.looseOrder = false,
  });

  ImportEntry.ofTrack(Track this.track)
      : title = track.title,
        artist = track.artist,
        album = track.album,
        duration = track.duration,
        looseOrder = false;

  final String title;
  final String artist;
  final String? album;
  final Duration? duration;

  /// The Osound track when already known (no search needed).
  final Track? track;

  /// From a plain "A - B" line: which side is the artist is a guess, so
  /// the matcher also tries the other way round.
  final bool looseOrder;

  ImportEntry withLooseOrder(bool value) => ImportEntry(
        title: title,
        artist: artist,
        album: album,
        duration: duration,
        track: track,
        looseOrder: value,
      );

  ImportEntry withTrack(Track found) => ImportEntry(
        title: title,
        artist: artist,
        album: album,
        duration: duration,
        track: found,
      );

  /// "Title — Artist" (lists of songs that were not found).
  String get label => artist.isEmpty ? title : '$title — $artist';
}

class ImportedPlaylist {
  const ImportedPlaylist({required this.name, required this.entries});

  final String name;
  final List<ImportEntry> entries;

  /// Songs that need a search before they can be played.
  int get toMatch => entries.where((e) => e.track == null).length;
}

/// Single line, no control characters, bounded length ('' if unusable).
/// Everything read from outside goes through it.
String cleanImportText(Object? raw, [int max = 300]) {
  if (raw is! String) return '';
  final text = raw
      .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return text.length > max ? text.substring(0, max) : text;
}

/// Entry from loose text values; null when there is no title.
ImportEntry? importEntry({
  Object? title,
  Object? artist,
  Object? album,
  Duration? duration,
}) {
  final t = cleanImportText(title);
  if (t.isEmpty) return null;
  final a = cleanImportText(album);
  return ImportEntry(
    title: t,
    artist: cleanImportText(artist),
    album: a.isEmpty ? null : a,
    duration: duration != null &&
            duration > Duration.zero &&
            duration < const Duration(hours: 24)
        ? duration
        : null,
  );
}

/// A playlist name from outside ('Playlist' when empty).
String importPlaylistName(Object? raw, {String fallback = 'Playlist'}) {
  final name = cleanImportText(raw, 100);
  return name.isEmpty ? fallback : name;
}
