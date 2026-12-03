// Tests of the InnerTube parsers on minimal JSON responses mimicking the
// real (simplified) structure. Run: flutter test
//
// To test on real responses: save a /youtubei/v1/search response in
// test/fixtures/ and add it here. Useful to quickly detect a format
// change on YouTube's side.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:osound/audio/audio_quality.dart';
import 'package:osound/core/errors.dart';
import 'package:osound/data/models/track.dart';
import 'package:osound/data/sources/innertube/innertube_parser.dart';

Map<String, dynamic> _run(String text) => {'text': text};

Map<String, dynamic> _songItem({
  required String id,
  required String title,
  required List<String> secondColumn,
}) {
  final runs = <Map<String, dynamic>>[];
  for (var i = 0; i < secondColumn.length; i++) {
    if (i > 0) runs.add(_run(' • '));
    runs.add(_run(secondColumn[i]));
  }
  return {
    'musicResponsiveListItemRenderer': {
      'thumbnail': {
        'musicThumbnailRenderer': {
          'thumbnail': {
            'thumbnails': [
              {'url': 'https://lh3.googleusercontent.com/small=w60-h60-l90-rj'},
              {'url': 'https://lh3.googleusercontent.com/big=w120-h120-l90-rj'},
            ],
          },
        },
      },
      'flexColumns': [
        {
          'musicResponsiveListItemFlexColumnRenderer': {
            'text': {
              'runs': [_run(title)],
            },
          },
        },
        {
          'musicResponsiveListItemFlexColumnRenderer': {
            'text': {'runs': runs},
          },
        },
      ],
      'playlistItemData': {'videoId': id},
    },
  };
}

void main() {
  group('parseSearchResponse', () {
    test('extracts title, artist, album, duration and artwork', () {
      final body = jsonEncode({
        'contents': {
          'tabbedSearchResultsRenderer': {
            'tabs': [
              {
                'tabRenderer': {
                  'content': {
                    'sectionListRenderer': {
                      'contents': [
                        {
                          'musicShelfRenderer': {
                            'contents': [
                              _songItem(
                                id: 'abc123',
                                title: 'Get Lucky',
                                secondColumn: ['Daft Punk', 'Random Access Memories', '6:10'],
                              ),
                              _songItem(
                                id: 'def456',
                                title: 'Titre 2',
                                secondColumn: ['Titre', 'Artiste 2', 'Album 2', '3:05'],
                              ),
                              // Duplicate: must be ignored.
                              _songItem(id: 'abc123', title: 'Get Lucky', secondColumn: ['Daft Punk']),
                            ],
                          },
                        },
                      ],
                    },
                  },
                },
              },
            ],
          },
        },
      });

      final tracks = parseSearchResponse(body);
      expect(tracks, hasLength(2));

      final first = tracks.first;
      expect(first.id, 'abc123');
      expect(first.title, 'Get Lucky');
      expect(first.artist, 'Daft Punk');
      expect(first.album, 'Random Access Memories');
      expect(first.duration, const Duration(minutes: 6, seconds: 10));
      expect(first.thumbnailUrl, contains('big'));
      expect(first.artworkUrl(size: 544), endsWith('=w544-h544-l90-rj'));

      // The type prefix ("Titre") is removed.
      expect(tracks[1].artist, 'Artiste 2');
      expect(tracks[1].album, 'Album 2');
    });

    test('invalid JSON -> ParseException', () {
      expect(() => parseSearchResponse('pas du json'), throwsA(isA<ParseException>()));
    });
  });

  group('parsePlayerResponse', () {
    String player(List<Map<String, dynamic>> formats, {String status = 'OK'}) => jsonEncode({
          'responseContext': {'visitorData': 'VD'},
          'playabilityStatus': {'status': status, 'reason': 'raison'},
          'streamingData': {'adaptiveFormats': formats},
        });

    test('prefers AAC/MP4 and skips ciphered and video formats', () {
      final result = parsePlayerResponse(player([
        {'mimeType': 'video/mp4; codecs="avc1"', 'url': 'https://v', 'bitrate': 900000},
        {'mimeType': 'audio/webm; codecs="opus"', 'url': 'https://opus?expire=2000000000', 'bitrate': 160000},
        {'mimeType': 'audio/mp4; codecs="mp4a.40.2"', 'url': 'https://aac?expire=2000000000', 'bitrate': 130000},
        {'mimeType': 'audio/mp4; codecs="mp4a.40.2"', 'signatureCipher': 's=xx', 'bitrate': 260000},
      ]));
      expect(result.format?.url, startsWith('https://aac'));
      expect(result.format?.expiresAt, DateTime.fromMillisecondsSinceEpoch(2000000000 * 1000));
      expect(result.visitorData, 'VD');
    });

    test('Max on Android takes Opus 160; loudness is read for normalization', () {
      final body = jsonDecode(player([
        {'mimeType': 'audio/webm; codecs="opus"', 'url': 'https://opus', 'bitrate': 160000},
        {'mimeType': 'audio/mp4; codecs="mp4a.40.2"', 'url': 'https://aac', 'bitrate': 130000},
      ])) as Map<String, dynamic>;
      body['playerConfig'] = {
        'audioConfig': {'loudnessDb': 5.25},
      };
      final result =
          playerParserFor((quality: AudioQuality.max, allowWebm: true))(jsonEncode(body));
      expect(result.format?.url, 'https://opus');
      expect(result.format?.loudnessDb, 5.25);
    });

    test('non-OK status -> reason returned', () {
      final result = parsePlayerResponse(player(const [], status: 'LOGIN_REQUIRED'));
      expect(result.format, isNull);
      expect(result.failureReason, 'raison');
    });
  });

  test('parseDurationText', () {
    expect(parseDurationText('3:45'), const Duration(minutes: 3, seconds: 45));
    expect(parseDurationText('1:02:03'), const Duration(hours: 1, minutes: 2, seconds: 3));
    expect(parseDurationText('abc'), isNull);
  });

  test('Track <-> Map (Hive)', () {
    const t = Track(id: 'x', title: 'T', artist: 'A', duration: Duration(seconds: 90));
    final back = Track.fromMap(Map<dynamic, dynamic>.from(t.toMap()));
    expect(back.id, 'x');
    expect(back.duration, const Duration(seconds: 90));
  });

  test('parseVisitorData', () {
    expect(
        parseVisitorData(jsonEncode({
          'responseContext': {'visitorData': 'CgtBQkNE'}
        })),
        'CgtBQkNE');
    expect(parseVisitorData(jsonEncode({'responseContext': {}})), isNull);
  });
}
