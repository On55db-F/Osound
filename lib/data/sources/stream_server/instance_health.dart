// =============================================================================
// InstanceHealth: remembers how public Invidious/Piped instances behaved
// during this session, to decide which ones to try first for a track.
//
// Two kinds of failures are kept apart:
//  - instance-wide (unreachable, timeout, 502/503/504 gateway errors, 429
//    rate limit, 410 gone, 401/403 API refused, the instance saying YouTube
//    blocks it (bot check), non-JSON page, a web page sent instead of the
//    audio): the instance is set aside for a
//    short, growing time (1 min, 2 min, 4 min… up to 15 min), then tried
//    again. One success clears everything.
//  - track-specific (HTTP 500, 404, "error" field, no audio stream, URL
//    refused): the instance goes last for THAT track only, and stays first
//    for every other track.
//
// Before 1.0.1, any failure (even a single HTTP 500 for one video, or a
// failed background prefetch) put the instance at the end of the list for
// the whole session. With only one working instance, that instance was
// never tried again (3 instances per track) and every track failed until
// the app was restarted.
// =============================================================================

import 'dart:async';
import 'dart:math';

import '../../../core/errors.dart';
import 'stream_server_client.dart' show kBlockedByYouTube;

class InstanceHealth {
  InstanceHealth({DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final DateTime Function() _now;

  /// Instance-wide failures in a row, per instance.
  final _strikes = <String, int>{};

  /// Set aside until this time, per instance.
  final _benchedUntil = <String, DateTime>{};

  /// Last time each instance served a playable stream.
  final _succeededAt = <String, DateTime>{};

  /// Instances that served a playable stream within [within] and are not
  /// set aside now: how many servers playback can spread over.
  int workingInstances({Duration within = const Duration(minutes: 30)}) {
    final since = _now().subtract(within);
    return _succeededAt.entries
        .where((e) => e.value.isAfter(since) && !isBenched(e.key))
        .length;
  }

  /// Instances that failed for a given track (videoId -> instances).
  final _failedForTrack = <String, Set<String>>{};
  static const _maxTracksRemembered = 200;

  static const _baseBench = Duration(minutes: 1);
  static const _maxBench = Duration(minutes: 15);

  /// Whether [url] is currently set aside.
  bool isBenched(String url) {
    final until = _benchedUntil[url];
    return until != null && _now().isBefore(until);
  }

  /// How long [url] stays set aside (null if it is not).
  Duration? benchedFor(String url) {
    final until = _benchedUntil[url];
    if (until == null) return null;
    final left = until.difference(_now());
    return left.isNegative ? null : left;
  }

  /// Orders [urls] (already sorted by preference, last working first) for
  /// [videoId]: healthy instances first, then the ones that failed for this
  /// track, then the ones set aside (the one coming back soonest first).
  List<String> order(List<String> urls, String videoId) {
    final failedHere = _failedForTrack[videoId] ?? const <String>{};
    final healthy = <String>[], trackFailed = <String>[], benched = <String>[];
    for (final url in urls) {
      if (isBenched(url)) {
        benched.add(url);
      } else if (failedHere.contains(url)) {
        trackFailed.add(url);
      } else {
        healthy.add(url);
      }
    }
    benched.sort((a, b) => _benchedUntil[a]!.compareTo(_benchedUntil[b]!));
    return [...healthy, ...trackFailed, ...benched];
  }

  void recordSuccess(String url, String videoId) {
    _succeededAt[url] = _now();
    _strikes.remove(url);
    _benchedUntil.remove(url);
    _failedForTrack[videoId]?.remove(url);
  }

  /// Records a failure. Returns how long the instance is set aside, or
  /// null if the failure only concerns this track.
  Duration? recordFailure(String url, String videoId, Object error,
      {bool rememberForTrack = true}) {
    if (isInstanceWideFailure(error)) {
      final strikes = (_strikes[url] ?? 0) + 1;
      _strikes[url] = strikes;
      final factor = pow(2, min(strikes - 1, 10)).toInt();
      final bench = Duration(
          milliseconds: min(_baseBench.inMilliseconds * factor, _maxBench.inMilliseconds));
      _benchedUntil[url] = _now().add(bench);
      return bench;
    }
    if (rememberForTrack) {
      (_failedForTrack[videoId] ??= {}).add(url);
      if (_failedForTrack.length > _maxTracksRemembered) {
        _failedForTrack.remove(_failedForTrack.keys.first);
      }
    }
    return null;
  }

  /// Forgets everything (e.g. the instance list was refreshed by hand).
  void reset() {
    _strikes.clear();
    _benchedUntil.clear();
    _failedForTrack.clear();
    _succeededAt.clear();
  }
}

/// Whether [error] says the instance itself is down (rather than unable to
/// serve one particular track).
bool isInstanceWideFailure(Object error) {
  if (error is TimeoutException || error is NetworkException) return true;
  // A web page instead of the audio (bot protection, maintenance page).
  if (error is NotAudioResponseException) return true;
  // YouTube blocks the instance itself: every song fails the same way.
  if (error is SourceException && error.message.contains(kBlockedByYouTube)) return true;
  if (error is StreamUnavailableException) {
    final cause = error.cause;
    if (cause is NetworkException || cause is TimeoutException) return true;
    // No audio at all: the instance is blocked by YouTube on its side (it
    // answers, but with no stream for any song).
    return error.message.contains('injoignable') ||
        error.message.contains('aucun flux audio sur le serveur');
  }
  if (error is ServerException) {
    final status = error.statusCode;
    // No status: non-JSON page (maintenance, captcha, parked domain…).
    if (status == null) return true;
    // 401/403 on the API: the instance refuses API clients (or this one)
    // for every song, not just this track.
    return status == 401 ||
        status == 403 ||
        status == 410 ||
        status == 429 ||
        status == 502 ||
        status == 503 ||
        status == 504;
  }
  return false;
}
