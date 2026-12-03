// =============================================================================
// Songs from the phone's own files, played by Osound like any other track
// (favorites, playlists, queue, lock screen).
//
// Minimal permissions: the user picks the files in the system's file picker
// (Android Storage Access Framework, iOS Files), which needs no storage or
// media permission. Android and iOS only give an app lasting access to the
// files it keeps itself, so each picked file is copied once into Osound's
// private storage (app support folder, "local_music"). Removing a song from
// Osound deletes that copy, never the original.
//
// Ids are "local:<random>.<ext>": the original name and folder never appear
// in ids, playlists, shared playlists or backups. Nothing is sent anywhere.
// =============================================================================

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../models/track.dart';
import 'audio_tags.dart';

const kLocalIdPrefix = 'local:';

bool isLocalTrackId(String id) => id.startsWith(kLocalIdPrefix);

/// Formats each platform's player can play. iOS (AVPlayer) has no Ogg,
/// Opus or WMA.
Set<String> playableExtensions({required bool ios}) => ios
    ? const {'mp3', 'm4a', 'aac', 'wav', 'aif', 'aiff', 'flac', 'alac', 'caf'}
    : const {'mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg', 'oga', 'opus', 'mka', 'amr', '3gp'};

/// Biggest file accepted (a 2-hour lossless file is about 1 GB).
const kMaxLocalFileBytes = 1024 * 1024 * 1024;

/// A file chosen by the user, however the picker gives it.
class PickedAudioFile {
  const PickedAudioFile({required this.name, required this.open, this.length});

  final String name;
  final int? length;

  /// Reads the file (content:// on Android, a temporary copy on iOS).
  final Stream<List<int>> Function() open;
}

class LocalImportResult {
  const LocalImportResult({this.added = 0, this.alreadyThere = 0, this.unsupported = 0, this.failed = 0});

  final int added;
  final int alreadyThere;
  final int unsupported;
  final int failed;
}

class LocalLibrary {
  LocalLibrary(this._box, this._dir);

  final Box<Map> _box;
  final Directory _dir;

  /// Call once at startup (after Hive.initFlutter()).
  static Future<LocalLibrary> open() async {
    final (box, support) = await (
      Hive.openBox<Map>('local_tracks'),
      getApplicationSupportDirectory(),
    ).wait;
    return LocalLibrary(box, Directory('${support.path}/local_music'));
  }

  List<Track> get tracks {
    final entries = _box.values.toList()
      ..sort((a, b) => ((b['addedAt'] as int?) ?? 0).compareTo((a['addedAt'] as int?) ?? 0));
    return entries.map(Track.fromMap).toList();
  }

  int get count => _box.length;

  /// Space used by the copies, in bytes.
  int get totalBytes =>
      _box.values.fold(0, (sum, e) => sum + ((e['bytes'] as int?) ?? 0));

  /// Emits the current list, then every change (no polling).
  Stream<List<Track>> watch() async* {
    yield tracks;
    await for (final _ in _box.watch()) {
      yield tracks;
    }
  }

  /// The copy of a local track, or null (unknown id, or file gone).
  File? fileFor(String id) {
    if (!isLocalTrackId(id)) return null;
    final name = id.substring(kLocalIdPrefix.length);
    // The id is used as a file name: nothing but a plain name.
    if (!RegExp(r'^[a-z0-9]{6,40}\.[a-z0-9]{1,5}$').hasMatch(name)) return null;
    final file = File('${_dir.path}/$name');
    return file.existsSync() ? file : null;
  }

  /// Copies [files] into Osound and adds them to the library. The same
  /// file (same name and size) is only added once.
  Future<LocalImportResult> addFiles(List<PickedAudioFile> files, {required bool ios}) async {
    await _dir.create(recursive: true);
    final allowed = playableExtensions(ios: ios);
    final known = {for (final e in _box.values) '${e['source']}'};
    var added = 0, already = 0, unsupported = 0, failed = 0;
    final random = Random.secure();

    for (final picked in files) {
      final dot = picked.name.lastIndexOf('.');
      final ext = dot < 0 ? '' : picked.name.substring(dot + 1).toLowerCase();
      if (!allowed.contains(ext)) {
        unsupported++;
        continue;
      }
      final sourceKey = '${picked.name}|${picked.length ?? '?'}';
      if (picked.length != null && known.contains(sourceKey)) {
        already++;
        continue;
      }
      final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
      final salt = random.nextInt(1 << 30).toRadixString(36);
      final fileName = '$stamp$salt.$ext';
      final target = File('${_dir.path}/$fileName');
      try {
        final bytes = await _copy(picked.open(), target);
        final tags = (await readTagsFromFile(target)).orElse(tagsFromFileName(picked.name));
        final id = '$kLocalIdPrefix$fileName';
        await _box.put(id, {
          ...Track(
            id: id,
            title: tags.title ?? picked.name,
            artist: tags.artist ?? '',
            album: tags.album,
          ).toMap(),
          'source': '${picked.name}|$bytes',
          'bytes': bytes,
          'addedAt': DateTime.now().millisecondsSinceEpoch,
        });
        known.add('${picked.name}|$bytes');
        added++;
      } on Object {
        if (target.existsSync()) await target.delete();
        failed++;
      }
    }
    return LocalImportResult(
        added: added, alreadyThere: already, unsupported: unsupported, failed: failed);
  }

  Future<int> _copy(Stream<List<int>> source, File target) async {
    final sink = target.openWrite();
    var bytes = 0;
    try {
      await for (final chunk in source) {
        bytes += chunk.length;
        if (bytes > kMaxLocalFileBytes) throw const FileSystemException('file too big');
        sink.add(chunk);
      }
    } finally {
      await sink.close();
    }
    if (bytes == 0) throw const FileSystemException('empty file');
    return bytes;
  }

  /// Real duration, once the player knows it (shown in lists afterwards).
  Future<void> setDuration(String id, Duration duration) async {
    final entry = _box.get(id);
    if (entry == null || entry['durationMs'] == duration.inMilliseconds) return;
    await _box.put(id, {...entry, 'durationMs': duration.inMilliseconds});
  }

  /// Removes the song from Osound and deletes Osound's copy.
  Future<void> remove(String id) async {
    final file = fileFor(id);
    await _box.delete(id);
    if (file != null) await file.delete();
  }

  /// Every song and every copy (Settings > Your data).
  Future<void> clear() async {
    await _box.clear();
    if (_dir.existsSync()) await _dir.delete(recursive: true);
  }
}

/// Tags of a file: its first [kTagHeadBytes] and last 128 bytes, plus the
/// "moov" box of M4A files that keep it at the end. Never throws.
Future<AudioTags> readTagsFromFile(File file) async {
  RandomAccessFile? raf;
  try {
    raf = await file.open();
    final length = await raf.length();
    final head = await raf.read(min(length, kTagHeadBytes));
    Uint8List? tail;
    if (length > 128) {
      await raf.setPosition(length - 128);
      tail = await raf.read(128);
    }
    var tags = readAudioTags(head, tail: tail);
    if (tags.isEmpty && head.length >= 8 && String.fromCharCodes(head.sublist(4, 8)) == 'ftyp') {
      final moov = await _readMoov(raf, length);
      if (moov != null) tags = readAudioTags(moov);
    }
    return tags;
  } on Object {
    return const AudioTags();
  } finally {
    await raf?.close();
  }
}

/// The top-level "moov" box, prefixed with a fake "ftyp" header so
/// [readAudioTags] recognizes it. Null if missing or too big.
Future<Uint8List?> _readMoov(RandomAccessFile raf, int length) async {
  var pos = 0;
  for (var i = 0; i < 64 && pos + 8 <= length; i++) {
    await raf.setPosition(pos);
    final header = await raf.read(16);
    if (header.length < 8) return null;
    var size = (header[0] << 24) | (header[1] << 16) | (header[2] << 8) | header[3];
    final type = String.fromCharCodes(header.sublist(4, 8));
    if (size == 1 && header.length == 16) {
      size = 0;
      for (var b = 8; b < 16; b++) {
        size = size * 256 + header[b];
      }
    }
    if (size == 0) size = length - pos;
    if (size < 8) return null;
    if (type == 'moov') {
      if (size > 8 * 1024 * 1024) return null;
      await raf.setPosition(pos);
      final moov = await raf.read(size);
      return Uint8List.fromList([0, 0, 0, 8, ...'ftyp'.codeUnits, ...moov]);
    }
    pos += size;
  }
  return null;
}
