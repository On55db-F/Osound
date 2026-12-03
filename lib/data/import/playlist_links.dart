// =============================================================================
// Importing a public playlist from its link, with no account and no sign-in.
//
//  - YouTube Music / YouTube: read through InnerTube, like the rest of
//    Osound (the songs are already Osound tracks).
//  - Deezer: Deezer's public API (api.deezer.com), which serves public
//    playlists to anyone.
//  - Spotify: the public embed page of the playlist (the player websites
//    show), read once. Spotify limits it to the first 100 songs; longer
//    playlists go through an export file instead (README).
//  - Apple Music: the public web page of the playlist (its song list is in
//    the page for search engines), read once.
//
// Only public pages anyone can open are read; nothing is signed in,
// bypassed or read repeatedly. One request per link (a few more for long
// Deezer and YouTube playlists, page by page), only when the user asks, and
// only to the service in the link. Only titles, artists, albums and
// durations are kept; the songs are then found with the search
// (track_matcher.dart).
// =============================================================================

import 'dart:convert';

import 'package:dio/dio.dart';

import '../../core/http.dart';
import '../sources/music_source.dart';
import 'imported_playlist.dart';
import 'playlist_file_parsers.dart' show parseLooseDuration;

enum PlaylistService { youtube, deezer, spotify, appleMusic }

class PlaylistLink {
  const PlaylistLink(this.service, this.uri, {this.id});

  final PlaylistService service;
  final Uri uri;

  /// Playlist id when the link has it (null for short links, resolved when
  /// fetching).
  final String? id;

  /// Shown before the import: the only site Osound will contact.
  String get host => switch (service) {
        PlaylistService.youtube => 'music.youtube.com',
        PlaylistService.deezer => 'deezer.com',
        PlaylistService.spotify => 'open.spotify.com',
        PlaylistService.appleMusic => 'music.apple.com',
      };
}

/// Short links that redirect to a playlist (followed once, to an allowed
/// site only).
const _shortHosts = {'link.deezer.com', 'deezer.page.link', 'spotify.link'};

/// The first playlist link in [text]; null if there is none Osound reads.
PlaylistLink? parsePlaylistLink(String text) {
  final spotifyUri = RegExp(r'spotify:playlist:([A-Za-z0-9]{10,40})').firstMatch(text);
  if (spotifyUri != null) {
    final id = spotifyUri.group(1)!;
    return PlaylistLink(PlaylistService.spotify,
        Uri.https('open.spotify.com', '/playlist/$id'), id: id);
  }
  for (final m in RegExp(r'https?://[^\s<>"]+').allMatches(text)) {
    final uri = Uri.tryParse(m.group(0)!);
    if (uri == null) continue;
    final link = _classify(uri);
    if (link != null) return link;
  }
  return null;
}

PlaylistLink? _classify(Uri uri) {
  final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^(www|m)\.'), '');
  final segments = uri.pathSegments;
  switch (host) {
    case 'music.youtube.com' || 'youtube.com' || 'youtu.be':
      final list = uri.queryParameters['list'];
      if (list == null || !RegExp(r'^[A-Za-z0-9_-]{10,64}$').hasMatch(list)) return null;
      // Radios ("RD…") are generated per listener, not playlists.
      if (list.startsWith('RD')) return null;
      return PlaylistLink(PlaylistService.youtube, uri, id: list);
    case 'deezer.com':
      final i = segments.indexOf('playlist');
      if (i < 0 || i + 1 >= segments.length) return null;
      final id = segments[i + 1];
      if (!RegExp(r'^\d{1,20}$').hasMatch(id)) return null;
      return PlaylistLink(PlaylistService.deezer, uri, id: id);
    case 'open.spotify.com':
      final i = segments.indexOf('playlist');
      if (i < 0 || i + 1 >= segments.length) return null;
      final id = segments[i + 1];
      if (!RegExp(r'^[A-Za-z0-9]{10,40}$').hasMatch(id)) return null;
      return PlaylistLink(PlaylistService.spotify, uri, id: id);
    case 'music.apple.com':
      if (!segments.contains('playlist')) return null;
      final id = segments.last;
      if (!RegExp(r'^pl\.[A-Za-z0-9._-]{4,80}$').hasMatch(id)) return null;
      return PlaylistLink(PlaylistService.appleMusic,
          uri.replace(scheme: 'https', query: '', fragment: ''), id: id);
    default:
      if (_shortHosts.contains(host)) {
        final service =
            host.contains('deezer') ? PlaylistService.deezer : PlaylistService.spotify;
        return PlaylistLink(service, uri.replace(scheme: 'https'));
      }
      return null;
  }
}

class PlaylistLinkException implements Exception {
  const PlaylistLinkException(this.reason);

  /// notFound: private, deleted or not a playlist; network: unreachable.
  final PlaylistLinkError reason;

  @override
  String toString() => 'PlaylistLinkException(${reason.name})';
}

enum PlaylistLinkError { notFound, network }

class PlaylistLinkImporter {
  PlaylistLinkImporter(this._source, {Dio? dio})
      : _dio = dio ??
            createSharedDio(BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 20),
              responseType: ResponseType.plain,
              // A plain browser identity: the pages are the public ones
              // any browser gets.
              headers: {
                'User-Agent':
                    'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Mobile Safari/537.36',
                'Accept-Language': 'en',
              },
            ));

  final MusicSource _source;
  final Dio _dio;

  /// Pages bigger than this are not read.
  static const _maxPageBytes = 8 * 1024 * 1024;

  /// Deezer pages of 100 songs read at most (= [kMaxImportTracks]).
  static const _maxDeezerPages = 50;

  Future<ImportedPlaylist> fetch(PlaylistLink link) async {
    try {
      final resolved = link.id == null ? await _followShortLink(link) : link;
      final playlist = switch (resolved.service) {
        PlaylistService.youtube => await _youtube(resolved.id!),
        PlaylistService.deezer => await _deezer(resolved.id!),
        PlaylistService.spotify => await _spotify(resolved.id!),
        PlaylistService.appleMusic => await _apple(resolved.uri),
      };
      if (playlist == null || playlist.entries.isEmpty) {
        throw const PlaylistLinkException(PlaylistLinkError.notFound);
      }
      return playlist;
    } on PlaylistLinkException {
      rethrow;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw PlaylistLinkException(status != null && status >= 400 && status < 500
          ? PlaylistLinkError.notFound
          : PlaylistLinkError.network);
    } on FormatException {
      throw const PlaylistLinkException(PlaylistLinkError.notFound);
    }
  }

  Future<String> _get(Uri uri) async {
    final response = await _dio.getUri<String>(uri);
    final text = response.data ?? '';
    if (text.length > _maxPageBytes) {
      throw const PlaylistLinkException(PlaylistLinkError.notFound);
    }
    return text;
  }

  Future<PlaylistLink> _followShortLink(PlaylistLink link) async {
    final response = await _dio.getUri<String>(link.uri,
        options: Options(followRedirects: true, maxRedirects: 3));
    final target = _classify(response.realUri);
    // Pages that redirect with a script instead of HTTP: the first known
    // link in the page.
    final resolved = target ?? parsePlaylistLink(response.data ?? '');
    if (resolved == null || resolved.id == null) {
      throw const PlaylistLinkException(PlaylistLinkError.notFound);
    }
    return resolved;
  }

  Future<ImportedPlaylist?> _youtube(String id) async {
    final result = await _source.playlist(id);
    return ImportedPlaylist(
      name: importPlaylistName(result.name),
      entries: [for (final t in result.tracks.take(kMaxImportTracks)) ImportEntry.ofTrack(t)],
    );
  }

  Future<ImportedPlaylist?> _deezer(String id) async {
    DeezerPage? page =
        parseDeezerPlaylist(await _get(Uri.https('api.deezer.com', '/playlist/$id')));
    if (page == null) return null;
    final name = page.name ?? '';
    final entries = [...page.entries];
    var next = page.next;
    // Long playlists: the first answer may stop before the end without a
    // "next" link; the rest is read from the tracks pages.
    final total = page.total ?? 0;
    if (next == null && total > entries.length && entries.length >= 25) {
      next = Uri.https('api.deezer.com', '/playlist/$id/tracks',
          {'index': '${entries.length}', 'limit': '100'});
    }
    for (var i = 0;
        next != null && i < _maxDeezerPages && entries.length < kMaxImportTracks;
        i++) {
      // Only Deezer's own API pages are followed.
      if (next.host != 'api.deezer.com' || next.scheme != 'https') break;
      page = parseDeezerTracksPage(await _get(next));
      if (page == null || page.entries.isEmpty) break;
      entries.addAll(page.entries);
      next = page.next;
    }
    return ImportedPlaylist(name: name, entries: entries);
  }

  Future<ImportedPlaylist?> _spotify(String id) async =>
      parseSpotifyEmbed(await _get(Uri.https('open.spotify.com', '/embed/playlist/$id')));

  Future<ImportedPlaylist?> _apple(Uri uri) async => parseAppleMusicPage(await _get(uri));
}

// -----------------------------------------------------------------------------
// Page parsers (pure functions: tested without network)
// -----------------------------------------------------------------------------

typedef DeezerPage = ({String? name, List<ImportEntry> entries, Uri? next, int? total});

/// api.deezer.com/playlist/{id}: {"title", "tracks": {"data": [...], "next"}}.
DeezerPage? parseDeezerPlaylist(String body) {
  final json = _jsonMap(body);
  if (json == null || json['error'] != null) return null;
  final tracks = json['tracks'];
  if (tracks is! Map) return null;
  final page = _deezerTracks(tracks);
  final total = json['nb_tracks'];
  return (
    name: importPlaylistName(json['title']),
    entries: page.entries,
    next: page.next,
    total: total is int ? total : null,
  );
}

/// Following pages: {"data": [...], "next"}.
DeezerPage? parseDeezerTracksPage(String body) {
  final json = _jsonMap(body);
  if (json == null || json['error'] != null) return null;
  final page = _deezerTracks(json);
  return (name: null, entries: page.entries, next: page.next, total: null);
}

({List<ImportEntry> entries, Uri? next}) _deezerTracks(Map tracks) {
  final data = tracks['data'];
  final entries = <ImportEntry>[];
  if (data is List) {
    for (final t in data.take(kMaxImportTracks)) {
      if (t is! Map) continue;
      final artist = t['artist'];
      final album = t['album'];
      final seconds = t['duration'];
      final entry = importEntry(
        title: t['title'],
        artist: artist is Map ? artist['name'] : null,
        album: album is Map ? album['title'] : null,
        duration: seconds is int ? Duration(seconds: seconds) : null,
      );
      if (entry != null) entries.add(entry);
    }
  }
  final next = tracks['next'];
  return (entries: entries, next: next is String ? Uri.tryParse(next) : null);
}

/// open.spotify.com/embed/playlist/{id}: the page's __NEXT_DATA__ JSON,
/// props.pageProps.state.data.entity = {"name", "trackList": [{"title",
/// "subtitle" (artists), "duration" (ms)}]}.
ImportedPlaylist? parseSpotifyEmbed(String html) {
  final m = RegExp(r'<script id="__NEXT_DATA__"[^>]*>(.*?)</script>', dotAll: true)
      .firstMatch(html);
  if (m == null) return null;
  final json = _jsonMap(m.group(1)!);
  final entity = _dig(json, ['props', 'pageProps', 'state', 'data', 'entity']);
  if (entity is! Map || entity['trackList'] is! List) return null;
  final entries = <ImportEntry>[];
  for (final t in (entity['trackList'] as List).take(kMaxImportTracks)) {
    if (t is! Map) continue;
    final ms = t['duration'];
    final entry = importEntry(
      title: t['title'],
      artist: t['subtitle'],
      duration: ms is int ? Duration(milliseconds: ms) : null,
    );
    if (entry != null) entries.add(entry);
  }
  return ImportedPlaylist(
    name: importPlaylistName(entity['name'] ?? entity['title']),
    entries: entries,
  );
}

/// music.apple.com playlist page: the name from its schema.org data, the
/// songs (title, artistName, duration in ms) from its "serialized-server-
/// data" JSON. Falls back to the schema.org list (no artists) if needed.
ImportedPlaylist? parseAppleMusicPage(String html) {
  final schema = RegExp(
    r'''<script[^>]*id="?schema:music-playlist"?[^>]*>(.*?)</script>''',
    dotAll: true,
  ).firstMatch(html);
  final schemaJson = schema == null ? null : _jsonMap(schema.group(1)!);
  final name = importPlaylistName(schemaJson?['name']);

  final entries = <ImportEntry>[];
  final server = RegExp(
    r'''<script[^>]*id="?serialized-server-data"?[^>]*>(.*?)</script>''',
    dotAll: true,
  ).firstMatch(html);
  if (server != null) {
    Object? json;
    try {
      json = jsonDecode(server.group(1)!);
    } on FormatException {
      json = null;
    }
    final seen = <String>{};
    _walkApple(json, (song) {
      final ms = song['duration'];
      final entry = importEntry(
        title: song['title'],
        artist: song['artistName'],
        album: song['albumName'] ?? song['collectionName'],
        duration: ms is int ? Duration(milliseconds: ms) : null,
      );
      if (entry != null && entries.length < kMaxImportTracks && seen.add(entry.label)) {
        entries.add(entry);
      }
    }, 0);
  }
  if (entries.isEmpty && schemaJson?['track'] is List) {
    for (final t in (schemaJson!['track'] as List).take(kMaxImportTracks)) {
      if (t is! Map) continue;
      final entry = importEntry(
        title: t['name'],
        duration: parseLooseDuration(t['duration']),
      );
      if (entry != null) entries.add(entry);
    }
  }
  if (entries.isEmpty) return null;
  return ImportedPlaylist(name: name, entries: entries);
}

/// Every object with a title, an artistName and a duration (a song row).
void _walkApple(Object? node, void Function(Map) onSong, int depth) {
  if (depth > 25) return;
  if (node is Map) {
    if (node['title'] is String && node['artistName'] is String && node['duration'] is int) {
      onSong(node);
      return;
    }
    for (final v in node.values) {
      _walkApple(v, onSong, depth + 1);
    }
  } else if (node is List) {
    for (final v in node) {
      _walkApple(v, onSong, depth + 1);
    }
  }
}

Map? _jsonMap(String text) {
  try {
    final json = jsonDecode(text);
    return json is Map ? json : null;
  } on FormatException {
    return null;
  }
}

Object? _dig(Object? node, List<String> path) {
  for (final key in path) {
    if (node is! Map) return null;
    node = node[key];
  }
  return node;
}
