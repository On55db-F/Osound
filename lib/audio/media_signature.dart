// =============================================================================
// Media signatures: does a block of bytes look like the start of an audio
// file, or like something else (a web page, JSON, plain text)?
//
// Some Invidious/Piped instances sit behind a bot-protection page or a
// gateway that answers "200 OK" with an HTML page instead of the audio.
// Without this check, Osound handed those bytes to the player ("Source
// error") and even kept them in the disk cache as if they were the start
// of the track. The check costs nothing: it reads the first 12 bytes,
// which are downloaded anyway.
// =============================================================================

import 'dart:io';

/// Whether [head] (the first bytes of a file) starts like an audio file
/// Osound can play: MP4/M4A, WebM/Matroska, Ogg, FLAC, MP3, AAC (ADTS), WAV.
/// Returns null when [head] is too short to tell.
bool? looksLikeAudio(List<int> head) {
  if (head.length < 12) return null;
  String ascii(int from, int to) => String.fromCharCodes(head.sublist(from, to));
  // MP4 / M4A: a box size, then the box type (ftyp first, sometimes styp,
  // moov, free or sidx for fragmented files).
  const boxes = {'ftyp', 'styp', 'moov', 'free', 'sidx', 'moof', 'skip', 'wide'};
  if (boxes.contains(ascii(4, 8))) return true;
  // WebM / Matroska (EBML header).
  if (head[0] == 0x1A && head[1] == 0x45 && head[2] == 0xDF && head[3] == 0xA3) {
    return true;
  }
  final start = ascii(0, 4);
  if (start == 'OggS' || start == 'fLaC' || start == 'RIFF') return true;
  if (ascii(0, 3) == 'ID3') return true;
  // MPEG audio / AAC ADTS frame sync (11 or 12 bits set).
  if (head[0] == 0xFF && (head[1] & 0xE0) == 0xE0) return true;
  return false;
}

/// Whether an HTTP Content-Type says the body is NOT audio (a page, JSON,
/// error text). An unknown or missing type is given the benefit of the doubt.
bool isNonAudioContentType(String? contentType) {
  final type = (contentType ?? '').split(';').first.trim().toLowerCase();
  if (type.isEmpty) return false;
  // Not every "text/plain" is wrong (some servers label any file that way):
  // that case is left to the check of the first bytes ([looksLikeAudio]).
  return type == 'text/html' ||
      type == 'application/json' ||
      type == 'application/xhtml+xml' ||
      type == 'application/xml' ||
      type == 'application/javascript';
}

/// Reads the first 12 bytes of [file] and checks them with [looksLikeAudio].
/// A file that can't be read, or is too short, counts as not audio.
bool fileLooksLikeAudio(File file) {
  RandomAccessFile? raf;
  try {
    raf = file.openSync();
    final head = raf.readSync(12);
    return looksLikeAudio(head) ?? false;
  } catch (_) {
    return false;
  } finally {
    try {
      raf?.closeSync();
    } catch (_) {}
  }
}
