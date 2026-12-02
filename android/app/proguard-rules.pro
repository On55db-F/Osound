# R8 rules for release builds: keep audio_service classes called through
# reflection by the system (MediaBrowserService).
-keep class com.ryanheise.audioservice.** { *; }
