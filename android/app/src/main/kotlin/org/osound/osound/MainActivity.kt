package org.osound.osound

import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

// audio_service requires the main activity to extend AudioServiceActivity
// (not FlutterActivity): the Flutter engine is then shared with the
// background playback service.
//
// Diagnostics: this activity also records why the app stopped last time, so
// the in-app diagnostics log (lib/core/diagnostics.dart) can show it on the
// next launch:
//  - a Java/Kotlin crash: its stack trace, written to a private file by an
//    uncaught exception handler;
//  - since Android 11: the system's exit reason (crash, native crash,
//    "app not responding" with its thread dump, killed for memory…).
// Nothing leaves the phone.
class MainActivity : AudioServiceActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        installCrashRecorder(applicationContext)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "lastExitReason" -> result.success(lastExitReport())
                    else -> result.notImplemented()
                }
            }

        // Security layer (lib/core/security.dart): private screen.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURITY_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setPrivateScreen" -> {
                        if (call.arguments == true) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        // Volume limiter screen (lib/core/system_sound.dart): opens the
        // system sound settings, where Android shows its hearing protection.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SYSTEM_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openSoundSettings" -> {
                        try {
                            startActivity(Intent(Settings.ACTION_SOUND_SETTINGS))
                        } catch (_: Exception) {
                            // No settings app answering this intent: ignore.
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        // Built-in updater (see Updater.kt).
        val updaterChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, Updater.CHANNEL)
        updater = Updater(this, updaterChannel).also { u ->
            updaterChannel.setMethodCallHandler { call, result -> u.handle(call, result) }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        updater?.dispose()
        updater = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private var updater: Updater? = null

    /** Report of the last abnormal exit not shown yet, or null. */
    private fun lastExitReport(): String? {
        val parts = mutableListOf<String>()

        // 1. Stack trace saved by our own handler.
        val crashFile = File(filesDir, CRASH_FILE)
        if (crashFile.exists()) {
            parts += crashFile.readText().take(MAX_REPORT_CHARS)
            crashFile.delete()
        }

        // 2. What the system says (Android 11+).
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            systemExitReport()?.let { parts += it }
        }

        return if (parts.isEmpty()) null else parts.joinToString("\n")
    }

    private fun systemExitReport(): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return null
        val am = getSystemService(ActivityManager::class.java) ?: return null
        val info = am.getHistoricalProcessExitReasons(packageName, 0, 1).firstOrNull()
            ?: return null

        // Only report each exit once.
        val prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (prefs.getLong(KEY_LAST_EXIT, 0L) == info.timestamp) return null
        prefs.edit().putLong(KEY_LAST_EXIT, info.timestamp).apply()

        val reason = when (info.reason) {
            ApplicationExitInfo.REASON_ANR -> "l'application ne répondait plus (ANR)"
            ApplicationExitInfo.REASON_CRASH -> "plantage (Java/Kotlin)"
            ApplicationExitInfo.REASON_CRASH_NATIVE -> "plantage natif"
            ApplicationExitInfo.REASON_LOW_MEMORY -> "fermée par Android (mémoire insuffisante)"
            ApplicationExitInfo.REASON_EXCESSIVE_RESOURCE_USAGE -> "fermée par Android (ressources excessives)"
            ApplicationExitInfo.REASON_INITIALIZATION_FAILURE -> "échec d'initialisation"
            ApplicationExitInfo.REASON_SIGNALED -> "tuée par un signal"
            ApplicationExitInfo.REASON_EXIT_SELF -> return null // normal exit
            ApplicationExitInfo.REASON_USER_REQUESTED -> return null // force-stopped by the user
            ApplicationExitInfo.REASON_USER_STOPPED -> return null
            else -> "raison ${info.reason}"
        }
        val time = SimpleDateFormat("dd/MM HH:mm:ss", Locale.FRANCE).format(Date(info.timestamp))
        val header = "$reason, le $time" +
            (info.description?.let { " ($it)" } ?: "")

        // ANR: thread dump; native crash: tombstone. Keep the beginning,
        // which holds the main thread, and cap the size.
        val trace = try {
            info.traceInputStream?.use { stream ->
                val bytes = ByteArray(MAX_REPORT_CHARS)
                val read = stream.read(bytes)
                if (read > 0) String(bytes, 0, read) else null
            }
        } catch (e: Exception) {
            null
        }
        return if (trace.isNullOrBlank()) header else "$header\n$trace"
    }

    companion object {
        private const val CHANNEL = "org.osound/diagnostics"
        private const val SECURITY_CHANNEL = "org.osound/security"
        private const val SYSTEM_CHANNEL = "org.osound/system"
        private const val CRASH_FILE = "last_crash.txt"
        private const val PREFS = "osound_diagnostics"
        private const val KEY_LAST_EXIT = "last_exit_timestamp"
        private const val MAX_REPORT_CHARS = 6000

        @Volatile
        private var crashRecorderInstalled = false

        /**
         * Writes the stack trace of any uncaught Java/Kotlin exception (in the
         * activity, the playback service or any thread) to a private file,
         * then lets the previous handler crash the app as usual.
         */
        fun installCrashRecorder(context: Context) {
            if (crashRecorderInstalled) return
            crashRecorderInstalled = true
            val previous = Thread.getDefaultUncaughtExceptionHandler()
            Thread.setDefaultUncaughtExceptionHandler { thread, error ->
                try {
                    val trace = android.util.Log.getStackTraceString(error)
                    File(context.filesDir, CRASH_FILE).writeText(
                        "plantage dans le thread « ${thread.name} » : $error\n$trace"
                    )
                } catch (_: Throwable) {
                    // Never hide the original crash.
                }
                previous?.uncaughtException(thread, error)
            }
        }
    }
}
