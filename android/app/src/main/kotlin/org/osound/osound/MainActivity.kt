package org.osound.osound

import com.ryanheise.audioservice.AudioServiceActivity

// audio_service requires the main activity to extend AudioServiceActivity
// (not FlutterActivity): the Flutter engine is then shared with the
// background playback service.
class MainActivity : AudioServiceActivity()
