package org.osound.osound

import com.ryanheise.audioservice.AudioServiceActivity

// audio_service exige que l'activité principale hérite d'AudioServiceActivity
// (et non FlutterActivity) : le moteur Flutter est ainsi partagé avec le
// service de lecture en arrière-plan.
class MainActivity : AudioServiceActivity()
