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

class AudioCache {
  AudioCache._(this._dir, this.maxBytes);

  final Directory _dir;

  /// Max size of the audio cache. 512 MB ≈ 500 tracks in 128 kb/s AAC.
  /// ASSUMPTION: reasonable default, to be exposed in settings.
  final int maxBytes;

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

  Future<int> sizeInBytes() => compute(_directorySize, _dir.path);

  Future<void> clear() async {
    if (_dir.existsSync()) {
      await _dir.delete(recursive: true);
      await _dir.create(recursive: true);
    }
  }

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

int _directorySize(String path) {
  final dir = Directory(path);
  if (!dir.existsSync()) return 0;
  return dir
      .listSync()
      .whereType<File>()
      .fold<int>(0, (sum, f) => sum + f.lengthSync());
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
