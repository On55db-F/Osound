// =============================================================================
// Reading the title, artist and album written inside an audio file, so
// songs added from the phone show proper names instead of file names.
//
// Minimal readers, no package: ID3v2 (MP3, also some AAC/WAV), ID3v1 (old
// MP3), Vorbis comments (FLAC, Ogg Vorbis, Opus) and MP4/M4A atoms. Only the
// beginning and the end of the file are read. Anything unreadable just
// falls back to the file name ("Artist - Title.mp3").
// =============================================================================

import 'dart:convert';
import 'dart:typed_data';

class AudioTags {
  const AudioTags({this.title, this.artist, this.album});

  final String? title;
  final String? artist;
  final String? album;

  bool get isEmpty => title == null && artist == null && album == null;

  AudioTags orElse(AudioTags other) => AudioTags(
        title: title ?? other.title,
        artist: artist ?? other.artist,
        album: album ?? other.album,
      );
}

/// Bytes read from the start of a file (tags are at the start, except for
/// some M4A files and ID3v1).
const kTagHeadBytes = 512 * 1024;

/// Tags from the first [head] bytes of a file and its last 128 bytes
/// ([tail], for ID3v1). Never throws.
AudioTags readAudioTags(Uint8List head, {Uint8List? tail}) {
  try {
    var tags = const AudioTags();
    if (_startsWith(head, 0, 'ID3')) {
      tags = _id3v2(head);
    } else if (_startsWith(head, 0, 'fLaC')) {
      tags = _flac(head);
    } else if (_startsWith(head, 0, 'OggS')) {
      tags = _ogg(head);
    } else if (_startsWith(head, 4, 'ftyp')) {
      tags = _mp4(head);
    }
    if (tail != null && tail.length == 128 && _startsWith(tail, 0, 'TAG')) {
      tags = tags.orElse(_id3v1(tail));
    }
    return tags;
  } on Object {
    return const AudioTags();
  }
}

/// "Artist - Title" or "01 Title" from a file name.
AudioTags tagsFromFileName(String fileName) {
  var base = fileName;
  final dot = base.lastIndexOf('.');
  if (dot > 0) base = base.substring(0, dot);
  base = base.replaceAll('_', ' ').replaceFirst(RegExp(r'^\d{1,3}[\s.\-]+'), '').trim();
  final i = base.indexOf(' - ');
  if (i > 0) {
    return AudioTags(
      artist: _clean(base.substring(0, i)),
      title: _clean(base.substring(i + 3)),
    );
  }
  return AudioTags(title: _clean(base) ?? _clean(fileName));
}

bool _startsWith(Uint8List b, int offset, String magic) {
  if (b.length < offset + magic.length) return false;
  for (var i = 0; i < magic.length; i++) {
    if (b[offset + i] != magic.codeUnitAt(i)) return false;
  }
  return true;
}

String? _clean(String? raw) {
  if (raw == null) return null;
  final text = raw.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ').trim();
  if (text.isEmpty) return null;
  return text.length > 300 ? text.substring(0, 300) : text;
}

// -----------------------------------------------------------------------------
// ID3
// -----------------------------------------------------------------------------

AudioTags _id3v2(Uint8List b) {
  if (b.length < 10) return const AudioTags();
  final major = b[3];
  final flags = b[5];
  final size = _syncsafe(b, 6);
  final end = (10 + size).clamp(0, b.length);
  var pos = 10;
  if (flags & 0x40 != 0 && pos + 4 <= end) {
    // Extended header: skipped.
    final ext = major == 4 ? _syncsafe(b, pos) : _int32(b, pos) + 4;
    pos += ext;
  }
  String? title, artist, album;
  final idLength = major == 2 ? 3 : 4;
  final headerLength = major == 2 ? 6 : 10;
  while (pos + headerLength <= end) {
    final id = ascii.decode(b.sublist(pos, pos + idLength), allowInvalid: true);
    if (id.codeUnitAt(0) == 0) break; // padding
    final frameSize = switch (major) {
      2 => (b[pos + 3] << 16) | (b[pos + 4] << 8) | b[pos + 5],
      4 => _syncsafe(b, pos + 4),
      _ => _int32(b, pos + 4),
    };
    final start = pos + headerLength;
    if (frameSize <= 0 || start + frameSize > end) break;
    if (id == 'TIT2' || id == 'TT2') title = _id3Text(b, start, frameSize);
    if (id == 'TPE1' || id == 'TP1') artist = _id3Text(b, start, frameSize);
    if (id == 'TALB' || id == 'TAL') album = _id3Text(b, start, frameSize);
    pos = start + frameSize;
  }
  return AudioTags(title: _clean(title), artist: _clean(artist), album: _clean(album));
}

String? _id3Text(Uint8List b, int start, int size) {
  if (size < 2) return null;
  final encoding = b[start];
  final data = b.sublist(start + 1, start + size);
  final String text;
  switch (encoding) {
    case 1 || 2: // UTF-16 with BOM / UTF-16BE
      var little = encoding == 1;
      var i = 0;
      if (data.length >= 2 && data[0] == 0xFF && data[1] == 0xFE) {
        little = true;
        i = 2;
      } else if (data.length >= 2 && data[0] == 0xFE && data[1] == 0xFF) {
        little = false;
        i = 2;
      }
      final units = <int>[];
      for (; i + 1 < data.length; i += 2) {
        final u = little ? data[i] | (data[i + 1] << 8) : (data[i] << 8) | data[i + 1];
        if (u == 0) break;
        units.add(u);
      }
      text = String.fromCharCodes(units);
    case 3:
      text = utf8.decode(_untilZero(data), allowMalformed: true);
    default:
      text = latin1.decode(_untilZero(data));
  }
  return text;
}

List<int> _untilZero(List<int> data) {
  final i = data.indexOf(0);
  return i < 0 ? data : data.sublist(0, i);
}

AudioTags _id3v1(Uint8List tail) {
  String? field(int start, int length) =>
      _clean(latin1.decode(_untilZero(tail.sublist(start, start + length))));
  return AudioTags(title: field(3, 30), artist: field(33, 30), album: field(63, 30));
}

int _syncsafe(Uint8List b, int i) =>
    (b[i] & 0x7F) << 21 | (b[i + 1] & 0x7F) << 14 | (b[i + 2] & 0x7F) << 7 | (b[i + 3] & 0x7F);

int _int32(Uint8List b, int i) => (b[i] << 24) | (b[i + 1] << 16) | (b[i + 2] << 8) | b[i + 3];

int _le32(Uint8List b, int i) => b[i] | (b[i + 1] << 8) | (b[i + 2] << 16) | (b[i + 3] << 24);

// -----------------------------------------------------------------------------
// Vorbis comments (FLAC, Ogg)
// -----------------------------------------------------------------------------

AudioTags _flac(Uint8List b) {
  var pos = 4;
  while (pos + 4 <= b.length) {
    final header = b[pos];
    final type = header & 0x7F;
    final length = (b[pos + 1] << 16) | (b[pos + 2] << 8) | b[pos + 3];
    if (type == 4 && pos + 4 + length <= b.length) {
      return _vorbisComments(b, pos + 4);
    }
    if (header & 0x80 != 0) break; // last block
    pos += 4 + length;
  }
  return const AudioTags();
}

AudioTags _ogg(Uint8List b) {
  // The comment packet is in the first pages: "\x03vorbis" or "OpusTags".
  for (final (magic, skip) in [('\x03vorbis', 7), ('OpusTags', 8)]) {
    final i = _indexOf(b, magic);
    if (i >= 0) return _vorbisComments(b, i + skip);
  }
  return const AudioTags();
}

AudioTags _vorbisComments(Uint8List b, int pos) {
  final vendor = _le32(b, pos);
  pos += 4 + vendor;
  if (pos + 4 > b.length) return const AudioTags();
  final count = _le32(b, pos);
  pos += 4;
  String? title, artist, album;
  for (var i = 0; i < count && i < 200 && pos + 4 <= b.length; i++) {
    final length = _le32(b, pos);
    pos += 4;
    if (length < 0 || pos + length > b.length) break;
    final comment = utf8.decode(b.sublist(pos, pos + length), allowMalformed: true);
    pos += length;
    final eq = comment.indexOf('=');
    if (eq <= 0) continue;
    final key = comment.substring(0, eq).toUpperCase();
    final value = comment.substring(eq + 1);
    if (key == 'TITLE') title ??= value;
    if (key == 'ARTIST') artist ??= value;
    if (key == 'ALBUM') album ??= value;
  }
  return AudioTags(title: _clean(title), artist: _clean(artist), album: _clean(album));
}

int _indexOf(Uint8List b, String magic) {
  final first = magic.codeUnitAt(0);
  outer:
  for (var i = 0; i + magic.length <= b.length; i++) {
    if (b[i] != first) continue;
    for (var j = 1; j < magic.length; j++) {
      if (b[i + j] != magic.codeUnitAt(j)) continue outer;
    }
    return i;
  }
  return -1;
}

// -----------------------------------------------------------------------------
// MP4 / M4A: moov > udta > meta > ilst > ©nam / ©ART / ©alb > data
// -----------------------------------------------------------------------------

AudioTags _mp4(Uint8List b) {
  String? title, artist, album;
  void walk(int start, int end, int depth) {
    var pos = start;
    while (pos + 8 <= end && depth < 8) {
      var size = _int32(b, pos);
      final type = latin1.decode(b.sublist(pos + 4, pos + 8));
      var header = 8;
      if (size == 1 && pos + 16 <= end) {
        size = _int32(b, pos + 12); // 64-bit size, low half (tags are small)
        header = 16;
      }
      if (size == 0) size = end - pos;
      if (size < header || pos + size > end) {
        // Atom cut by the read limit: look inside what we have.
        if (type == 'moov' || type == 'udta' || type == 'ilst') {
          walk(pos + header, end, depth + 1);
        }
        return;
      }
      switch (type) {
        case 'moov' || 'udta' || 'ilst':
          walk(pos + header, pos + size, depth + 1);
        case 'meta':
          walk(pos + header + 4, pos + size, depth + 1); // version + flags
        case '©nam' || '©ART' || '©alb':
          final data = pos + header;
          if (data + 16 <= pos + size && latin1.decode(b.sublist(data + 4, data + 8)) == 'data') {
            final text = utf8.decode(b.sublist(data + 16, pos + size), allowMalformed: true);
            if (type == '©nam') title ??= text;
            if (type == '©ART') artist ??= text;
            if (type == '©alb') album ??= text;
          }
      }
      pos += size;
    }
  }

  walk(0, b.length, 0);
  return AudioTags(title: _clean(title), artist: _clean(artist), album: _clean(album));
}
