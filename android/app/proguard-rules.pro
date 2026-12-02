# Règles R8 pour les builds release : on garde les classes d'audio_service
# appelées par réflexion par le système (MediaBrowserService).
-keep class com.ryanheise.audioservice.** { *; }
