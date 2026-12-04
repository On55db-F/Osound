// =============================================================================
// AudioCache: on-disk cache of tracks already played.
//
// How it works: while a track plays, the bytes downloaded from its start
// are written to `<cache>/audio/<id>.m4a.part` (its total size in
// `<id>.m4a.mime`), by ChunkedAudioSource. Once complete, the part is
// renamed to `<id>.m4a`. On replay, the local file is read directly:
// no network = no radio switched on = big battery and data savings.
//
// LRU eviction: when the cache exceeds [maxBytes], the least recently
// played files are deleted (the modification date is "touched" on each
// play).
//
// Thumbnails/artwork are handled by flutter_cache_manager through
// cached_network_image (separate cache, see lib/ui/widgets/artwork.dart).
// =============================================================================

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../audio/media_signature.dart';

class AudioCache {
  AudioCache._(this._dir, this.maxBytes);

  final Directory _dir;

  /// Max size of the audio cache. 512 MB ≈ 500 tracks in 128 kb/s AAC.
  /// Set from the Settings screen ([AppSettings.audioCacheLimitMb]).
  int maxBytes;

  static Future<AudioCache> create({int maxBytes = 512 * 1024 * 1024}) async {
    // "cache" folder: the OS may purge it when space runs low, by design.
    final base = await getApplicationCacheDirectory();
    final dir = Directory('${base.path}/audio');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final cache = AudioCache._(dir, maxBytes);
    // Clean up interrupted downloads without blocking startup.
    cache._cleanupPartials();
    return cache;
  }

  /// Extension derived from the MIME type: iOS (AVPlayer) needs the right
  /// extension to play a local file.
  static String extensionFor(String? mimeType) =>
      (mimeType ?? '').contains('webm') ? 'webm' : 'm4a';

  /// Target file for a track (complete or to be created).
  File fileFor(String trackId, {String? mimeType}) =>
      File('${_dir.path}/${_safe(trackId)}.${extensionFor(mimeType)}');

  /// Bytes downloaded so far for a track (contiguous from the start).
  File partFor(String trackId, {String? mimeType}) =>
      File('${fileFor(trackId, mimeType: mimeType).path}.part');

  /// Total size the part file belongs to.
  File metaFor(String trackId, {String? mimeType}) =>
      File('${fileFor(trackId, mimeType: mimeType).path}.mime');

  /// Returns the complete file if the track is cached, otherwise null.
  File? cachedFile(String trackId) {
    for (final ext in const ['m4a', 'webm']) {
      final f = File('${_dir.path}/${_safe(trackId)}.$ext');
      if (f.existsSync()) {
        // A file that doesn't start like audio (a web page an instance sent
        // instead of the track, kept by an older version) is never played.
        if (!fileLooksLikeAudio(f)) {
          try {
            f.deleteSync();
          } catch (_) {}
          continue;
        }
        // "Touch" for LRU eviction (best effort).
        try {
          f.setLastModifiedSync(DateTime.now());
        } catch (_) {}
        return f;
      }
    }
    return null;
  }

  /// Deletes a corrupted/unreadable file.
  Future<void> evict(String trackId) async {
    for (final ext in const ['m4a', 'webm']) {
      for (final suffix in const ['', '.part', '.mime']) {
        final f = File('${_dir.path}/${_safe(trackId)}.$ext$suffix');
        if (f.existsSync()) await f.delete();
      }
    }
  }

  /// Enforces the size limit. Called after each new track.
  /// Disk work runs in an isolate (compute) so the UI never
  /// blocks.
  Future<void> trim() => compute(_trimDirectory, (_dir.path, maxBytes));

  Future<int> sizeInBytes() => compute(directorySize, _dir.path);

  /// Deletes the cached tracks (Settings). Downloads in progress (.part /
  /// .mime) and the track being played ([keepTrackId]) are kept: the player
  /// may be reading them right now. Returns the number of bytes freed.
  Future<int> clear({String? keepTrackId}) => compute(
        _clearDirectory,
        (_dir.path, keepTrackId == null ? null : _safe(keepTrackId)),
      );

  void _cleanupPartials() {
    _dir.list().listen((entity) {
      // Parts not touched for a week: abandoned. (Recent ones are kept: the
      // start of a track already downloaded makes its next play instant.)
      if (entity is File &&
          (entity.path.endsWith('.part') || entity.path.endsWith('.mime'))) {
        final age = DateTime.now().difference(entity.statSync().modified);
        if (age > const Duration(days: 7)) entity.delete().ignore();
      }
    }, onError: (_) {});
  }

  static String _safe(String id) => id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
}

// Top-level functions run through compute().

/// Total size of the files in a folder and its subfolders (0 if missing).
/// Synchronous: run it through compute().
int directorySize(String path) {
  final dir = Directory(path);
  if (!dir.existsSync()) return 0;
  var total = 0;
  for (final entity in dir.listSync(recursive: true, followLinks: false)) {
    if (entity is File) {
      try {
        total += entity.lengthSync();
      } catch (_) {}
    }
  }
  return total;
}

int _clearDirectory((String, String?) args) {
  final (path, keep) = args;
  final dir = Directory(path);
  if (!dir.existsSync()) return 0;
  var freed = 0;
  for (final f in dir.listSync().whereType<File>()) {
    final name = f.uri.pathSegments.last;
    if (name.endsWith('.part') || name.endsWith('.mime')) continue;
    if (keep != null && name.startsWith('$keep.')) continue;
    try {
      final size = f.lengthSync();
      f.deleteSync();
      freed += size;
    } catch (_) {}
  }
  return freed;
}

void _trimDirectory((String, int) args) {
  final (path, maxBytes) = args;
  final dir = Directory(path);
  if (!dir.existsSync()) return;
  final files = dir
      .listSync()
      .whereType<File>()
      .where((f) => !f.path.endsWith('.part') && !f.path.endsWith('.mime'))
      .toList();
  var total = files.fold<int>(0, (sum, f) => sum + f.lengthSync());
  if (total <= maxBytes) return;

  // Oldest (least recently played) first.
  files.sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));
  for (final f in files) {
    if (total <= maxBytes) break;
    total -= f.lengthSync();
    f.deleteSync();
    final mime = File('${f.path}.mime');
    if (mime.existsSync()) mime.deleteSync();
  }
}
