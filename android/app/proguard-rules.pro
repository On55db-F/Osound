# R8 rules for release builds: keep audio_service classes called through
# reflection by the system (MediaBrowserService).
-keep class com.ryanheise.audioservice.** { *; }
-keep class org.mozilla.javascript.** { *; }
-keep class org.mozilla.classfile.ClassFileWriter
-dontwarn org.mozilla.javascript.tools.**
