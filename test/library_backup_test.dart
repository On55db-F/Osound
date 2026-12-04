import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:osound/audio/audio_quality.dart';
import 'package:osound/data/backup/library_backup.dart';
import 'package:osound/data/models/track.dart';
import 'package:osound/data/repositories/library_repository.dart';
import 'package:osound/data/settings/app_settings.dart';
import 'package:osound/data/settings/settings_presets.dart';

Track track(String id, {String? art}) => Track(
      id: id,
      title: 'Title $id',
      artist: 'Artist',
      thumbnailUrl: art ?? 'https://lh3.googleusercontent.com/$id=w120-h120',
      duration: const Duration(minutes: 3),
    );

List<int> bytesOf(Object json) => utf8.encode(jsonEncode(json));

void main() {
  late Directory dir;
  late AppSettings settings;
  late LibraryRepository library;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('osound_backup');
    Hive.init(dir.path);
    settings = await AppSettings.open();
    library = await LibraryRepository.open();
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('a backup round-trips favorites, playlists, history and settings', () async {
    await library.toggleFavorite(track('a'));
    await library.toggleFavorite(track('b'));
    final list = await library.createPlaylist('Road trip');
    await library.addToPlaylist(list.id, track('c'));
    await library.addRecent(track('d'));
    await settings.setLanguage('de');
    await settings.setAudioQuality(AudioQuality.max);
    await settings.setHistorySize(100);

    final text = encodeBackup(
      LibraryBackup(
        favorites: library.favorites,
        playlists: library.playlists,
        history: library.recentsWithTime,
        settings: BackupSettings.capture(settings, reduceMotion: true),
      ),
      appVersion: '1.1.0',
    );
    final json = jsonDecode(text) as Map;
    expect(json['format'], kBackupFormat);
    expect(json['version'], kBackupVersion);

    final back = decodeBackup(utf8.encode(text))!;
    expect(back.app, 'Osound 1.1.0');
    expect(back.favorites.map((t) => t.id), unorderedEquals(['a', 'b']));
    expect(back.playlists.single.name, 'Road trip');
    expect(back.playlists.single.tracks.single.id, 'c');
    expect(back.playlists.single.tracks.single.duration, const Duration(minutes: 3));
    expect(back.history.single.track.id, 'd');
    expect(back.settings!.language, 'de');
    expect(back.settings!.values.audioQuality, AudioQuality.max);
    expect(back.settings!.values.reduceMotion, isTrue);
    expect(back.settings!.historySize, 100);
  });

  test('restoring on another phone adds to its library and applies settings', () async {
    // Phone B already has a favorite, a playlist with the same id, and a
    // newer play of "h1".
    await library.toggleFavorite(track('mine'));
    final here = await library.createPlaylist('Same');
    await library.addToPlaylist(here.id, track('p1'));
    await library.addRecent(track('h1'));

    final file = bytesOf({
      'format': 'osound-library',
      'version': 1,
      'favorites': [trackToJson(track('f1')), trackToJson(track('mine'))],
      'playlists': [
        {
          'id': here.id,
          'name': 'Other name',
          'tracks': [trackToJson(track('p1')), trackToJson(track('p2'))],
        },
        {'id': 'new', 'name': 'New one', 'tracks': [trackToJson(track('p3'))]},
      ],
      'history': [
        {...trackToJson(track('h1')), 'playedAt': '2020-01-01T00:00:00Z'},
        {...trackToJson(track('h2')), 'playedAt': '2021-01-01T00:00:00Z'},
      ],
      'settings': {
        'audioQuality': 'max', // not under "playback": ignored
        'playback': {'audioQuality': 'low'},
        'keepHistory': true,
      },
    });
    final backup = decodeBackup(file)!;
    await backup.settings!.applyTo(settings);
    await library.restore(
      favorites: backup.favorites,
      playlists: backup.playlists,
      history: backup.history,
    );

    expect(library.favorites.map((t) => t.id), unorderedEquals(['mine', 'f1']));
    final lists = {for (final p in library.playlists) p.id: p};
    expect(lists[here.id]!.name, 'Same'); // this phone's name is kept
    expect(lists[here.id]!.tracks.map((t) => t.id), ['p1', 'p2']);
    expect(lists['new']!.tracks.single.id, 'p3');
    // h1 was played more recently here: still first.
    expect(library.recents.map((t) => t.id), ['h1', 'h2']);
    expect(settings.audioQuality, AudioQuality.low);
  });

  test('history is not restored when this phone keeps no history', () async {
    library.recordHistory = false;
    await library.restore(
      favorites: const [],
      playlists: const [],
      history: [(track: track('x'), playedAt: DateTime(2024))],
    );
    expect(library.recents, isEmpty);
  });

  test('untrusted files are refused or cleaned', () {
    expect(decodeBackup(const []), isNull);
    expect(decodeBackup(utf8.encode('not json')), isNull);
    expect(decodeBackup(bytesOf({'format': 'osound-presets', 'version': 1})), isNull);
    expect(decodeBackup(bytesOf({'format': 'osound-library', 'version': 2})), isNull);
    // Nothing valid inside.
    expect(
      decodeBackup(bytesOf({
        'format': 'osound-library',
        'version': 1,
        'favorites': [
          {'title': 'no id'},
          'junk',
        ],
        'settings': {'language': 'xx', 'historySize': 7, 'streamServer': 'http://evil.com'},
      })),
      isNull,
    );

    final backup = decodeBackup(bytesOf({
      'format': 'osound-library',
      'version': 1,
      'unknownKey': 'ignored',
      'favorites': [
        {
          'id': 'ok',
          'title': 'Line\nbreak',
          'thumbnailUrl': 'http://insecure.example/a.jpg',
          'durationMs': -5,
        },
        {'id': 'ok', 'title': 'duplicate'},
        {'id': 'x' * 500, 'title': 'long id is cut'},
      ],
      'playlists': [
        {'id': 'same', 'name': 'One'},
        {'id': 'same', 'name': 'n' * 300},
      ],
    }))!;
    final ok = backup.favorites.first;
    expect(backup.favorites, hasLength(2));
    expect(ok.title, 'Line break');
    expect(ok.thumbnailUrl, isNull);
    expect(ok.duration, isNull);
    expect(backup.favorites.last.id.length, 200);
    // A repeated playlist id gets a new one: nothing is overwritten.
    expect(backup.playlists.map((p) => p.id).toSet(), hasLength(2));
    expect(backup.playlists.last.name.length, kMaxPlaylistName);
    expect(backup.settings, isNull);
  });

  test('manual server mode is only restored with a usable server', () async {
    final noServer = BackupSettings.fromJson({'streamServerMode': 'manual'})!;
    await noServer.applyTo(settings);
    expect(settings.streamServerMode, StreamServerMode.pipepipe);

    final withServer = BackupSettings.fromJson(
        {'streamServerMode': 'manual', 'streamServer': 'invidious.example.org'})!;
    await withServer.applyTo(settings);
    expect(settings.streamServerMode, StreamServerMode.manual);
    expect(settings.streamServer.toString(), 'https://invidious.example.org');
  });

  test('custom presets: empty slots in the file keep this phone\'s', () async {
    await saveCustomPresets(settings, [
      const CustomPreset(name: 'Mine', values: PresetValues(audioQuality: AudioQuality.low)),
      null,
      null,
    ]);
    final file = BackupSettings.fromJson({
      'customPresets': [
        null,
        {'name': 'From file', 'settings': {'audioQuality': 'max'}},
      ],
    })!;
    await file.applyTo(settings);
    final slots = loadCustomPresets(settings);
    expect(slots[0]!.name, 'Mine');
    expect(slots[1]!.name, 'From file');
    expect(slots[2], isNull);
  });

  test('file name carries the date', () {
    expect(backupFileName(DateTime(2026, 12, 3)), 'osound-backup-2026-12-03.json');
  });
}
