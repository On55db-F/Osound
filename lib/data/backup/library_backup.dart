// =============================================================================
// Library backup file: favorites, playlists, history and settings in one
// JSON file the user keeps (osound-backup-YYYY-MM-DD.json). Local only: the
// file goes through the system's file picker, no account, no server.
//
// Format "osound-library", version 1:
//
//   {
//     "format": "osound-library",
//     "version": 1,
//     "app": "Osound 1.1.0",
//     "createdAt": "2026-12-03T19:00:00.000Z",
//     "favorites": [ <track>, ... ],
//     "playlists": [ {"id": "...", "name": "...", "tracks": [<track>, ...]} ],
//     "history":   [ {<track>, "playedAt": "<ISO 8601>"} ],
//     "settings":  { ... }
//   }
//
//   <track> = {"id", "title", "artist", "album"?, "thumbnailUrl"?,
//              "durationMs"?}
//
// Every section is optional: the same format is meant to carry a single
// shared playlist later (only "playlists"), or playlists imported from other
// apps. A reader ignores keys it doesn't know, so newer files still open in
// older versions as long as "version" stays 1; a change that older versions
// can't read raises "version".
//
// Hardening: an opened file is untrusted. It is size-limited, every track
// and name is checked and cleaned (lengths, control characters, https
// artwork only), counts are capped, settings are only accepted from their
// fixed sets of allowed values, and a file with nothing valid is refused.
// =============================================================================

import 'dart:convert';

import '../models/track.dart';
import '../repositories/library_repository.dart';
import '../settings/app_settings.dart';
import '../settings/settings_presets.dart';

const kBackupFormat = 'osound-library';
const kBackupVersion = 1;

/// Bigger files are refused without being read.
const kMaxBackupBytes = 16 * 1024 * 1024;

const kMaxBackupFavorites = 20000;
const kMaxBackupPlaylists = 1000;
const kMaxBackupPlaylistTracks = 10000;
const kMaxBackupHistory = 200;

/// osound-backup-2026-12-03.json
String backupFileName(DateTime now) {
  String two(int v) => v.toString().padLeft(2, '0');
  return 'osound-backup-${now.year}-${two(now.month)}-${two(now.day)}.json';
}

/// One play of the history.
typedef HistoryEntry = ({Track track, DateTime playedAt});

class LibraryBackup {
  const LibraryBackup({
    this.app,
    this.createdAt,
    this.favorites = const [],
    this.playlists = const [],
    this.history = const [],
    this.settings,
  });

  /// "Osound 1.1.0" (information only).
  final String? app;
  final DateTime? createdAt;
  final List<Track> favorites;
  final List<Playlist> playlists;
  final List<HistoryEntry> history;

  /// Validated settings, or null when the file has none.
  final BackupSettings? settings;

  bool get isEmpty =>
      favorites.isEmpty && playlists.isEmpty && history.isEmpty && settings == null;
}

// -----------------------------------------------------------------------------
// Writing
// -----------------------------------------------------------------------------

String encodeBackup(LibraryBackup backup, {required String appVersion, DateTime? now}) {
  const encoder = JsonEncoder.withIndent(' ');
  return encoder.convert({
    'format': kBackupFormat,
    'version': kBackupVersion,
    'app': 'Osound $appVersion',
    'createdAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'favorites': [for (final t in backup.favorites) trackToJson(t)],
    'playlists': [
      for (final p in backup.playlists)
        {
          'id': p.id,
          'name': p.name,
          'tracks': [for (final t in p.tracks) trackToJson(t)],
        },
    ],
    'history': [
      for (final h in backup.history)
        {...trackToJson(h.track), 'playedAt': h.playedAt.toUtc().toIso8601String()},
    ],
    if (backup.settings != null) 'settings': backup.settings!.toJson(),
  });
}

Map<String, Object> trackToJson(Track t) => {
      'id': t.id,
      'title': t.title,
      'artist': t.artist,
      'album': ?t.album,
      'thumbnailUrl': ?t.thumbnailUrl,
      if (t.duration != null) 'durationMs': t.duration!.inMilliseconds,
    };

// -----------------------------------------------------------------------------
// Reading
// -----------------------------------------------------------------------------

/// Null if [bytes] isn't a usable Osound library file.
LibraryBackup? decodeBackup(List<int> bytes) {
  if (bytes.isEmpty || bytes.length > kMaxBackupBytes) return null;
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(bytes));
  } on FormatException {
    return null;
  }
  if (json is! Map || json['format'] != kBackupFormat) return null;
  final version = json['version'];
  if (version is! int || version < 1 || version > kBackupVersion) return null;

  final favorites = _dedupe(_list(json['favorites'], kMaxBackupFavorites)
      .map(trackFromJson)
      .whereType<Track>());

  final playlists = <Playlist>[];
  final playlistIds = <String>{};
  for (final raw in _list(json['playlists'], kMaxBackupPlaylists)) {
    if (raw is! Map) continue;
    var id = _clean(raw['id'], 64);
    if (id.isEmpty || !playlistIds.add(id)) {
      // Missing or repeated id: a new one, so nothing gets overwritten.
      id = 'import-${playlistIds.length}-${DateTime.now().microsecondsSinceEpoch}';
      playlistIds.add(id);
    }
    final name = _clean(raw['name'], kMaxPlaylistName);
    final tracks = _dedupe(_list(raw['tracks'], kMaxBackupPlaylistTracks)
        .map(trackFromJson)
        .whereType<Track>());
    playlists.add(Playlist(id: id, name: name.isEmpty ? 'Playlist' : name, tracks: tracks));
  }

  final history = <HistoryEntry>[];
  final seen = <String>{};
  for (final raw in _list(json['history'], kMaxBackupHistory)) {
    final track = trackFromJson(raw);
    final at = raw is Map && raw['playedAt'] is String
        ? DateTime.tryParse(raw['playedAt'] as String)
        : null;
    if (track == null || at == null || !seen.add(track.id)) continue;
    history.add((track: track, playedAt: at));
  }

  final backup = LibraryBackup(
    app: json['app'] is String ? _clean(json['app'], 40) : null,
    createdAt: json['createdAt'] is String ? DateTime.tryParse(json['createdAt'] as String) : null,
    favorites: favorites,
    playlists: playlists,
    history: history,
    settings: BackupSettings.fromJson(json['settings']),
  );
  return backup.isEmpty ? null : backup;
}

const kMaxPlaylistName = 100;

/// A track from a file, cleaned; null if unusable.
Track? trackFromJson(Object? raw) {
  if (raw is! Map) return null;
  final id = _clean(raw['id'], 200);
  if (id.isEmpty) return null;
  final title = _clean(raw['title'], 300);
  final album = _clean(raw['album'], 300);
  final ms = raw['durationMs'];
  return Track(
    id: id,
    title: title.isEmpty ? id : title,
    artist: _clean(raw['artist'], 300),
    album: album.isEmpty ? null : album,
    thumbnailUrl: _httpsUrl(raw['thumbnailUrl']),
    duration: ms is int && ms > 0 && ms < const Duration(hours: 24).inMilliseconds
        ? Duration(milliseconds: ms)
        : null,
  );
}

List<Object?> _list(Object? raw, int max) => raw is List ? raw.take(max).toList() : const [];

List<Track> _dedupe(Iterable<Track> tracks) {
  final seen = <String>{};
  return [for (final t in tracks) if (seen.add(t.id)) t];
}

/// Single line, no control characters, bounded length ('' if unusable).
String _clean(Object? raw, int max) {
  if (raw is! String) return '';
  final text = raw.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ').trim();
  return text.length > max ? text.substring(0, max) : text;
}

/// Artwork addresses: https only, no credentials, bounded length.
String? _httpsUrl(Object? raw) {
  if (raw is! String || raw.length > 2048) return null;
  final uri = Uri.tryParse(raw);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty || uri.userInfo.isNotEmpty) {
    return null;
  }
  return raw;
}

// -----------------------------------------------------------------------------
// Settings
// -----------------------------------------------------------------------------

/// The user's choices, as saved in a backup.
///
/// Not included: bookkeeping (public server list, last working server,
/// last run version, skipped update), which belongs to the phone, not to
/// the user.
class BackupSettings {
  const BackupSettings({
    this.language,
    this.streamServerMode,
    this.streamServer,
    this.updateChannel,
    this.advancedMode,
    this.keepHistory,
    this.historySize,
    this.rememberYouTubeSession,
    this.privateScreen,
    this.values = const PresetValues(),
    this.customPresets,
  });

  final String? language;
  final StreamServerMode? streamServerMode;
  final Uri? streamServer;
  final UpdateChannel? updateChannel;
  final bool? advancedMode;
  final bool? keepHistory;
  final int? historySize;
  final bool? rememberYouTubeSession;
  final bool? privateScreen;

  /// Playback, sound, battery and display settings (same set as a preset).
  final PresetValues values;

  /// The three custom preset slots (null: not in the file).
  final List<CustomPreset?>? customPresets;

  factory BackupSettings.capture(AppSettings s, {required bool reduceMotion}) =>
      BackupSettings(
        language: s.language,
        streamServerMode: s.streamServerMode,
        streamServer: s.streamServer,
        updateChannel: s.updateChannel,
        advancedMode: s.advancedMode,
        keepHistory: s.keepHistory,
        historySize: s.historySize,
        rememberYouTubeSession: s.rememberYouTubeSession,
        privateScreen: s.privateScreen,
        values: PresetValues.capture(s, reduceMotion: reduceMotion),
        customPresets: loadCustomPresets(s),
      );

  Map<String, Object> toJson() => {
        'language': ?language,
        if (streamServerMode != null) 'streamServerMode': streamServerMode!.name,
        if (streamServer != null) 'streamServer': streamServer.toString(),
        if (updateChannel != null) 'updateChannel': updateChannel!.name,
        'advancedMode': ?advancedMode,
        'keepHistory': ?keepHistory,
        'historySize': ?historySize,
        'rememberYouTubeSession': ?rememberYouTubeSession,
        'privateScreen': ?privateScreen,
        'playback': values.toJson(),
        if (customPresets != null)
          'customPresets': [for (final p in customPresets!) p?.toJson()],
      };

  /// Null when there is nothing valid.
  static BackupSettings? fromJson(Object? raw) {
    if (raw is! Map) return null;
    T? pick<T extends Enum>(String key, List<T> values) {
      for (final e in values) {
        if (e.name == raw[key]) return e;
      }
      return null;
    }

    bool? flag(String key) => raw[key] is bool ? raw[key] as bool : null;
    final language = raw['language'];
    final size = raw['historySize'];
    final server = raw['streamServer'];
    final presets = raw['customPresets'];
    final settings = BackupSettings(
      language: language is String && AppSettings.supportedLanguages.contains(language)
          ? language
          : null,
      streamServerMode: pick('streamServerMode', StreamServerMode.values),
      streamServer: server is String ? normalizeServerUrl(server) : null,
      updateChannel: pick('updateChannel', UpdateChannel.values),
      advancedMode: flag('advancedMode'),
      keepHistory: flag('keepHistory'),
      historySize:
          size is int && AppSettings.historySizeChoices.contains(size) ? size : null,
      rememberYouTubeSession: flag('rememberYouTubeSession'),
      privateScreen: flag('privateScreen'),
      values: PresetValues.fromJson(raw['playback']),
      customPresets: presets is List
          ? [
              for (var i = 0; i < kCustomPresetSlots; i++)
                i < presets.length ? CustomPreset.fromJson(presets[i]) : null,
            ]
          : null,
    );
    return settings.toJson().length > 1 || !settings.values.isEmpty ? settings : null;
  }

  /// Saves every value from the file. Values the file doesn't have stay as
  /// they are. The caller pushes them to the running app afterwards.
  Future<void> applyTo(AppSettings s) async {
    if (language != null) await s.setLanguage(language!);
    if (streamServerMode != null) {
      // Manual mode without a valid server would leave no sound source.
      final manualOk = streamServer != null || s.streamServer != null;
      if (streamServerMode != StreamServerMode.manual || manualOk) {
        await s.setStreamServerMode(streamServerMode!);
      }
    }
    if (streamServer != null) await s.setStreamServer(streamServer);
    if (updateChannel != null) await s.setUpdateChannel(updateChannel!);
    if (advancedMode != null) await s.setAdvancedMode(advancedMode!);
    if (keepHistory != null) await s.setKeepHistory(keepHistory!);
    if (historySize != null) await s.setHistorySize(historySize!);
    if (rememberYouTubeSession != null) {
      await s.setRememberYouTubeSession(rememberYouTubeSession!);
    }
    if (privateScreen != null) await s.setPrivateScreen(privateScreen!);
    await values.applyTo(s);
    if (customPresets != null && customPresets!.any((p) => p != null)) {
      // Slots empty in the file keep this phone's preset.
      final current = loadCustomPresets(s);
      await saveCustomPresets(s, [
        for (var i = 0; i < kCustomPresetSlots; i++) customPresets![i] ?? current[i],
      ]);
    }
  }
}
