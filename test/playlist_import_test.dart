import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:osound/data/backup/library_backup.dart';
import 'package:osound/data/import/imported_playlist.dart';
import 'package:osound/data/import/playlist_file_parsers.dart';
import 'package:osound/data/import/playlist_links.dart';
import 'package:osound/data/import/track_matcher.dart';
import 'package:osound/data/local/audio_tags.dart';
import 'package:osound/data/local/local_library.dart';
import 'package:osound/data/models/track.dart';
import 'package:osound/data/repositories/library_repository.dart';
import 'package:osound/data/sharing/playlist_share.dart';
import 'package:osound/data/sources/music_source.dart';

Track yt(String id, String title, String artist, {int seconds = 200}) => Track(
      id: id,
      title: title,
      artist: artist,
      thumbnailUrl: 'https://lh3.googleusercontent.com/$id=w120-h120',
      duration: Duration(seconds: seconds),
    );

final road = Playlist(id: 'p1', name: 'Road trip', tracks: [
  yt('dQw4w9WgXcQ', 'Never Gonna Give You Up', 'Rick Astley', seconds: 213),
  yt('kJQP7kiw5Fk', 'Despacito', 'Luis Fonsi', seconds: 282),
  const Track(id: 'local:abc123def.mp3', title: 'Home demo', artist: 'Me', album: 'Tapes'),
]);

class FakeSource implements MusicSource {
  FakeSource(this.results);

  final Map<String, List<Track>> results;
  final queries = <String>[];

  @override
  Future<List<Track>> search(String query) async {
    queries.add(query);
    if (query.contains('boom')) throw Exception('network down');
    return results.entries
        .where((e) => query.toLowerCase().contains(e.key))
        .expand((e) => e.value)
        .toList();
  }

  @override
  String get name => 'fake';
  @override
  Future<({String name, List<Track> tracks})> playlist(String playlistId) async =>
      (name: 'YT list', tracks: <Track>[]);
  @override
  Future<ResolvedStream> resolveStream(String trackId, {bool prefetch = false}) =>
      throw UnimplementedError();
  @override
  Future<List<Track>> related(String trackId) async => const [];
  @override
  void invalidate(String trackId,
      {String? failedStrategy, ResolvedStream? failed, Object? error}) {}
  @override
  Future<void> forgetResolvedStreams() async {}

  @override
  int get workingServers => 1;
  @override
  void dispose() {}
}

void main() {
  group('sharing', () {
    test('text code round-trips, local songs by name only', () {
      final code = encodeShareCode(road);
      expect(code, startsWith(kShareCodePrefix));
      expect(code, isNot(contains('abc123def')));
      final opened = decodeShareCode('Look at this!\n1. foo\n$code\nbye')!;
      expect(opened.name, 'Road trip');
      expect(opened.entries, hasLength(3));
      expect(opened.entries[0].track!.id, 'dQw4w9WgXcQ');
      expect(opened.entries[0].track!.thumbnailUrl, contains('i.ytimg.com'));
      expect(opened.entries[1].duration, const Duration(seconds: 282));
      expect(opened.entries[2].track, isNull);
      expect(opened.entries[2].label, 'Home demo — Me');
      expect(opened.toMatch, 1);
    });

    test('damaged codes are refused', () {
      final code = encodeShareCode(road);
      expect(decodeShareCode(code.substring(0, code.length ~/ 2)), isNull);
      expect(decodeShareCode('${kShareCodePrefix}AAAA'), isNull);
      expect(decodeShareCode('no code here'), isNull);
    });

    test('file is a backup-format file older versions can restore', () {
      final text = encodeSharedPlaylistFile(road, appVersion: '1.2.0');
      expect(text, isNot(contains('abc123def')));
      final asBackup = decodeBackup(utf8.encode(text))!;
      expect(asBackup.playlists.single.tracks.map((t) => t.id),
          ['dQw4w9WgXcQ', 'kJQP7kiw5Fk']);
      final opened = parsePlaylistFile('Road trip.osound.json', utf8.encode(text)).single;
      expect(opened.name, 'Road trip');
      expect(opened.entries, hasLength(3));
      expect(opened.entries[1].track!.thumbnailUrl, road.tracks[1].thumbnailUrl);
      expect(opened.entries[2].album, 'Tapes');
    });

    test('file names are safe', () {
      expect(sharedPlaylistFileName('a/b:c?'), 'a_b_c_.osound.json');
      expect(sharedPlaylistFileName('  '), 'playlist.osound.json');
    });
  });

  group('files from other apps', () {
    test('Exportify CSV (Spotify)', () {
      const csv = 'Track URI,Track Name,Artist Name(s),Album Name,Duration (ms)\n'
          'spotify:track:1,"Hello, World",Adele,25,295000\n'
          'spotify:track:2,"Say ""Hi""","A, B",X,180000\n';
      final p = parsePlaylistFile('Chill Mix.csv', utf8.encode(csv)).single;
      expect(p.name, 'Chill Mix');
      expect(p.entries[0].title, 'Hello, World');
      expect(p.entries[0].artist, 'Adele');
      expect(p.entries[0].duration, const Duration(milliseconds: 295000));
      expect(p.entries[1].title, 'Say "Hi"');
      expect(p.entries[1].artist, 'A, B');
    });

    test('CSV with a playlist column makes several playlists', () {
      const csv = 'Playlist name;Track name;Artist name;Album\n'
          'Gym;Song A;Art A;\nGym;Song B;Art B;\nSleep;Song C;Art C;\n';
      final lists = parsePlaylistFile('export.csv', utf8.encode(csv));
      expect(lists.map((p) => p.name), ['Gym', 'Sleep']);
      expect(lists[0].entries, hasLength(2));
    });

    test('Apple Music text export (UTF-16, tabs, seconds)', () {
      const text = 'Name\tArtist\tComposer\tAlbum\tTime\nYesterday\tThe Beatles\t\tHelp!\t125\n';
      final bytes = <int>[0xFF, 0xFE];
      for (final u in text.codeUnits) {
        bytes
          ..add(u & 0xFF)
          ..add(u >> 8);
      }
      final p = parsePlaylistFile('Oldies.txt', bytes).single;
      expect(p.entries.single.title, 'Yesterday');
      expect(p.entries.single.album, 'Help!');
      expect(p.entries.single.duration, const Duration(seconds: 125));
    });

    test('Spotify account data JSON', () {
      final json = {
        'playlists': [
          {
            'name': 'Summer',
            'items': [
              {'track': {'trackName': 'One', 'artistName': 'U2', 'albumName': 'Achtung Baby'}},
              {'episode': null},
            ],
          },
          {'name': 'Empty', 'items': <Object>[]},
        ],
      };
      final lists = parsePlaylistFile('Playlist1.json', utf8.encode(jsonEncode(json)));
      expect(lists.single.name, 'Summer');
      expect(lists.single.entries.single.artist, 'U2');
    });

    test('generic JSON list with artist objects', () {
      final json = [
        {'title': 'Song', 'artists': [{'name': 'A'}, {'name': 'B'}], 'duration': '3:05'},
      ];
      final p = parsePlaylistFile('mine.json', utf8.encode(jsonEncode(json))).single;
      expect(p.name, 'mine');
      expect(p.entries.single.artist, 'A, B');
      expect(p.entries.single.duration, const Duration(minutes: 3, seconds: 5));
    });

    test('M3U', () {
      const m3u = '#EXTM3U\n#PLAYLIST:Party\n#EXTINF:215,Daft Punk - One More Time\n'
          '/music/x.mp3\n/music/Queen%20-%20Bohemian%20Rhapsody.flac\n';
      final p = parsePlaylistFile('list.m3u', utf8.encode(m3u)).single;
      expect(p.name, 'Party');
      expect(p.entries[0].artist, 'Daft Punk');
      expect(p.entries[0].title, 'One More Time');
      expect(p.entries[0].looseOrder, isTrue);
      expect(p.entries[0].duration, const Duration(seconds: 215));
      expect(p.entries[1].title, 'Bohemian Rhapsody');
    });

    test('plain lines', () {
      final p = parsePlaylistText('1. Yellow — Coldplay\nhttps://x.y\nRadiohead - Creep\nJust a title\n',
              name: 'Pasted')
          .single;
      expect(p.name, 'Pasted');
      expect(p.entries.map((e) => e.label),
          ['Yellow — Coldplay', 'Creep — Radiohead', 'Just a title']);
      expect(p.entries[0].looseOrder, isFalse);
    });

    test('iTunes / Apple Music XML', () {
      const xml = '''<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>Tracks</key><dict>
 <key>7</key><dict><key>Track ID</key><integer>7</integer><key>Name</key><string>Rock &amp; Roll</string>
 <key>Artist</key><string>Led Zeppelin</string><key>Total Time</key><integer>220000</integer></dict>
</dict>
<key>Playlists</key><array>
 <dict><key>Name</key><string>Library</string><key>Master</key><true/><key>Playlist Items</key><array><dict><key>Track ID</key><integer>7</integer></dict></array></dict>
 <dict><key>Name</key><string>Classics</string><key>Playlist Items</key><array><dict><key>Track ID</key><integer>7</integer></dict></array></dict>
</array></dict></plist>''';
      final p = parsePlaylistFile('Classics.xml', utf8.encode(xml)).single;
      expect(p.name, 'Classics');
      expect(p.entries.single.title, 'Rock & Roll');
      expect(p.entries.single.duration, const Duration(seconds: 220));
    });

    test('hostile or empty files give nothing', () {
      expect(parsePlaylistFile('x.csv', const []), isEmpty);
      expect(parsePlaylistFile('x.bin', [0, 1, 2, 3, 255]), isEmpty);
      expect(parsePlaylistFile('x.json', utf8.encode('{"a": {"b": [1, 2]}}')), isEmpty);
      final long = utf8.encode('A - ${'x' * 5000}\u0007');
      expect(parsePlaylistFile('x.txt', long).single.entries.single.title.length,
          lessThanOrEqualTo(300));
    });
  });

  group('links', () {
    test('recognized links', () {
      expect(parsePlaylistLink('https://music.youtube.com/playlist?list=PLabcdefghij1234')!.id,
          'PLabcdefghij1234');
      expect(parsePlaylistLink('https://www.youtube.com/watch?v=x&list=RDabcdefghijk'), isNull);
      expect(parsePlaylistLink('see https://www.deezer.com/fr/playlist/908622995?utm=1')!.id,
          '908622995');
      final spotify = parsePlaylistLink('https://open.spotify.com/playlist/37i9dQZF1DXcBWIGoYBM5M?si=x')!;
      expect(spotify.service, PlaylistService.spotify);
      expect(spotify.id, '37i9dQZF1DXcBWIGoYBM5M');
      expect(parsePlaylistLink('spotify:playlist:37i9dQZF1DXcBWIGoYBM5M')!.id,
          '37i9dQZF1DXcBWIGoYBM5M');
      final apple = parsePlaylistLink(
          'https://music.apple.com/us/playlist/todays-hits/pl.f4d106fed2bd41149aaacabb233eb5eb')!;
      expect(apple.service, PlaylistService.appleMusic);
      expect(parsePlaylistLink('https://link.deezer.com/s/abc')!.id, isNull);
      expect(parsePlaylistLink('https://evil.example/playlist/1'), isNull);
    });

    test('Deezer API pages', () {
      final page = parseDeezerPlaylist(jsonEncode({
        'title': 'En mode 60',
        'tracks': {
          'data': [
            {'title': 'Hey Jude', 'duration': 429, 'artist': {'name': 'The Beatles'}, 'album': {'title': '1'}},
          ],
          'next': 'https://api.deezer.com/playlist/1/tracks?index=25',
        },
      }))!;
      expect(page.name, 'En mode 60');
      expect(page.entries.single.duration, const Duration(seconds: 429));
      expect(page.next!.host, 'api.deezer.com');
      expect(parseDeezerPlaylist('{"error": {"code": 800}}'), isNull);
    });

    test('Spotify embed page', () {
      final data = {
        'props': {
          'pageProps': {
            'state': {
              'data': {
                'entity': {
                  'name': 'Top Hits',
                  'trackList': [
                    {'title': 'Babydoll', 'subtitle': 'Jamie Miller', 'duration': 178822},
                  ],
                },
              },
            },
          },
        },
      };
      final html = '<html><script id="__NEXT_DATA__" type="application/json">${jsonEncode(data)}</script></html>';
      final p = parseSpotifyEmbed(html)!;
      expect(p.name, 'Top Hits');
      expect(p.entries.single.artist, 'Jamie Miller');
      expect(parseSpotifyEmbed('<html></html>'), isNull);
    });

    test('Apple Music page', () {
      final schema = {'@type': 'MusicPlaylist', 'name': "Today's Hits", 'track': <Object>[]};
      final server = {
        'data': [
          {
            'sections': [
              {
                'items': [
                  {'title': 'Been By Now', 'artistName': 'Someone', 'duration': 213806},
                ],
              },
            ],
          },
        ],
      };
      final html = '<script id=schema:music-playlist type="application/ld+json">${jsonEncode(schema)}</script>'
          '<script type="application/json" id="serialized-server-data">${jsonEncode(server)}</script>';
      final p = parseAppleMusicPage(html)!;
      expect(p.name, "Today's Hits");
      expect(p.entries.single.label, 'Been By Now — Someone');
    });
  });

  group('matching', () {
    final source = FakeSource({
      'yellow': [
        yt('aaaaaaaaaa1', 'Yellow (Live)', 'Coldplay', seconds: 290),
        yt('aaaaaaaaaa2', 'Yellow', 'Coldplay', seconds: 269),
      ],
      'creep': [yt('bbbbbbbbbb1', 'Creep', 'Radiohead', seconds: 238)],
      'unknown': [yt('cccccccccc1', 'Something else', 'Nobody')],
    });

    test('picks the right version and refuses far results', () async {
      final matcher = TrackMatcher(source);
      expect((await matcher.match(const ImportEntry(title: 'Yellow', artist: 'Coldplay')))!.id,
          'aaaaaaaaaa2');
      expect(await matcher.match(const ImportEntry(title: 'Unknown song', artist: 'X')), isNull);
      expect(await matcher.match(const ImportEntry(title: 'boom', artist: 'X')), isNull);
    });

    test('remaster and feat. tags are ignored; swapped lines still match', () {
      final r = [yt('ddddddddddd', 'Hey Jude', 'The Beatles', seconds: 431)];
      expect(
          bestMatch(
              const ImportEntry(title: 'Hey Jude - Remastered 2015', artist: 'The Beatles'), r),
          isNotNull);
      expect(bestMatch(const ImportEntry(title: 'The Beatles', artist: 'Hey Jude', looseOrder: true), r),
          isNotNull);
      final karaoke = [yt('eeeeeeeeeee', 'Sunny (Karaoke Version)', 'Bobby Hebb')];
      expect(bestMatch(const ImportEntry(title: 'Sunny', artist: 'Bobby Hebb'), karaoke), isNull);
      final long = [yt('fffffffffff', 'Green Onions', 'Booker T. & the M.G.\'s', seconds: 720)];
      expect(
          bestMatch(
              const ImportEntry(
                  title: 'Green Onions', artist: 'Booker T. & the M.G.\'s', duration: Duration(seconds: 175)),
              long),
          isNull);
      expect(primaryArtist('Calvin Harris, Dua Lipa'), 'Calvin Harris');
      expect(cleanTitle('One Kiss (feat. Dua Lipa)'), 'One Kiss');
    });

    test('matchAll keeps order, skips known tracks and reports missing', () async {
      final matcher = TrackMatcher(source);
      final progress = <int>[];
      final result = await matcher.matchAll([
        ImportEntry.ofTrack(road.tracks.first),
        const ImportEntry(title: 'Creep', artist: 'Radiohead'),
        const ImportEntry(title: 'Unknown song', artist: 'X'),
        const ImportEntry(title: 'Yellow', artist: 'Coldplay'),
      ], onProgress: (p) => progress.add(p.done));
      expect(result.tracks.map((t) => t.id), ['dQw4w9WgXcQ', 'bbbbbbbbbb1', 'aaaaaaaaaa2']);
      expect(result.missing.single.title, 'Unknown song');
      expect(progress.last, 4);
    });

    test('cancel stops before searching', () async {
      final quiet = FakeSource({});
      final matcher = TrackMatcher(quiet)..cancel();
      final result = await matcher.matchAll([const ImportEntry(title: 'A', artist: 'B')]);
      expect(quiet.queries, isEmpty);
      expect(result.missing, hasLength(1));
    });
  });

  group('local songs', () {
    test('ID3v2.3 tags', () {
      List<int> frame(String id, String text) {
        final body = [3, ...utf8.encode(text)];
        return [...ascii.encode(id), 0, 0, 0, body.length, 0, 0, ...body];
      }

      final frames = [...frame('TIT2', 'Été'), ...frame('TPE1', 'Zaz'), ...frame('TALB', 'Recto')];
      final size = frames.length + 16;
      final head = Uint8List.fromList([
        ...ascii.encode('ID3'), 3, 0, 0,
        (size >> 21) & 0x7F, (size >> 14) & 0x7F, (size >> 7) & 0x7F, size & 0x7F,
        ...frames, ...List.filled(16, 0),
      ]);
      final tags = readAudioTags(head);
      expect(tags.title, 'Été');
      expect(tags.artist, 'Zaz');
      expect(tags.album, 'Recto');
    });

    test('FLAC Vorbis comments', () {
      List<int> le(int v) => [v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF];
      final comments = ['TITLE=Clair', 'artist=Ange'].map(utf8.encode).toList();
      final block = [
        ...le(3), ...ascii.encode('enc'), ...le(comments.length),
        for (final c in comments) ...[...le(c.length), ...c],
      ];
      final head = Uint8List.fromList([
        ...ascii.encode('fLaC'),
        0x84, (block.length >> 16) & 0xFF, (block.length >> 8) & 0xFF, block.length & 0xFF,
        ...block,
      ]);
      final tags = readAudioTags(head);
      expect(tags.title, 'Clair');
      expect(tags.artist, 'Ange');
    });

    test('file name fallback and garbage', () {
      expect(tagsFromFileName('03 - Muse - Uprising.mp3').artist, 'Muse');
      expect(tagsFromFileName('Uprising.mp3').title, 'Uprising');
      expect(readAudioTags(Uint8List.fromList([1, 2, 3])).isEmpty, isTrue);
      expect(readAudioTags(Uint8List.fromList([...ascii.encode('ID3'), 3, 0, 0, 127, 127, 127, 127])).isEmpty,
          isTrue);
    });

    test('copies, tags, refuses bad formats and removes', () async {
      final dir = await Directory.systemTemp.createTemp('osound_local');
      Hive.init(dir.path);
      try {
        final box = await Hive.openBox<Map>('local_tracks');
        final local = LocalLibrary(box, Directory('${dir.path}/local_music'));
        final bytes = utf8.encode('not really audio but fine');
        final result = await local.addFiles([
          PickedAudioFile(name: 'Muse - Uprising.mp3', length: bytes.length, open: () => Stream.value(bytes)),
          PickedAudioFile(name: 'Muse - Uprising.mp3', length: bytes.length, open: () => Stream.value(bytes)),
          PickedAudioFile(name: 'clip.ogg', length: 3, open: () => Stream.value([1, 2, 3])),
          PickedAudioFile(name: 'empty.mp3', length: 0, open: () => const Stream.empty()),
        ], ios: true);
        expect(result.added, 1);
        expect(result.alreadyThere, 1);
        expect(result.unsupported, 1); // no Ogg on iOS
        expect(result.failed, 1);
        final t = local.tracks.single;
        expect(isLocalTrackId(t.id), isTrue);
        expect(t.id, isNot(contains('Uprising')));
        expect(t.title, 'Uprising');
        expect(t.artist, 'Muse');
        expect(local.fileFor(t.id)!.readAsStringSync(), 'not really audio but fine');
        expect(local.fileFor('local:../../etc/passwd'), isNull);
        await local.setDuration(t.id, const Duration(seconds: 5));
        expect(local.tracks.single.duration, const Duration(seconds: 5));
        final path = local.fileFor(t.id)!.path;
        await local.remove(t.id);
        expect(File(path).existsSync(), isFalse);
        expect(local.tracks, isEmpty);
      } finally {
        await Hive.close();
        await dir.delete(recursive: true);
      }
    });

    test('a removed song leaves favorites, playlists and history', () async {
      final dir = await Directory.systemTemp.createTemp('osound_forget');
      Hive.init(dir.path);
      try {
        final library = await LibraryRepository.open();
        final song = road.tracks.last;
        await library.toggleFavorite(song);
        await library.addRecent(song);
        final p = await library.addPlaylist('Road trip', road.tracks);
        final p2 = await library.addPlaylist('Road trip', road.tracks.take(1).toList());
        expect(p2.name, 'Road trip (2)');
        await library.forgetTrack(song.id);
        expect(library.favorites, isEmpty);
        expect(library.recents, isEmpty);
        expect(library.playlists.firstWhere((x) => x.id == p.id).tracks, hasLength(2));
      } finally {
        await Hive.close();
        await dir.delete(recursive: true);
      }
    });
  });
}
