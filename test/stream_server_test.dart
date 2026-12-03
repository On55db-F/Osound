// Parsers for Invidious / Piped answers and their public instance lists,
// on synthetic data mimicking the real structure.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:osound/core/errors.dart';
import 'package:osound/data/settings/app_settings.dart';
import 'package:osound/data/sources/stream_server/instance_directory.dart';
import 'package:osound/data/sources/stream_server/stream_server_client.dart';

void main() {
  test('parseInvidiousInstances keeps https instances with an open API', () {
    final body = jsonEncode([
      ['a.example', {'uri': 'https://a.example', 'type': 'https', 'api': true, 'monitor': {'down': false}}],
      ['b.example', {'uri': 'https://b.example', 'type': 'https', 'api': false, 'monitor': {'down': false}}],
      ['c.example', {'uri': 'https://c.example/', 'type': 'https', 'api': true, 'monitor': null}],
      ['d.example', {'uri': 'https://d.example', 'type': 'https', 'api': true, 'monitor': {'down': true}}],
      ['e.onion', {'uri': 'http://e.onion', 'type': 'onion', 'api': true}],
    ]);
    expect(parseInvidiousInstances(body), ['https://a.example', 'https://c.example']);
  });

  test('parsePipedInstances reads the API column of the table', () {
    const body = '''
---
title: "Public instances"
---
Text with a [link](https://piped.video).

Instance Name | Instance API URL | Instance Location(s) | CDN | Registered Users
--- | --- | --- | --- | ---
kavin.rocks (Official) | https://pipedapi.kavin.rocks | 🇺🇸 | Yes | ![](https://pipedapi.kavin.rocks/registered/badge)
other | https://api.other.example/ | 🇩🇪 | No | ![](https://api.other.example/registered/badge)
''';
    expect(parsePipedInstances(body),
        ['https://pipedapi.kavin.rocks', 'https://api.other.example']);
  });

  test('parseInvidiousAudio prefers AAC/MP4 and resolves relative URLs', () {
    final base = Uri.parse('https://inv.example');
    final stream = parseInvidiousAudio({
      'adaptiveFormats': [
        {'type': 'video/mp4; codecs="avc1"', 'url': '/videoplayback?itag=137', 'bitrate': '900000'},
        {'type': 'audio/webm; codecs="opus"', 'url': '/videoplayback?itag=251', 'bitrate': '160000'},
        {'type': 'audio/mp4; codecs="mp4a.40.2"', 'url': '/videoplayback?itag=140&expire=2000000000', 'bitrate': '130000', 'clen': '3456789'},
      ],
    }, base);
    expect(stream.url.toString(), 'https://inv.example/videoplayback?itag=140&expire=2000000000');
    expect(stream.contentLength, 3456789);
    expect(stream.bitrate, 130000);
    expect(stream.expiresAt, DateTime.fromMillisecondsSinceEpoch(2000000000 * 1000));
  });

  test('parsePipedAudio picks the best MP4 stream', () {
    final stream = parsePipedAudio({
      'audioStreams': [
        {'url': 'https://proxy.example/a?itag=139', 'mimeType': 'audio/mp4', 'bitrate': 48000, 'videoOnly': false},
        {'url': 'https://proxy.example/a?itag=140', 'mimeType': 'audio/mp4', 'bitrate': 130000, 'contentLength': 42, 'videoOnly': false},
        {'url': 'https://proxy.example/a?itag=251', 'mimeType': 'audio/webm', 'bitrate': 160000, 'videoOnly': false},
      ],
    });
    expect(stream.url.queryParameters['itag'], '140');
    expect(stream.contentLength, 42);
  });

  test('no audio stream -> StreamUnavailableException', () {
    expect(() => parsePipedAudio({'audioStreams': []}),
        throwsA(isA<StreamUnavailableException>()));
    expect(() => parseInvidiousAudio({'error': 'blocked'}, Uri.parse('https://x')),
        throwsA(isA<StreamUnavailableException>()));
  });

  test('normalizeServerUrl', () {
    expect(normalizeServerUrl(' inv.example/ ').toString(), 'https://inv.example');
    expect(normalizeServerUrl('http://192.168.1.2:3000').toString(), 'http://192.168.1.2:3000');
    expect(normalizeServerUrl(''), isNull);
    expect(normalizeServerUrl('ftp://x'), isNull);
    // Hardening: plain HTTP only on the local network, no credentials,
    // query, fragment or whitespace.
    expect(normalizeServerUrl('http://inv.example'), isNull);
    expect(normalizeServerUrl('http://172.32.0.1'), isNull);
    expect(normalizeServerUrl('http://nas.local:3000').toString(), 'http://nas.local:3000');
    expect(normalizeServerUrl('https://user:pw@inv.example'), isNull);
    expect(normalizeServerUrl('https://inv.example/?a=1'), isNull);
    expect(normalizeServerUrl('https://inv.example/#x'), isNull);
    expect(normalizeServerUrl('https://inv example'), isNull);
  });
}
