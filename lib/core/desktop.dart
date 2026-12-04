// =============================================================================
// Osound on computers (Windows, Linux, macOS).
//
// The app is the same as on phones; this file only holds what differs:
//
//  - Player: just_audio has no native player on Windows and Linux, so
//    playback goes through libmpv (just_audio_media_kit). macOS keeps
//    just_audio's own AVPlayer, like iOS.
//  - System media controls: audio_service drives them through the same
//    handler as on phones. Windows: media overlay and media keys (SMTC,
//    audio_service_win). Linux: MPRIS (audio_service_mpris), which desktop
//    environments use for their media widgets and the media keys. macOS:
//    Now Playing and the media keys, built into audio_service.
//  - Window: size at launch, and the close button follows the "In the
//    background" setting (providers/app_close_provider.dart).
// =============================================================================

import 'dart:io' show Directory, File, Platform, exit;
import 'dart:ui' show PlatformDispatcher, Size;

import 'package:audio_service_platform_interface/audio_service_platform_interface.dart';
import 'package:audio_service_platform_interface/no_op_audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:window_manager/window_manager.dart';

/// Windows, Linux or macOS.
bool get isDesktop =>
    !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

/// Name shown by the system media controls (Linux media widgets, Windows
/// overlay) and used for the Linux MPRIS bus name.
const kDesktopPlayerName = 'Osound';

/// Window size at launch: the phone layout, as tall as the screen allows.
const _preferredSize = Size(460, 860);
const _minimumSize = Size(360, 560);

/// Prepares the player and the window. Call once, before runApp.
Future<void> initDesktop() async {
  if (!isDesktop) return;

  // Windows and Linux: libmpv behind just_audio (bundled with the app).
  if (Platform.isWindows || Platform.isLinux) {
    JustAudioMediaKit.title = kDesktopPlayerName; // name in the volume mixer
    JustAudioMediaKit.ensureInitialized(
        linux: true, windows: true, libmpv: _bundledLibmpv());
  }

  // Linux: MPRIS needs the session D-Bus. Without it (rare: minimal
  // window managers started without a session bus), audio_service would
  // fail to start and take the app down: play without system controls.
  if (Platform.isLinux && !_hasSessionBus()) {
    AudioServicePlatform.instance = NoOpAudioService();
  }

  await windowManager.ensureInitialized();
  await windowManager.setTitle('Osound');
  await windowManager.setMinimumSize(_minimumSize);
  await windowManager.setSize(_launchSize());
  await windowManager.center();
}

/// Linux AppImage: the libmpv bundled inside it, by full path, so the one
/// that matches the bundled codecs is used even when the system has its own
/// libmpv. Null elsewhere (media_kit then finds the system's or the one
/// bundled on Windows).
String? _bundledLibmpv() {
  if (!Platform.isLinux) return null;
  final appDir = Platform.environment['APPDIR'];
  if (appDir == null || appDir.isEmpty) return null;
  try {
    for (final f in Directory('$appDir/usr/lib').listSync()) {
      final name = f.uri.pathSegments.last;
      if (f is File && name.startsWith('libmpv.so.')) return f.path;
    }
  } catch (_) {}
  return null;
}

bool _hasSessionBus() {
  final env = Platform.environment;
  if ((env['DBUS_SESSION_BUS_ADDRESS'] ?? '').isNotEmpty) return true;
  final runtime = env['XDG_RUNTIME_DIR'];
  return runtime != null && File('$runtime/bus').existsSync();
}

/// [_preferredSize], made smaller on short screens (1366×768 laptops…).
Size _launchSize() {
  final displays = PlatformDispatcher.instance.displays;
  if (displays.isEmpty) return const Size(460, 720);
  final d = displays.first;
  final screen = d.size / d.devicePixelRatio;
  if (screen.height <= 0) return const Size(460, 720);
  final height = (screen.height - 120).clamp(_minimumSize.height, _preferredSize.height);
  return Size(_preferredSize.width, height.toDouble());
}

/// Quits Osound for good (player already released by the caller).
Future<void> quitDesktopApp() async {
  try {
    await windowManager.setPreventClose(false);
    await windowManager.destroy();
  } catch (_) {
    // Window already gone.
  }
  exit(0);
}

/// Opens [url] in the default browser.
Future<bool> openInBrowser(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
