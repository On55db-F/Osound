// =============================================================================
// Finding the Osound track for a song described by title and artist (files
// and links from other apps, songs from another phone's own files).
//
// One search per song, through the same source as the Search tab. The best
// result is kept only when its title and artist are close enough (words in
// common, accents and "(feat. …)", "- Remastered" and the like ignored) and
// its duration isn't far off; otherwise the song is reported as not found
// rather than replaced by something else.
//
// Light on battery and network: songs that already have a track need no
// request, at most [_parallel] searches run at once, and the import can be
// cancelled at any time (nothing more is sent).
// =============================================================================

import 'dart:async';

import '../models/track.dart';
import '../sources/music_source.dart';
import 'imported_playlist.dart';

class MatchProgress {
  const MatchProgress({required this.done, required this.total, required this.found});

  final int done;
  final int total;
  final int found;
}

class MatchResult {
  const MatchResult({required this.tracks, required this.missing});

  /// Found songs, in the playlist's order.
  final List<Track> tracks;

  /// Songs with no close enough match.
  final List<ImportEntry> missing;
}

class TrackMatcher {
  TrackMatcher(this._source);

  final MusicSource _source;

  /// Searches running at the same time.
  static const _parallel = 3;

  /// Below this score the best result is not the same song.
  static const minScore = 0.6;

  bool _cancelled = false;

  /// Stops after the searches already running.
  void cancel() => _cancelled = true;

  bool get cancelled => _cancelled;

  Future<MatchResult> matchAll(
    List<ImportEntry> entries, {
    void Function(MatchProgress)? onProgress,
  }) async {
    final found = List<Track?>.filled(entries.length, null);
    final pending = <int>[];
    for (var i = 0; i < entries.length; i++) {
      final known = entries[i].track;
      if (known != null) {
        found[i] = known;
      } else {
        pending.add(i);
      }
    }
    var done = entries.length - pending.length;
    var matched = done;
    void report() => onProgress?.call(
        MatchProgress(done: done, total: entries.length, found: matched));
    report();

    var next = 0;
    Future<void> worker() async {
      while (!_cancelled && next < pending.length) {
        final i = pending[next++];
        final track = await match(entries[i]);
        found[i] = track;
        done++;
        if (track != null) matched++;
        report();
      }
    }

    await Future.wait([for (var w = 0; w < _parallel; w++) worker()]);

    final tracks = <Track>[];
    final ids = <String>{};
    final missing = <ImportEntry>[];
    for (var i = 0; i < entries.length; i++) {
      final t = found[i];
      if (t == null) {
        missing.add(entries[i]);
      } else if (ids.add(t.id)) {
        tracks.add(t);
      }
    }
    return MatchResult(tracks: tracks, missing: missing);
  }

  /// The best close enough track for [entry], or null. Never throws: a
  /// failed search is a song not found.
  Future<Track?> match(ImportEntry entry) async {
    final artist = primaryArtist(entry.artist);
    final query = [cleanTitle(entry.title), artist].where((s) => s.isNotEmpty).join(' ');
    if (query.isEmpty) return null;
    final List<Track> results;
    try {
      results = await _source.search(query);
    } on Object {
      return null;
    }
    return bestMatch(entry, results);
  }
}

/// The result closest to [entry] when close enough (see [TrackMatcher]).
Track? bestMatch(ImportEntry entry, List<Track> results) {
  Track? best;
  var bestScore = TrackMatcher.minScore;
  for (final r in results.take(10)) {
    var s = matchScore(entry.title, entry.artist, r, duration: entry.duration);
    if (entry.looseOrder) {
      final swapped = matchScore(entry.artist, entry.title, r, duration: entry.duration);
      if (swapped > s) s = swapped;
    }
    if (s > bestScore) {
      bestScore = s;
      best = r;
    }
  }
  return best;
}

/// 0..1: how likely [candidate] is the song [title] by [artist].
double matchScore(String title, String artist, Track candidate, {Duration? duration}) {
  final wanted = _words(cleanTitle(title));
  if (wanted.isEmpty) return 0;
  final got = _words(cleanTitle(candidate.title));
  final titleScore = _overlap(wanted, got);

  final wantedArtists = _words(artist);
  final double artistScore;
  if (wantedArtists.isEmpty) {
    artistScore = 0.5; // unknown: neither for nor against
  } else {
    // The artist may be in the result's title ("Song (feat. X)").
    final gotArtists = _words('${candidate.artist} ${candidate.title}');
    artistScore = _overlap(_words(primaryArtist(artist)), gotArtists);
  }

  var score = titleScore * 0.6 + artistScore * 0.4;
  if (duration != null && candidate.duration != null) {
    final gap = (duration - candidate.duration!).inSeconds.abs();
    if (gap > 60 && gap > duration.inSeconds * 0.4) {
      score -= 0.5; // a loop, a medley, a full album…
    } else if (gap > 60) {
      score -= 0.3;
    } else if (gap > 15) {
      score -= 0.1;
    }
  }
  // Versions the source didn't ask for.
  for (final tag in const ['live', 'instrumental', 'acoustic', 'remix', 'demo']) {
    if (got.contains(tag) && !wanted.contains(tag)) score -= 0.15;
  }
  // Not the song at all.
  for (final tag in const ['karaoke', 'cover', 'loop', 'slowed', 'reverb', 'sped', 'nightcore', 'reaction', '8d']) {
    if (got.contains(tag) && !wanted.contains(tag)) score -= 0.4;
  }
  return score;
}

/// "A, B & C feat. D" → "A".
String primaryArtist(String artists) =>
    artists.split(RegExp(r',|;| & | x | feat\.? | ft\.? | featuring ', caseSensitive: false))
        .first
        .trim();

/// Title without "(feat. …)", "[Remastered 2015]", "- 2011 Remaster",
/// "- Radio Edit" and the like.
String cleanTitle(String title) => title
    .replaceAll(RegExp(r'\s*[\(\[](feat|ft|with|from|remaster|prod)[^\)\]]*[\)\]]', caseSensitive: false), '')
    .replaceAll(RegExp(r'\s*[\(\[][^\)\]]*remaster[^\)\]]*[\)\]]', caseSensitive: false), '')
    .replaceAll(RegExp(r'\s+-\s+[^-]*(remaster|version|edit|mono|stereo|mix)[^-]*$', caseSensitive: false), '')
    .trim();

/// Lowercase words without accents or punctuation.
Set<String> _words(String text) => _fold(text.toLowerCase())
    .split(RegExp(r'[^a-z0-9Ѐ-ӿ֐-ۿ぀-ヿ一-鿿가-힯]+'))
    .where((w) => w.isNotEmpty && w != 'the' && w != 'feat' && w != 'ft')
    .toSet();

/// Share of the wanted words found (symmetric enough for short titles).
double _overlap(Set<String> wanted, Set<String> got) {
  if (wanted.isEmpty || got.isEmpty) return 0;
  final common = wanted.intersection(got).length;
  final forward = common / wanted.length;
  final backward = common / got.length;
  // Mostly "are the wanted words there", a little "and not much else".
  return forward * 0.75 + backward * 0.25;
}

const _accents = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'æ': 'ae',
  'ç': 'c', 'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ì': 'i', 'í': 'i',
  'î': 'i', 'ï': 'i', 'ñ': 'n', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o',
  'ö': 'o', 'ø': 'o', 'œ': 'oe', 'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
  'ý': 'y', 'ÿ': 'y', 'ß': 'ss', '&': ' and ', '’': '', "'": '',
};

String _fold(String text) {
  final b = StringBuffer();
  for (final ch in text.split('')) {
    b.write(_accents[ch] ?? ch);
  }
  return b.toString();
}
