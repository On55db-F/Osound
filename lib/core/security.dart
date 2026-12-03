// =============================================================================
// Security layer: native switches that harden the app (Android).
//
//  - Private screen (FLAG_SECURE): the app's content is hidden in the recent
//    apps screen and screenshots / screen recordings show a black screen.
//    Off by default; Settings > "Confidentialité et sécurité".
//
// Other protections are static and need no switch: HTTPS only
// (network_security_config.xml), no cloud backup or device-to-device
// transfer of the app's data (allowBackup="false", data_extraction_rules.xml),
// no advertising ID, verified updates (Updater.kt), validated settings
// (AppSettings, normalizeServerUrl).
// =============================================================================

import 'dart:io';

import 'package:flutter/services.dart';

const _channel = MethodChannel('org.osound/security');

/// True where [setPrivateScreen] has an effect.
bool get privateScreenSupported => Platform.isAndroid;

/// Turns the private screen on or off. Never throws.
Future<void> setPrivateScreen(bool enabled) async {
  if (!privateScreenSupported) return;
  try {
    await _channel.invokeMethod<void>('setPrivateScreen', enabled);
  } catch (_) {}
}
