// =============================================================================
// Playback diagnostics log.
//
// Each step of loading a track (strategy tried, HTTP status, bytes
// received, player state, timeouts…) is recorded here. The "Now Playing"
// screen shows the latest step while loading drags on, and the
// "Diagnostic" button shows the whole log, copyable for a bug
// report.
//
// Privacy: the log stays in MEMORY (never written to disk, never sent).
// URLs are reduced to their host: no token or IP in there.
// =============================================================================

import 'package:flutter/foundation.dart';

class DiagnosticEntry {
  const DiagnosticEntry(this.time, this.message, {this.isError = false});

  final DateTime time;
  final String message;
  final bool isError;

  String get timeLabel {
    String two(int v) => v.toString().padLeft(2, '0');
    final ms = (time.millisecond ~/ 100).toString();
    return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}.$ms';
  }

  @override
  String toString() => '$timeLabel ${isError ? '✗' : '·'} $message';
}

class PlaybackDiagnostics {
  PlaybackDiagnostics._();

  static final instance = PlaybackDiagnostics._();

  static const _maxEntries = 200;

  /// Entries, from oldest to newest.
  final entries = ValueNotifier<List<DiagnosticEntry>>(const []);

  void log(String message, {bool error = false}) {
    debugPrint('[Diagnostic] $message');
    final next = [...entries.value, DiagnosticEntry(DateTime.now(), message, isError: error)];
    if (next.length > _maxEntries) next.removeRange(0, next.length - _maxEntries);
    entries.value = List.unmodifiable(next);
  }

  void error(String message) => log(message, error: true);

  /// Marks the start of loading a new track (readable separator).
  void startTrack(String id, String title) => log('━━ $title ($id)');

  void clear() => entries.value = const [];

  /// Full text, to paste into a bug report.
  String export() => entries.value.map((e) => e.toString()).join('\n');
}

/// Global shortcut.
final diag = PlaybackDiagnostics.instance;

/// Host only of a URL (stream URLs contain tokens and the IP).
String hostOf(Uri url) => url.host.isEmpty ? url.toString() : url.host;
