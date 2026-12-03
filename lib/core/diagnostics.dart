// =============================================================================
// Playback diagnostics log.
//
// Each step of loading a track (strategy tried, HTTP status, bytes
// received, player state, timeouts…) is recorded here. The "Now Playing"
// screen shows the latest step while loading drags on, and the
// "Diagnostic" button shows the whole log, copyable for a bug report.
//
// The log is also appended to a small file in the app's PRIVATE storage, so
// it survives a crash: on the next launch, the previous run's log is shown
// first, followed by why Android stopped the app last time (crash, "app not
// responding"…), when the system knows it.
//
// Privacy: the log never leaves the phone (nothing is ever sent). URLs are
// reduced to their host: no token or IP in there. The file is capped at a
// few hundred lines and is deleted with the app.
// =============================================================================

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class DiagnosticEntry {
  const DiagnosticEntry(this.time, this.message,
      {this.isError = false, this.previousRun = false});

  final DateTime time;
  final String message;
  final bool isError;

  /// Line read back from the previous run's file (already formatted).
  final bool previousRun;

  String get timeLabel {
    if (previousRun) return '';
    String two(int v) => v.toString().padLeft(2, '0');
    final ms = (time.millisecond ~/ 100).toString();
    return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}.$ms';
  }

  @override
  String toString() =>
      previousRun ? message : '$timeLabel ${isError ? '✗' : '·'} $message';
}

class PlaybackDiagnostics {
  PlaybackDiagnostics._();

  static final instance = PlaybackDiagnostics._();

  static const _maxEntries = 300;

  /// Lines kept from the previous run when the app starts.
  static const _maxPreviousLines = 150;

  /// Native side (MainActivity.kt): why Android stopped the app last time.
  static const _channel = MethodChannel('org.osound/diagnostics');

  /// Entries, from oldest to newest.
  final entries = ValueNotifier<List<DiagnosticEntry>>(const []);

  /// Log file, kept open for the whole run (one open per run instead of one
  /// per line).
  RandomAccessFile? _file;
  String? _path;

  /// Lines written to the file during this run (to cap its size).
  int _linesWritten = 0;
  static const _maxFileLines = 1000;

  /// Loads the previous run's log, asks Android why the app stopped last
  /// time, then starts writing this run's log to disk. Never throws: the
  /// app must start even if diagnostics fail.
  Future<void> init() async {
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File('${dir.path}/diagnostics.log');
      var previous = <String>[];
      if (file.existsSync()) {
        previous = file.readAsLinesSync();
        if (previous.length > _maxPreviousLines) {
          previous = previous.sublist(previous.length - _maxPreviousLines);
        }
      }
      // Start this run's file with the tail of the previous one, so two
      // crashes in a row are both kept.
      file.writeAsStringSync(
          previous.isEmpty ? '' : '${previous.join('\n')}\n', flush: true);
      _path = file.path;
      _linesWritten = previous.length;
      _file = file.openSync(mode: FileMode.append);

      if (previous.isNotEmpty) {
        entries.value = List.unmodifiable([
          for (final line in previous)
            DiagnosticEntry(DateTime.now(), line,
                previousRun: true, isError: line.contains(' ✗ ')),
        ]);
      }
    } catch (e) {
      debugPrint('[Diagnostic] could not open the log file: $e');
    }

    log('━━━━ Démarrage de l\'app');
    // Not awaited: startup doesn't wait for the native side.
    _logLastExit().ignore();
  }

  Future<void> _logLastExit() async {
    if (!Platform.isAndroid) return;
    try {
      final report = await _channel.invokeMethod<String>('lastExitReason');
      if (report == null || report.trim().isEmpty) return;
      final lines = report.trim().split('\n');
      error('Dernier arrêt de l\'app : ${lines.first}');
      for (final line in lines.skip(1).take(60)) {
        log('   $line', error: true);
      }
    } catch (e) {
      debugPrint('[Diagnostic] last exit reason unavailable: $e');
    }
  }

  static final _tagKey = Object();

  /// Runs [body] with every line it logs (including from its async
  /// continuations) prefixed by [tag], e.g. "[titre suivant] ". Keeps the
  /// background work on the next track apart from the current track's lines.
  Future<T> tagged<T>(String tag, Future<T> Function() body) =>
      runZoned(body, zoneValues: {_tagKey: tag});

  void log(String message, {bool error = false}) {
    final tag = Zone.current[_tagKey];
    if (tag is String) message = '$tag$message';
    if (kDebugMode) debugPrint('[Diagnostic] $message');
    final entry = DiagnosticEntry(DateTime.now(), message, isError: error);
    final next = [...entries.value, entry];
    if (next.length > _maxEntries) next.removeRange(0, next.length - _maxEntries);
    entries.value = List.unmodifiable(next);
    _append(entry.toString());
  }

  /// Synchronous append to the open file. No fsync: once written, the line
  /// is in the system's cache and reaches the disk even if the app crashes
  /// right after (only a phone shutdown could lose it), without waking the
  /// flash storage for every line.
  void _append(String line) {
    final file = _file;
    if (file == null) return;
    try {
      file.writeStringSync('$line\n');
      if (++_linesWritten > _maxFileLines) _shrink();
    } catch (_) {
      _file = null; // Disk full or similar: keep logging in memory only.
    }
  }

  /// Long sessions: keep only the lines shown in the app.
  void _shrink() {
    final path = _path;
    if (path == null) return;
    _file?.closeSync();
    final lines = entries.value.map((e) => e.toString()).toList();
    File(path).writeAsStringSync('${lines.join('\n')}\n');
    _linesWritten = lines.length;
    _file = File(path).openSync(mode: FileMode.append);
  }

  void error(String message) => log(message, error: true);

  /// Marks the start of loading a new track (readable separator).
  void startTrack(String id, String title) => log('━━ $title ($id)');

  void clear() {
    entries.value = const [];
    try {
      _file?.truncateSync(0);
      _linesWritten = 0;
    } catch (_) {}
  }

  /// Full text, to paste into a bug report.
  String export() => entries.value.map((e) => e.toString()).join('\n');
}

/// Global shortcut.
final diag = PlaybackDiagnostics.instance;

/// Host only of a URL (stream URLs contain tokens and the IP).
String hostOf(Uri url) => url.host.isEmpty ? url.toString() : url.host;
