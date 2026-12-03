// =============================================================================
// Sharing an Osound playlist, with no server and no link: either a file or
// a piece of text the user sends however they like (messages, mail, notes).
//
// File: the backup format ("osound-library" version 1, see
// library_backup.dart) holding only "playlists". Older Osound versions can
// open it through Settings > Restore too.
//
// Text: a readable list of the songs, followed by one line Osound
// recognizes when the text is pasted back:
//
//   osound:pl1:<base64url of gzip of {"n": name, "t": [[id, title, artist,
//                                    seconds], ...]}>
//
// Songs from the phone's own files ("local:" ids) have no meaning on
// another phone: they are shared by title and artist only (empty id), and
// the receiving phone finds them through the search, like an import from
// another app. The file name on this phone never leaves it.
// =============================================================================

import 'dart:convert';
import 'dart:io';

import '../backup/library_backup.dart';
import '../import/imported_playlist.dart';
import '../local/local_library.dart';
import '../models/track.dart';
import '../repositories/library_repository.dart';

const kShareCodePrefix = 'osound:pl1:';

/// Pasted text bigger than this is refused without being decoded.
const kMaxShareTextBytes = 2 * 1024 * 1024;

/// "Road trip.osound.json" (characters file systems refuse are replaced).
String sharedPlaylistFileName(String playlistName) {
  var name = playlistName.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '_').trim();
  if (name.isEmpty) name = 'playlist';
  if (name.length > 60) name = name.substring(0, 60);
  return '$name.osound.json';
}

/// The shared playlist as an Osound library file.
String encodeSharedPlaylistFile(Playlist playlist,
    {required String appVersion, DateTime? now}) {
  const encoder = JsonEncoder.withIndent(' ');
  return encoder.convert({
    'format': kBackupFormat,
    'version': kBackupVersion,
    'app': 'Osound $appVersion',
    'createdAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'playlists': [
      {
        'name': playlist.name,
        'tracks': [for (final t in playlist.tracks) _sharedTrack(t)],
      },
    ],
  });
}

Map<String, Object> _sharedTrack(Track t) {
  if (!isLocalTrackId(t.id)) return trackToJson(t);
  // Title and artist only: see the header.
  return {
    'title': t.title,
    'artist': t.artist,
    'album': ?t.album,
    if (t.duration != null) 'durationMs': t.duration!.inMilliseconds,
  };
}

/// The one-line code for [playlist] (see the header). Artwork addresses
/// are left out to keep it short: they are rebuilt from the YouTube id.
String encodeShareCode(Playlist playlist) {
  final compact = {
    'n': playlist.name,
    't': [
      for (final t in playlist.tracks)
        [
          isLocalTrackId(t.id) ? '' : t.id,
          t.title,
          t.artist,
          t.duration?.inSeconds ?? 0,
        ],
    ],
  };
  final packed = gzip.encode(utf8.encode(jsonEncode(compact)));
  return '$kShareCodePrefix${base64Url.encode(packed).replaceAll('=', '')}';
}

/// The playlist in an Osound code found anywhere in [text]; null if none.
ImportedPlaylist? decodeShareCode(String text) {
  final start = text.indexOf(kShareCodePrefix);
  if (start < 0) return null;
  final match = RegExp(r'[A-Za-z0-9_-]+').matchAsPrefix(text, start + kShareCodePrefix.length);
  if (match == null) return null;
  var code = match.group(0)!;
  code = code.padRight((code.length + 3) ~/ 4 * 4, '=');
  final Object? json;
  try {
    final unpacked = gzip.decoder.convert(base64Url.decode(code));
    if (unpacked.length > kMaxBackupBytes) return null;
    json = jsonDecode(utf8.decode(unpacked));
  } on Object {
    // Truncated or altered code (FormatException, ZLib errors…).
    return null;
  }
  if (json is! Map || json['t'] is! List) return null;
  final entries = <ImportEntry>[];
  final seen = <String>{};
  for (final raw in (json['t'] as List).take(kMaxImportTracks)) {
    if (raw is! List || raw.length < 3) continue;
    final seconds = raw.length > 3 && raw[3] is int ? raw[3] as int : 0;
    final duration = seconds > 0 ? Duration(seconds: seconds) : null;
    final id = raw[0] is String ? raw[0] as String : '';
    if (_isShareableId(id)) {
      final track = trackFromJson({
        'id': id,
        'title': raw[1],
        'artist': raw[2],
        'thumbnailUrl': youTubeThumbnail(id),
        if (duration != null) 'durationMs': duration.inMilliseconds,
      });
      if (track != null && seen.add(track.id)) entries.add(ImportEntry.ofTrack(track));
    } else {
      final entry = importEntry(title: raw[1], artist: raw[2], duration: duration);
      if (entry != null) entries.add(entry);
    }
  }
  if (entries.isEmpty) return null;
  return ImportedPlaylist(name: importPlaylistName(json['n']), entries: entries);
}

/// The playlists of an Osound library file (a shared playlist or a whole
/// backup); empty if [bytes] isn't one.
List<ImportedPlaylist> decodeSharedPlaylistFile(List<int> bytes) {
  if (bytes.isEmpty || bytes.length > kMaxBackupBytes) return const [];
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(bytes, allowMalformed: true));
  } on FormatException {
    return const [];
  }
  if (json is! Map || json['format'] != kBackupFormat || json['version'] is! int) {
    return const [];
  }
  final version = json['version'] as int;
  if (version < 1 || version > kBackupVersion) return const [];
  final playlists = json['playlists'];
  if (playlists is! List) return const [];
  return [
    for (final raw in playlists.take(kMaxImportPlaylists))
      if (raw is Map && raw['tracks'] is List) ?_fileEntries(raw),
  ];
}

ImportedPlaylist? _fileEntries(Map raw) {
  final entries = <ImportEntry>[];
  final seen = <String>{};
  for (final t in (raw['tracks'] as List).take(kMaxImportTracks)) {
    if (t is! Map) continue;
    final id = t['id'];
    if (id is String && _isShareableId(id)) {
      final track = trackFromJson(t);
      if (track != null && seen.add(track.id)) entries.add(ImportEntry.ofTrack(track));
    } else {
      final ms = t['durationMs'];
      final entry = importEntry(
        title: t['title'],
        artist: t['artist'],
        album: t['album'],
        duration: ms is int ? Duration(milliseconds: ms) : null,
      );
      if (entry != null) entries.add(entry);
    }
  }
  if (entries.isEmpty) return null;
  return ImportedPlaylist(name: importPlaylistName(raw['name']), entries: entries);
}

/// A YouTube video id (11 characters). Anything else (another phone's
/// local file, garbage) goes through the search instead.
bool _isShareableId(String id) => RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id);

/// Artwork for a YouTube id when the address wasn't shared.
String youTubeThumbnail(String videoId) => 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg';
