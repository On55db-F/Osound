// =============================================================================
// Parsers for InnerTube JSON responses.
//
// Robustness strategy: rather than following an exact JSON path
// (contents.tabbedSearchResultsRenderer.tabs[0]...), which changes often, we
// walk the tree recursively looking for the "renderers" we care about
// (musicResponsiveListItemRenderer, playlistPanelVideoRenderer).
// If YouTube reorganizes the containers, parsing keeps working.
//
// All these functions are top-level and pure: they run in a separate
// isolate (Isolate.run) so they never block the UI thread.
// =============================================================================

import 'dart:convert';

import '../../../core/errors.dart';
import '../../../audio/audio_quality.dart';
import '../../models/track.dart';

/// Parsing result that can be sent between isolates (simple types).
typedef TrackList = List<Track>;

// -----------------------------------------------------------------------------
// Generic helpers
// -----------------------------------------------------------------------------

/// Recursively walks [node] and calls [onMatch] for each object that has
/// the key [key].
void _walk(Object? node, String key, void Function(Map<String, dynamic>) onMatch) {
  if (node is Map<String, dynamic>) {
    final match = node[key];
    if (match is Map<String, dynamic>) {
      onMatch(match);
      return; // no need to descend into a renderer already found
    }
    for (final value in node.values) {
      _walk(value, key, onMatch);
    }
  } else if (node is List) {
    for (final value in node) {
      _walk(value, key, onMatch);
    }
  }
}

/// Reads an "a.b.0.c" path in a JSON structure, null if missing.
Object? _path(Object? node, String path) {
  Object? current = node;
  for (final segment in path.split('.')) {
    if (current is Map) {
      current = current[segment];
    } else if (current is List) {
      final i = int.tryParse(segment);
      if (i == null || i < 0 || i >= current.length) return null;
      current = current[i];
    } else {
      return null;
    }
  }
  return current;
}

/// Concatenates the "runs" of an InnerTube text object.
String _runsText(Object? textObject) {
  final runs = _path(textObject, 'runs');
  if (runs is List) {
    return runs.map((r) => (r is Map ? r['text'] : null) ?? '').join();
  }
  final simple = _path(textObject, 'simpleText');
  return simple is String ? simple : '';
}

/// Picks the largest thumbnail from a "thumbnails" list.
String? _bestThumbnail(Object? node) {
  String? best;
  _walkThumbnails(node, (list) {
    if (list.isNotEmpty) {
      final last = list.last;
      if (last is Map && last['url'] is String) best ??= last['url'] as String;
    }
  });
  return best;
}

void _walkThumbnails(Object? node, void Function(List) onList) {
  if (node is Map) {
    final t = node['thumbnails'];
    if (t is List) {
      onList(t);
      return;
    }
    for (final v in node.values) {
      _walkThumbnails(v, onList);
    }
  } else if (node is List) {
    for (final v in node) {
      _walkThumbnails(v, onList);
    }
  }
}

final _durationRegex = RegExp(r'^(?:(\d+):)?(\d{1,2}):(\d{2})$');

/// "3:45" or "1:02:03" -> Duration.
Duration? parseDurationText(String? text) {
  if (text == null) return null;
  final m = _durationRegex.firstMatch(text.trim());
  if (m == null) return null;
  final h = int.tryParse(m.group(1) ?? '0') ?? 0;
  final min = int.parse(m.group(2)!);
  final s = int.parse(m.group(3)!);
  return Duration(hours: h, minutes: min, seconds: s);
}

Map<String, dynamic> _decode(String body) {
  try {
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const ParseException('JSON response is not an object');
  } on FormatException catch (e) {
    throw ParseException('JSON invalide', e);
  }
}

// -----------------------------------------------------------------------------
// YouTube Music search (WEB_REMIX client)
// -----------------------------------------------------------------------------

/// Parses the /youtubei/v1/search response ("Songs" filter).
TrackList parseSearchResponse(String body) {
  final json = _decode(body);
  final tracks = <Track>[];
  final seen = <String>{};

  _walk(json, 'musicResponsiveListItemRenderer', (item) {
    final track = _parseResponsiveListItem(item);
    if (track != null && seen.add(track.id)) tracks.add(track);
  });

  return tracks;
}

Track? _parseResponsiveListItem(Map<String, dynamic> item) {
  // The video id can be in several places depending on the version.
  final videoId = (_path(item, 'playlistItemData.videoId') ??
      _path(item,
          'overlay.musicItemThumbnailOverlayRenderer.content.musicPlayButtonRenderer.playNavigationEndpoint.watchEndpoint.videoId')) as String?;
  if (videoId == null) return null; // artist, album, playlist…: skipped

  final columns = item['flexColumns'];
  if (columns is! List || columns.isEmpty) return null;

  String columnText(int i) => i < columns.length
      ? _runsText(_path(columns[i], 'musicResponsiveListItemFlexColumnRenderer.text'))
      : '';

  final title = columnText(0);

  // Column 2: "Artist • Album • 3:45" (the " • " separators are runs).
  final secondRuns =
      _path(columns.length > 1 ? columns[1] : null, 'musicResponsiveListItemFlexColumnRenderer.text.runs');
  final parts = <String>[];
  if (secondRuns is List) {
    final buffer = StringBuffer();
    for (final run in secondRuns) {
      final text = (run is Map ? run['text'] as String? : null) ?? '';
      if (text.trim() == '•') {
        parts.add(buffer.toString().trim());
        buffer.clear();
      } else {
        buffer.write(text);
      }
    }
    if (buffer.isNotEmpty) parts.add(buffer.toString().trim());
  }

  Duration? duration;
  if (parts.isNotEmpty) {
    duration = parseDurationText(parts.last);
    if (duration != null) parts.removeLast();
  }
  // The duration is sometimes in fixedColumns.
  duration ??= parseDurationText(_runsText(
      _path(item, 'fixedColumns.0.musicResponsiveListItemFixedColumnRenderer.text')));

  // The first segment may be the type ("Titre", "Song"): it is removed
  // if it isn't a link (heuristic, to adjust depending on the language).
  if (parts.length >= 3) parts.removeAt(0);

  return Track(
    id: videoId,
    title: title.isEmpty ? 'Sans titre' : title,
    artist: parts.isNotEmpty ? parts.first : 'Artiste inconnu',
    album: parts.length > 1 ? parts[1] : null,
    thumbnailUrl: _bestThumbnail(item['thumbnail']),
    duration: duration,
  );
}

// -----------------------------------------------------------------------------
// Playlist (/youtubei/v1/browse with browseId "VL<playlistId>")
// -----------------------------------------------------------------------------

/// One page of a playlist: its name (first page only), its songs, and the
/// token of the next page if any.
typedef PlaylistPage = ({String? name, TrackList tracks, String? continuation});

PlaylistPage parsePlaylistBrowseResponse(String body) {
  final json = _decode(body);
  final tracks = <Track>[];
  final seen = <String>{};
  _walk(json, 'musicResponsiveListItemRenderer', (item) {
    final track = _parseResponsiveListItem(item);
    if (track != null && seen.add(track.id)) tracks.add(track);
  });

  String? name;
  for (final header in const [
    'musicResponsiveHeaderRenderer',
    'musicDetailHeaderRenderer',
    'musicEditablePlaylistDetailHeaderRenderer',
  ]) {
    _walk(json, header, (h) {
      final text = _runsText(h['title']);
      if (name == null && text.isNotEmpty) name = text;
    });
    if (name != null) break;
  }

  String? continuation;
  _walk(json, 'nextContinuationData', (c) => continuation ??= c['continuation'] as String?);
  _walk(json, 'continuationCommand', (c) => continuation ??= c['token'] as String?);
  return (name: name, tracks: tracks, continuation: continuation);
}

// -----------------------------------------------------------------------------
// Radio / similar tracks (/youtubei/v1/next with playlistId "RDAMVM<id>")
// -----------------------------------------------------------------------------

TrackList parseNextResponse(String body) {
  final json = _decode(body);
  final tracks = <Track>[];
  final seen = <String>{};

  _walk(json, 'playlistPanelVideoRenderer', (item) {
    final id = item['videoId'] as String?;
    if (id == null || !seen.add(id)) return;
    final byline = _runsText(item['longBylineText'] ?? item['shortBylineText']);
    final bylineParts = byline.split(' • ').map((s) => s.trim()).toList();
    tracks.add(Track(
      id: id,
      title: _runsText(item['title']),
      artist: bylineParts.isNotEmpty && bylineParts.first.isNotEmpty
          ? bylineParts.first
          : 'Artiste inconnu',
      album: bylineParts.length > 1 ? bylineParts[1] : null,
      thumbnailUrl: _bestThumbnail(item['thumbnail']),
      duration: parseDurationText(_runsText(item['lengthText'])),
    ));
  });

  return tracks;
}

// -----------------------------------------------------------------------------
// Player (/youtubei/v1/player): extracting the best audio stream
// -----------------------------------------------------------------------------

/// Audio format data, sendable between isolates.
class AudioFormatInfo {
  const AudioFormatInfo({
    required this.url,
    required this.mimeType,
    required this.bitrate,
    this.expiresAt,
    this.loudnessDb,
  });

  final String url;
  final String mimeType;
  final int bitrate;
  final DateTime? expiresAt;
  final double? loudnessDb;

  AudioFormatInfo withLoudness(double? db) => AudioFormatInfo(
      url: url, mimeType: mimeType, bitrate: bitrate, expiresAt: expiresAt, loudnessDb: db);
}

/// Player parsing result: either a format, or a failure reason.
class PlayerParseResult {
  const PlayerParseResult({this.format, this.failureReason, this.visitorData});

  final AudioFormatInfo? format;
  final String? failureReason;
  final String? visitorData;
}

/// Picks the audio stream for [quality] (audio/audio_quality.dart).
///
/// AAC/MP4 (itag 140…) is preferred at equal quality because:
///  - iOS (AVPlayer) does NOT play WebM/Opus ([allowWebm] false there);
///  - AAC is hardware-decoded on almost every phone
///    (less CPU = less battery).
/// Also reads the track's loudness (volume normalization).
PlayerParseResult parsePlayerResponse(
  String body, {
  AudioQuality quality = AudioQuality.high,
  bool allowWebm = false,
}) {
  final json = _decode(body);
  final visitorData = _path(json, 'responseContext.visitorData') as String?;

  final status = _path(json, 'playabilityStatus.status') as String?;
  if (status != 'OK') {
    final reason = _path(json, 'playabilityStatus.reason') as String? ?? status ?? 'inconnu';
    return PlayerParseResult(failureReason: reason, visitorData: visitorData);
  }

  final formats = _path(json, 'streamingData.adaptiveFormats');
  if (formats is! List) {
    return PlayerParseResult(failureReason: 'Aucun streamingData', visitorData: visitorData);
  }

  final candidates = <AudioFormatInfo>[];
  for (final f in formats) {
    if (f is! Map) continue;
    final mime = f['mimeType'] as String? ?? '';
    final url = f['url'] as String?;
    // "signatureCipher" formats require deciphering the player's JS:
    // they are skipped (the youtube_explode fallback handles them).
    if (!mime.startsWith('audio/') || url == null) continue;
    final uri = Uri.tryParse(url);
    final expire = int.tryParse(uri?.queryParameters['expire'] ?? '');
    candidates.add(AudioFormatInfo(
      url: url,
      mimeType: mime,
      bitrate: (f['bitrate'] as num?)?.toInt() ?? 0,
      loudnessDb: (f['loudnessDb'] as num?)?.toDouble(),
      expiresAt: expire != null
          ? DateTime.fromMillisecondsSinceEpoch(expire * 1000)
          : null,
    ));
  }

  if (candidates.isEmpty) {
    return PlayerParseResult(failureReason: 'Aucun format audio direct', visitorData: visitorData);
  }

  final picked = pickAudioFormat(
    candidates,
    mime: (c) => c.mimeType,
    bitrate: (c) => c.bitrate,
    quality: quality,
    allowWebm: allowWebm,
  );
  final trackLoudness =
      (_path(json, 'playerConfig.audioConfig.loudnessDb') as num?)?.toDouble();
  return PlayerParseResult(
    format: picked.withLoudness(picked.loudnessDb ?? trackLoudness),
    visitorData: visitorData,
  );
}

/// Parser of /player for [choice], sendable to an isolate (captures only the
/// choice).
PlayerParseResult Function(String) playerParserFor(FormatChoice choice) =>
    (body) => parsePlayerResponse(body,
        quality: choice.quality, allowWebm: choice.allowWebm);

/// Reads `responseContext.visitorData` from any InnerTube response
/// (used with the `visitor_id` endpoint). Null if absent.
String? parseVisitorData(String body) {
  final json = jsonDecode(body);
  final value = _path(json, 'responseContext.visitorData');
  return value is String && value.isNotEmpty ? value : null;
}
