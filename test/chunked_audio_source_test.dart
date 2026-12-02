// Tests du téléchargement par morceaux contre un petit serveur HTTP local
// qui gère les requêtes Range, comme les serveurs audio de YouTube.

// ignore_for_file: experimental_member_use

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:osound/audio/chunked_audio_source.dart';
import 'package:osound/data/sources/music_source.dart';

void main() {
  late HttpServer server;
  late Uint8List file;
  final rangesSeen = <String>[];
  var forbidden = false;

  setUpAll(() async {
    // Fichier de 1,3 Mo : 3 morceaux de 512 Ko.
    file = Uint8List.fromList(
        List.generate(ChunkedAudioSource.chunkSize * 2 + 300000, (i) => i % 251));
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final range = request.headers.value('range');
      rangesSeen.add(range ?? '');
      if (forbidden) {
        request.response.statusCode = 403;
        await request.response.close();
        return;
      }
      final match = RegExp(r'bytes=(\d+)-(\d+)').firstMatch(range ?? '');
      final start = int.parse(match!.group(1)!);
      final end = int.parse(match.group(2)!).clamp(0, file.length - 1);
      request.response
        ..statusCode = 206
        ..headers.set('content-range', 'bytes $start-$end/${file.length}')
        ..headers.contentLength = end - start + 1
        ..add(file.sublist(start, end + 1));
      await request.response.close();
    });
  });

  tearDownAll(() => server.close(force: true));
  setUp(() {
    rangesSeen.clear();
    forbidden = false;
  });

  ResolvedStream streamFor({int? length}) => ResolvedStream(
        url: Uri.parse('http://127.0.0.1:${server.port}/audio'),
        mimeType: 'audio/mp4; codecs="mp4a.40.2"',
        contentLength: length,
      );

  test('télécharge tout le fichier en morceaux bornés', () async {
    Object? fatal;
    final source = ChunkedAudioSource(streamFor(), onFatalError: (e) => fatal = e);
    final response = await source.request();
    expect(response.sourceLength, file.length);
    expect(response.contentType, 'audio/mp4');
    final bytes = await response.stream.expand((b) => b).toList();
    expect(bytes, file);
    expect(fatal, isNull);
    // 1 requête pour la taille + 3 morceaux, jamais de Range ouverte.
    expect(rangesSeen, [
      'bytes=0-1',
      'bytes=0-524287',
      'bytes=524288-1048575',
      'bytes=1048576-${file.length - 1}',
    ]);
  });

  test('sert une plage demandée par le lecteur (seek)', () async {
    final source =
        ChunkedAudioSource(streamFor(length: file.length), onFatalError: (_) {});
    final response = await source.request(600000, 700000);
    expect(response.offset, 600000);
    expect(response.contentLength, 100000);
    final bytes = await response.stream.expand((b) => b).toList();
    expect(bytes, file.sublist(600000, 700000));
  });

  test('un 403 est remonté au handler au lieu de bloquer', () async {
    forbidden = true;
    Object? fatal;
    final source = ChunkedAudioSource(streamFor(length: file.length),
        onFatalError: (e) => fatal = e);
    final response = await source.request();
    await expectLater(response.stream.drain<void>(), throwsA(anything));
    expect(fatal.toString(), contains('403'));
  });
}
