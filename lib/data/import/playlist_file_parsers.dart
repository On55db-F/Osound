// =============================================================================
// Reading playlist files made by other music apps and export tools.
//
// Nothing here is tied to one app: the files are recognized by their shape.
// Known to work with:
//  - CSV files from Spotify export tools (Exportify, TuneMyMusic, Soundiiz…)
//    and Deezer exports ("Track name", "Artist name", "Album"…; comma,
//    semicolon or tab separated; one playlist, or a "Playlist" column);
//  - Spotify's own account data download (Playlist1.json…);
//  - Apple Music / iTunes "Export Playlist" as text (UTF-16, tab separated)
//    or XML;
//  - M3U / M3U8 playlists (#EXTINF lines or file names);
//  - JSON lists of songs with title/artist keys (most export tools);
//  - plain text, one song per line ("Artist - Title", "Title — Artist"),
//    and Osound's own shared text and files.
//
// The file is untrusted: it is size-limited, every value is cleaned
// (imported_playlist.dart), and the number of songs and playlists is
// capped. Only titles, artists, albums and durations are kept.
// =============================================================================

import 'dart:convert';

import '../sharing/playlist_share.dart';
import 'imported_playlist.dart';

/// Bigger files are refused without being read.
const kMaxImportFileBytes = 16 * 1024 * 1024;

/// The playlists found in a file; empty when nothing usable is in it.
/// [fileName] gives the playlist its name when the file has none.
List<ImportedPlaylist> parsePlaylistFile(String fileName, List<int> bytes) {
  if (bytes.isEmpty || bytes.length > kMaxImportFileBytes) return const [];

  final osound = decodeSharedPlaylistFile(bytes);
  if (osound.isNotEmpty) return osound;

  final text = decodeImportText(bytes);
  if (_looksBinary(text)) return const [];
  final name = importPlaylistName(_baseName(fileName));
  return parsePlaylistText(text, name: name, extension: _extension(fileName));
}

/// Same as [parsePlaylistFile] for text (pasted, or already decoded).
List<ImportedPlaylist> parsePlaylistText(String text,
    {required String name, String extension = ''}) {
  final shared = decodeShareCode(text);
  if (shared != null) return [shared];

  final trimmed = text.trimLeft();
  List<ImportedPlaylist> found = const [];
  if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
    found = _parseJson(trimmed, name);
  } else if (trimmed.startsWith('<?xml') || trimmed.startsWith('<plist')) {
    found = _parsePlist(trimmed, name);
  } else if (trimmed.startsWith('#EXTM3U') || extension == 'm3u' || extension == 'm3u8') {
    found = _parseM3u(trimmed);
  } else {
    found = _parseDelimited(trimmed, name);
    if (found.isEmpty) found = _parseLines(trimmed);
  }
  return [
    for (final p in found.take(kMaxImportPlaylists))
      if (p.entries.isNotEmpty)
        p.name.isEmpty ? ImportedPlaylist(name: name, entries: p.entries) : p,
  ];
}

/// Audio, images, archives…: not a list of songs.
bool _looksBinary(String text) {
  if (text.contains('\u0000')) return true;
  final bad = '\uFFFD'.allMatches(text).length;
  return bad > 8 && bad * 50 > text.length;
}

/// UTF-8, or UTF-16 with a byte order mark (Apple Music text exports).
String decodeImportText(List<int> bytes) {
  if (bytes.length >= 2) {
    final le = bytes[0] == 0xFF && bytes[1] == 0xFE;
    final be = bytes[0] == 0xFE && bytes[1] == 0xFF;
    if (le || be) {
      final units = <int>[];
      for (var i = 2; i + 1 < bytes.length; i += 2) {
        units.add(le ? bytes[i] | (bytes[i + 1] << 8) : (bytes[i] << 8) | bytes[i + 1]);
      }
      return String.fromCharCodes(units);
    }
  }
  var text = utf8.decode(bytes, allowMalformed: true);
  if (text.startsWith('﻿')) text = text.substring(1);
  return text;
}

String _baseName(String fileName) {
  final slash = fileName.lastIndexOf(RegExp(r'[/\\]'));
  var base = slash >= 0 ? fileName.substring(slash + 1) : fileName;
  if (base.toLowerCase().endsWith('.osound.json')) {
    return base.substring(0, base.length - '.osound.json'.length);
  }
  final dot = base.lastIndexOf('.');
  if (dot > 0) base = base.substring(0, dot);
  return base.replaceAll('_', ' ');
}

String _extension(String fileName) {
  final dot = fileName.lastIndexOf('.');
  return dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
}

/// "245000" (ms), "245" (s), "4:05", "PT4M5S" → a duration.
Duration? parseLooseDuration(Object? raw, {bool millisecondsIfLarge = true}) {
  if (raw is int) return _fromNumber(raw.toDouble(), millisecondsIfLarge);
  if (raw is double) return _fromNumber(raw, millisecondsIfLarge);
  if (raw is! String) return null;
  final s = raw.trim();
  final number = double.tryParse(s);
  if (number != null) return _fromNumber(number, millisecondsIfLarge);
  final clock = RegExp(r'^(?:(\d+):)?(\d{1,2}):(\d{2})$').firstMatch(s);
  if (clock != null) {
    return Duration(
      hours: int.parse(clock.group(1) ?? '0'),
      minutes: int.parse(clock.group(2)!),
      seconds: int.parse(clock.group(3)!),
    );
  }
  final iso = RegExp(r'^PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)(?:\.\d+)?S)?$').firstMatch(s);
  if (iso != null && s != 'PT') {
    return Duration(
      hours: int.parse(iso.group(1) ?? '0'),
      minutes: int.parse(iso.group(2) ?? '0'),
      seconds: int.parse(iso.group(3) ?? '0'),
    );
  }
  return null;
}

Duration? _fromNumber(double n, bool millisecondsIfLarge) {
  if (n <= 0 || n.isNaN || n.isInfinite) return null;
  // No song lasts 3 hours: a number this big is in milliseconds.
  return millisecondsIfLarge && n > 10000
      ? Duration(milliseconds: n.round())
      : Duration(milliseconds: (n * 1000).round());
}

// -----------------------------------------------------------------------------
// CSV / TSV
// -----------------------------------------------------------------------------

/// Column names, compared lowercased with only letters and digits kept.
const _titleColumns = {
  'trackname', 'track', 'title', 'name', 'song', 'songname', 'songtitle',
  'tracktitle', 'titre', 'nom', 'titel', 'titulo', 'cancion',
};
const _artistColumns = {
  'artistnames', 'artistname', 'artist', 'artists', 'artiste', 'artistes',
  'interprete', 'kunstler', 'kuenstler', 'artista', 'artistas', 'albumartist',
};
const _albumColumns = {'albumname', 'album', 'albumtitle', 'albumtitel'};
const _durationColumns = {
  'durationms', 'duration', 'time', 'length', 'duree', 'dauer', 'duracion', 'trackduration',
};
const _playlistColumns = {'playlistname', 'playlist', 'playlisttitle'};

String _columnKey(String header) => header
    .toLowerCase()
    .replaceAll(RegExp('[éèê]'), 'e')
    .replaceAll(RegExp('[óò]'), 'o')
    .replaceAll(RegExp('[üú]'), 'u')
    .replaceAll(RegExp('[^a-z0-9]'), '');

List<ImportedPlaylist> _parseDelimited(String text, String name) {
  final firstLine = text.split('\n').first;
  final delimiter = [
    '\t',
    ';',
    ',',
  ].firstWhere((d) => firstLine.contains(d), orElse: () => '');
  if (delimiter.isEmpty) return const [];
  final rows = parseCsv(text, delimiter: delimiter, maxRows: kMaxImportTracks + 1);
  if (rows.length < 2) return const [];

  final header = [for (final h in rows.first) _columnKey(h)];
  int find(Set<String> names) {
    for (final n in names) {
      final i = header.indexOf(n);
      if (i >= 0) return i;
    }
    return -1;
  }

  final title = find(_titleColumns);
  if (title < 0) return const [];
  final artist = find(_artistColumns);
  final album = find(_albumColumns);
  final duration = find(_durationColumns);
  final playlist = find(_playlistColumns);
  // "Time" in Apple Music text exports is in seconds; "Duration (ms)" in
  // milliseconds; anything big enough is taken as milliseconds anyway.
  final byName = <String, List<ImportEntry>>{};
  for (final row in rows.skip(1)) {
    String cell(int i) => i >= 0 && i < row.length ? row[i] : '';
    final entry = importEntry(
      title: cell(title),
      artist: cell(artist),
      album: cell(album),
      duration: parseLooseDuration(cell(duration)),
    );
    if (entry == null) continue;
    final listName = playlist >= 0 ? importPlaylistName(cell(playlist), fallback: name) : name;
    if (!byName.containsKey(listName) && byName.length >= kMaxImportPlaylists) continue;
    byName.putIfAbsent(listName, () => []).add(entry);
  }
  return [
    for (final e in byName.entries) ImportedPlaylist(name: e.key, entries: e.value),
  ];
}

/// RFC 4180 rows (quoted cells, doubled quotes, line breaks in quotes).
List<List<String>> parseCsv(String text, {String delimiter = ',', int maxRows = 1 << 20}) {
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  final d = delimiter.codeUnitAt(0);
  for (var i = 0; i < text.length && rows.length < maxRows; i++) {
    final c = text.codeUnitAt(i);
    if (quoted) {
      if (c == 0x22) {
        if (i + 1 < text.length && text.codeUnitAt(i + 1) == 0x22) {
          cell.writeCharCode(0x22);
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.writeCharCode(c);
      }
    } else if (c == 0x22 && cell.isEmpty) {
      quoted = true;
    } else if (c == d) {
      row.add(cell.toString());
      cell.clear();
    } else if (c == 0x0A || c == 0x0D) {
      if (c == 0x0D && i + 1 < text.length && text.codeUnitAt(i + 1) == 0x0A) i++;
      row.add(cell.toString());
      cell.clear();
      if (row.any((v) => v.trim().isNotEmpty)) rows.add(row);
      row = <String>[];
    } else {
      cell.writeCharCode(c);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    if (row.any((v) => v.trim().isNotEmpty) && rows.length < maxRows) rows.add(row);
  }
  return rows;
}

// -----------------------------------------------------------------------------
// M3U and plain text
// -----------------------------------------------------------------------------

List<ImportedPlaylist> _parseM3u(String text) {
  final entries = <ImportEntry>[];
  String? pendingInfo;
  Duration? pendingDuration;
  var name = '';
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (entries.length >= kMaxImportTracks) break;
    if (line.isEmpty) continue;
    if (line.startsWith('#PLAYLIST:')) {
      name = line.substring(10);
    } else if (line.startsWith('#EXTINF:')) {
      final comma = line.indexOf(',');
      if (comma < 0) continue;
      pendingDuration = parseLooseDuration(line.substring(8, comma).split(' ').first,
          millisecondsIfLarge: false);
      pendingInfo = line.substring(comma + 1);
    } else if (!line.startsWith('#')) {
      // The #EXTINF text if any, otherwise the file name.
      final info = pendingInfo ?? _baseName(Uri.decodeFull(line));
      final entry = _lineEntry(info, duration: pendingDuration);
      if (entry != null) entries.add(entry);
      pendingInfo = null;
      pendingDuration = null;
    }
  }
  if (entries.isEmpty) return const [];
  return [ImportedPlaylist(name: importPlaylistName(name, fallback: ''), entries: entries)];
}

List<ImportedPlaylist> _parseLines(String text) {
  final entries = <ImportEntry>[];
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    if (entries.length >= kMaxImportTracks) break;
    final line = raw.trim();
    // Links and headings of a shared text are not songs.
    if (line.isEmpty || line.contains('://') || line.startsWith('#')) continue;
    final entry = _lineEntry(line);
    if (entry != null) entries.add(entry);
  }
  if (entries.isEmpty) return const [];
  return [ImportedPlaylist(name: '', entries: entries)];
}

/// "1. Title — Artist" (Osound's shared text), "Artist - Title" (most
/// lists and M3U files), or just a title. Which side is the artist is a
/// guess for " - ": the matcher tries both ways ([ImportEntry.looseOrder]).
ImportEntry? _lineEntry(String line, {Duration? duration}) {
  final text = line.replaceFirst(RegExp(r'^\d{1,5}[.)]\s+'), '').trim();
  if (text.length < 2) return null;
  for (final (separator, titleFirst) in [(' — ', true), (' – ', false), (' - ', false)]) {
    final i = text.indexOf(separator);
    if (i > 0) {
      final left = text.substring(0, i);
      final right = text.substring(i + separator.length);
      final entry = importEntry(
        title: titleFirst ? left : right,
        artist: titleFirst ? right : left,
        duration: duration,
      );
      return entry?.withLooseOrder(!titleFirst);
    }
  }
  return importEntry(title: text, duration: duration);
}

// -----------------------------------------------------------------------------
// JSON
// -----------------------------------------------------------------------------

const _jsonTitleKeys = ['trackName', 'title', 'name', 'track', 'song', 'songName', 'trackTitle'];
const _jsonArtistKeys = ['artistName', 'artist', 'artists', 'artistNames', 'performer', 'creator'];
const _jsonAlbumKeys = ['albumName', 'album', 'albumTitle'];
const _jsonDurationKeys = ['durationMs', 'duration_ms', 'duration', 'length'];
const _jsonListKeys = ['items', 'tracks', 'songs', 'trackList', 'entries', 'data'];

List<ImportedPlaylist> _parseJson(String text, String name) {
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    return const [];
  }
  final found = <ImportedPlaylist>[];
  _collectJson(json, name, found, 0);
  return found;
}

/// Walks the JSON looking for lists of songs. A map with a name and a
/// list of songs is a playlist; a bare list of songs takes [name].
void _collectJson(Object? node, String name, List<ImportedPlaylist> out, int depth) {
  if (depth > 8 || out.length >= kMaxImportPlaylists) return;
  if (node is List) {
    final entries = _jsonEntries(node);
    if (entries.isNotEmpty) {
      out.add(ImportedPlaylist(name: name, entries: entries));
      return;
    }
    for (final item in node.take(kMaxImportPlaylists)) {
      _collectJson(item, name, out, depth + 1);
    }
  } else if (node is Map) {
    final ownName = node['name'] ?? node['title'] ?? node['playlistName'];
    final listName = ownName is String ? importPlaylistName(ownName, fallback: name) : name;
    for (final key in _jsonListKeys) {
      final list = node[key];
      if (list is Map && list['data'] is List) {
        _collectJson(list['data'], listName, out, depth + 1);
        return;
      }
      if (list is List) {
        final before = out.length;
        _collectJson(list, listName, out, depth + 1);
        if (out.length > before) return;
      }
    }
    for (final value in node.values) {
      if (value is List || value is Map) _collectJson(value, name, out, depth + 1);
    }
  }
}

List<ImportEntry> _jsonEntries(List list) {
  final entries = <ImportEntry>[];
  for (final item in list.take(kMaxImportTracks)) {
    if (item is! Map) return const [];
    // Spotify account data: {"track": {"trackName", "artistName", …}}.
    final song = item['track'] is Map ? item['track'] as Map : item;
    final title = _firstString(song, _jsonTitleKeys);
    final artist = _artistText(_firstValue(song, _jsonArtistKeys));
    // A song has a title and an artist: this keeps lists of playlists or
    // artists from being taken as songs.
    if (title == null || artist.isEmpty) {
      if (entries.isEmpty) return const [];
      continue;
    }
    final album = _firstValue(song, _jsonAlbumKeys);
    final entry = importEntry(
      title: title,
      artist: artist,
      album: album is Map ? (album['name'] ?? album['title']) : album,
      duration: parseLooseDuration(_firstValue(song, _jsonDurationKeys)),
    );
    if (entry != null) entries.add(entry);
  }
  return entries;
}

Object? _firstValue(Map map, List<String> keys) {
  for (final k in keys) {
    if (map[k] != null) return map[k];
  }
  return null;
}

String? _firstString(Map map, List<String> keys) {
  for (final k in keys) {
    final v = map[k];
    if (v is String && v.trim().isNotEmpty) return v;
  }
  return null;
}

/// "A", ["A", "B"], [{"name": "A"}], {"name": "A"} → "A, B".
String _artistText(Object? raw) {
  if (raw is String) return raw;
  if (raw is Map) return _artistText(raw['name'] ?? raw['title']);
  if (raw is List) {
    return raw.take(5).map(_artistText).where((a) => a.isNotEmpty).join(', ');
  }
  return '';
}

// -----------------------------------------------------------------------------
// Apple Music / iTunes XML (property list)
// -----------------------------------------------------------------------------

List<ImportedPlaylist> _parsePlist(String text, String name) {
  final root = parsePlist(text);
  if (root is! Map) return const [];
  final tracks = root['Tracks'];
  final lists = root['Playlists'];
  if (tracks is! Map || lists is! List) return const [];
  final found = <ImportedPlaylist>[];
  for (final list in lists.take(kMaxImportPlaylists)) {
    if (list is! Map || list['Playlist Items'] is! List) continue;
    // The whole library and smart lists Apple adds are skipped.
    if (list['Master'] == true || list['Distinguished Kind'] != null) continue;
    final entries = <ImportEntry>[];
    for (final item in (list['Playlist Items'] as List).take(kMaxImportTracks)) {
      final id = item is Map ? item['Track ID'] : null;
      final t = tracks['$id'];
      if (t is! Map) continue;
      final ms = t['Total Time'];
      final entry = importEntry(
        title: t['Name'],
        artist: t['Artist'] ?? t['Album Artist'],
        album: t['Album'],
        duration: ms is int ? Duration(milliseconds: ms) : null,
      );
      if (entry != null) entries.add(entry);
    }
    if (entries.isNotEmpty) {
      found.add(ImportedPlaylist(name: importPlaylistName(list['Name'], fallback: name), entries: entries));
    }
  }
  return found;
}

/// Minimal XML property list reader: dict, array, string, integer, real,
/// true, false, date (as text). Null when the text isn't one.
Object? parsePlist(String text) {
  final tokens = RegExp(r'<(/?)(\w+)\s*(/?)>([^<]*)').allMatches(text).toList();
  var i = 0;

  String unescape(String s) => s
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAllMapped(RegExp(r'&#(\d{1,6});'), (m) {
        final code = int.parse(m.group(1)!);
        return code > 0x1F && code <= 0x10FFFF ? String.fromCharCode(code) : ' ';
      })
      .replaceAll('&amp;', '&');

  Object? value(int depth) {
    if (depth > 20) throw const FormatException('too deep');
    while (i < tokens.length) {
      final t = tokens[i++];
      final closing = t.group(1) == '/';
      final tag = t.group(2)!;
      final selfClosing = t.group(3) == '/';
      final body = t.group(4)!;
      if (closing) return _end;
      switch (tag) {
        case 'plist':
          continue;
        case 'true':
          if (!selfClosing) i++;
          return true;
        case 'false':
          if (!selfClosing) i++;
          return false;
        case 'string' || 'date' || 'data' || 'key':
          if (selfClosing) return '';
          i++; // closing tag
          return tag == 'key' ? _Key(unescape(body)) : unescape(body);
        case 'integer':
          i++;
          return int.tryParse(body.trim());
        case 'real':
          i++;
          return double.tryParse(body.trim());
        case 'array':
          if (selfClosing) return <Object?>[];
          final list = <Object?>[];
          for (;;) {
            final v = value(depth + 1);
            if (identical(v, _end)) return list;
            list.add(v);
          }
        case 'dict':
          if (selfClosing) return <String, Object?>{};
          final map = <String, Object?>{};
          for (;;) {
            final k = value(depth + 1);
            if (identical(k, _end) || k is! _Key) return map;
            final v = value(depth + 1);
            if (identical(v, _end)) return map;
            map[k.name] = v;
          }
        default:
          continue;
      }
    }
    return _end;
  }

  try {
    final v = value(0);
    return identical(v, _end) ? null : v;
  } on FormatException {
    return null;
  }
}

const Object _end = Object();

class _Key {
  const _Key(this.name);
  final String name;
}
