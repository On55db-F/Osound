// =============================================================================
// One HTTP client for the whole app.
//
// Search (InnerTube), the Invidious/Piped API, the URL checks and the audio
// download all go through the same connection pool. A connection opened to
// check a stream URL is then reused by the audio download (keep-alive):
// no new TCP + TLS handshake, which saves a few hundred milliseconds before
// the first sound on mobile networks, and radio/CPU work.
//
// Audio requests send "Accept-Encoding: identity", so automatic
// decompression (needed for gzip JSON) never touches audio bytes.
// =============================================================================

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

final HttpClient sharedHttpClient = HttpClient()
  ..connectionTimeout = const Duration(seconds: 10)
  // Idle connections are kept a little while for the next request, then
  // closed so the radio can sleep.
  ..idleTimeout = const Duration(seconds: 30);

/// A Dio instance that uses [sharedHttpClient]. Never call `close()` on it:
/// that would close the shared pool for the whole app.
Dio createSharedDio(BaseOptions options) => Dio(options)
  ..httpClientAdapter =
      IOHttpClientAdapter(createHttpClient: () => sharedHttpClient);
