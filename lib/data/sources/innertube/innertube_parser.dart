// =============================================================================
// Parseurs des réponses JSON InnerTube.
//
// Stratégie de robustesse : plutôt que de suivre un chemin JSON exact
// (contents.tabbedSearchResultsRenderer.tabs[0]...), qui change souvent, on
// parcourt l'arbre récursivement à la recherche des "renderers" qui nous
// intéressent (musicResponsiveListItemRenderer, playlistPanelVideoRenderer).
// Si YouTube réorganise les conteneurs, le parsing continue de fonctionner.
//
// Toutes ces fonctions sont top-level et pures : elles sont exécutées dans un
// isolate séparé (Isolate.run) pour ne jamais bloquer le thread UI.
// =============================================================================

import 'dart:convert';

import '../../../core/errors.dart';
import '../../models/track.dart';

/// Résultat de parsing transportable entre isolates (types simples).
typedef TrackList = List<Track>;

// -----------------------------------------------------------------------------
// Utilitaires génériques
// -----------------------------------------------------------------------------

/// Parcourt récursivement [node] et appelle [onMatch] pour chaque objet
/// possédant la clé [key].
void _walk(Object? node, String key, void Function(Map<String, dynamic>) onMatch) {
  if (node is Map<String, dynamic>) {
    final match = node[key];
    if (match is Map<String, dynamic>) {
      onMatch(match);
      return; // pas besoin de descendre dans un renderer déjà trouvé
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

/// Lit un chemin "a.b.0.c" dans une structure JSON, null si absent.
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

/// Concatène les "runs" d'un objet texte InnerTube.
String _runsText(Object? textObject) {
  final runs = _path(textObject, 'runs');
  if (runs is List) {
    return runs.map((r) => (r is Map ? r['text'] : null) ?? '').join();
  }
  final simple = _path(textObject, 'simpleText');
  return simple is String ? simple : '';
}

/// Prend la plus grande miniature d'une liste "thumbnails".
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

/// "3:45" ou "1:02:03" -> Duration.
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
    throw const ParseException('Réponse JSON non objet');
  } on FormatException catch (e) {
    throw ParseException('JSON invalide', e);
  }
}

// -----------------------------------------------------------------------------
// Recherche YouTube Music (client WEB_REMIX)
// -----------------------------------------------------------------------------

/// Parse la réponse de /youtubei/v1/search (filtre "Titres").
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
  // L'identifiant vidéo peut se trouver à plusieurs endroits selon la version.
  final videoId = (_path(item, 'playlistItemData.videoId') ??
      _path(item,
          'overlay.musicItemThumbnailOverlayRenderer.content.musicPlayButtonRenderer.playNavigationEndpoint.watchEndpoint.videoId')) as String?;
  if (videoId == null) return null; // artiste, album, playlist… : ignoré

  final columns = item['flexColumns'];
  if (columns is! List || columns.isEmpty) return null;

  String columnText(int i) => i < columns.length
      ? _runsText(_path(columns[i], 'musicResponsiveListItemFlexColumnRenderer.text'))
      : '';

  final title = columnText(0);

  // Colonne 2 : "Artiste • Album • 3:45" (les séparateurs " • " sont des runs).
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
  // La durée est parfois dans fixedColumns.
  duration ??= parseDurationText(_runsText(
      _path(item, 'fixedColumns.0.musicResponsiveListItemFixedColumnRenderer.text')));

  // Le premier segment peut être le type ("Titre", "Song") : on le retire
  // s'il n'est pas un lien (heuristique, à ajuster selon la langue).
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
// Radio / pistes similaires (/youtubei/v1/next avec playlistId "RDAMVM<id>")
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
// Player (/youtubei/v1/player) : extraction du meilleur flux audio
// -----------------------------------------------------------------------------

/// Données d'un format audio, transportables entre isolates.
class AudioFormatInfo {
  const AudioFormatInfo({
    required this.url,
    required this.mimeType,
    required this.bitrate,
    this.expiresAt,
  });

  final String url;
  final String mimeType;
  final int bitrate;
  final DateTime? expiresAt;
}

/// Résultat du parsing player : soit un format, soit une raison d'échec.
class PlayerParseResult {
  const PlayerParseResult({this.format, this.failureReason, this.visitorData});

  final AudioFormatInfo? format;
  final String? failureReason;
  final String? visitorData;
}

/// Sélectionne le meilleur flux audio.
///
/// [preferMp4] : on privilégie AAC/MP4 (itag 140…) car :
///  - iOS (AVPlayer) ne lit PAS le WebM/Opus ;
///  - l'AAC est décodé matériellement sur quasiment tous les téléphones
///    (moins de CPU = moins de batterie).
PlayerParseResult parsePlayerResponse(String body, {bool preferMp4 = true}) {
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
    // Les formats "signatureCipher" exigent de déchiffrer le JS du lecteur :
    // on les ignore (le fallback youtube_explode s'en charge).
    if (!mime.startsWith('audio/') || url == null) continue;
    final uri = Uri.tryParse(url);
    final expire = int.tryParse(uri?.queryParameters['expire'] ?? '');
    candidates.add(AudioFormatInfo(
      url: url,
      mimeType: mime,
      bitrate: (f['bitrate'] as num?)?.toInt() ?? 0,
      expiresAt: expire != null
          ? DateTime.fromMillisecondsSinceEpoch(expire * 1000)
          : null,
    ));
  }

  if (candidates.isEmpty) {
    return PlayerParseResult(failureReason: 'Aucun format audio direct', visitorData: visitorData);
  }

  final mp4 = candidates.where((c) => c.mimeType.startsWith('audio/mp4')).toList();
  final pool = preferMp4 && mp4.isNotEmpty ? mp4 : candidates;
  // Meilleur débit dans le pool retenu (AAC 128 kb/s en général).
  pool.sort((a, b) => b.bitrate.compareTo(a.bitrate));
  return PlayerParseResult(format: pool.first, visitorData: visitorData);
}
