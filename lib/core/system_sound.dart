// =============================================================================
// Shortcut to the system's sound settings, where Android shows its hearing
// protection ("sound dose" on phones that support it). Android only: iOS
// doesn't let apps open a specific Settings page, so the Volume limiter
// screen gives the path in words there.
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('org.osound/system');

bool get canOpenSoundSettings =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Opens Android's sound settings. Never throws.
Future<void> openSoundSettings() async {
  if (!canOpenSoundSettings) return;
  try {
    await _channel.invokeMethod<void>('openSoundSettings');
  } catch (_) {}
}
