package org.osound.osound

import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.WindowManager
import android.webkit.WebSettings
import android.webkit.WebView
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.schabi.newpipe.extractor.NewPipe
import org.schabi.newpipe.extractor.ServiceList
import org.schabi.newpipe.extractor.localization.Localization
import org.schabi.newpipe.extractor.playlist.PlaylistInfoItem
import org.schabi.newpipe.extractor.stream.StreamInfoItem
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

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

    private var updater: Updater? = null
    private var extractorExecutor: ExecutorService? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private lateinit var poTokenManager: PoTokenManager

    override fun onCreate(savedInstanceState: Bundle?) {
        installCrashRecorder(applicationContext)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        extractorExecutor = Executors.newCachedThreadPool()
        poTokenManager = PoTokenManager(this)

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

        // PipePipe / PoToken extractor bridge (lib/data/sources/pipepipe/pipepipe_source.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, EXTRACTOR_CHANNEL)
            .setMethodCallHandler { call, result ->
                val executor = extractorExecutor ?: Executors.newCachedThreadPool().also {
                    extractorExecutor = it
                }
                when (call.method) {
                    "refreshPoToken" -> {
                        val force = call.argument<Boolean>("force") ?: true
                        poTokenManager.getOrRefresh(force) { res ->
                            res.onSuccess { session ->
                                postSuccess(
                                    result,
                                    mapOf(
                                        "visitorData" to session.visitorData,
                                        "hasPoToken" to session.poToken.isNotEmpty()
                                    )
                                )
                            }.onFailure { err ->
                                postError(result, "POTOKEN_ERROR", err.message)
                            }
                        }
                    }

                    "setManualPoToken" -> {
                        val visitorData = call.argument<String>("visitorData") ?: ""
                        val poToken = call.argument<String>("poToken") ?: ""
                        poTokenManager.setManual(visitorData, poToken)
                        result.success(true)
                    }

                    "search" -> {
                        val query = call.argument<String>("query").orEmpty()
                        executor.execute {
                            try {
                                ensureExtractorInitialized()
                                val extractor = ServiceList.YouTube.getSearchExtractor(query)
                                extractor.fetchPage()

                                val tracks = extractor.initialPage.items
                                    .filterIsInstance<StreamInfoItem>()
                                    .mapNotNull { mapStreamItemToTrack(it) }

                                postSuccess(result, tracks)
                            } catch (e: Exception) {
                                postError(result, "SEARCH_ERROR", e.message)
                            }
                        }
                    }

                    "resolveStream" -> {
                        val trackId = call.argument<String>("trackId")
                        val prefetch = call.argument<Boolean>("prefetch") ?: false
                        val excludedStrategies =
                            call.argument<List<String>>("excludedStrategies") ?: emptyList()

                        if (trackId.isNullOrBlank()) {
                            result.error("INVALID_ARGS", "trackId manquant", null)
                            return@setMethodCallHandler
                        }

                        poTokenManager.getOrRefresh(forceRefresh = false) { tokenResult ->
                            executor.execute {
                                try {
                                    ensureExtractorInitialized()
                                    val session = tokenResult.getOrNull()
                                    val watchUrl = "https://www.youtube.com/watch?v=$trackId"
                                    val extractor = ServiceList.YouTube.getStreamExtractor(watchUrl)
                                    extractor.fetchPage()

                                    val candidates = extractor.audioStreams
                                        .filter { stream ->
                                            val candidateStrategy = stream.format?.mimeType ?: "newpipe_audio"
                                            candidateStrategy !in excludedStrategies
                                        }
                                        .ifEmpty { extractor.audioStreams }

                                    val chosen = if (prefetch) {
                                        candidates.minByOrNull { it.averageBitrate }
                                    } else {
                                        candidates.maxByOrNull { it.averageBitrate }
                                    } ?: throw IllegalStateException("Aucun flux audio trouvé pour $trackId")

                                    val headers = mutableMapOf<String, String>(
                                        "User-Agent" to "com.google.android.youtube/19.29.37 (Linux; U; Android 14)"
                                    )
                                    if (!session?.visitorData.isNullOrBlank()) {
                                        headers["X-Goog-Visitor-Id"] = session!!.visitorData
                                    }
                                    if (!session?.poToken.isNullOrBlank()) {
                                        headers["X-Po-Token"] = session!!.poToken
                                    }

                                    val payload = mapOf<String, Any?>(
                                        "url" to chosen.content,
                                        "headers" to headers,
                                        "mimeType" to chosen.format?.mimeType,
                                        "bitrate" to chosen.averageBitrate,
                                        "expiresAtMs" to (System.currentTimeMillis() + 5L * 60 * 60 * 1000L),
                                        "strategy" to if (prefetch) "newpipe_prefetch" else "newpipe_audio",
                                        "origin" to "pipepipe",
                                        "workingServers" to 1
                                    )
                                    postSuccess(result, payload)
                                } catch (e: Exception) {
                                    postError(result, "RESOLVE_ERROR", e.message)
                                }
                            }
                        }
                    }

                    "playlist" -> {
                        val playlistId = call.argument<String>("playlistId").orEmpty()
                        executor.execute {
                            try {
                                ensureExtractorInitialized()
                                val playlistUrl = if (playlistId.startsWith("http")) {
                                    playlistId
                                } else {
                                    "https://www.youtube.com/playlist?list=$playlistId"
                                }
                                val extractor = ServiceList.YouTube.getPlaylistExtractor(playlistUrl)
                                extractor.fetchPage()

                                val playlistName = extractor.name.ifBlank { playlistId }
                                val tracks = extractor.initialPage.items
                                    .filterIsInstance<StreamInfoItem>()
                                    .mapNotNull { mapStreamItemToTrack(it) }

                                postSuccess(
                                    result,
                                    mapOf(
                                        "name" to playlistName,
                                        "tracks" to tracks
                                    )
                                )
                            } catch (e: Exception) {
                                postError(result, "PLAYLIST_ERROR", e.message)
                            }
                        }
                    }

                    "related" -> {
                        val trackId = call.argument<String>("trackId").orEmpty()
                        executor.execute {
                            try {
                                ensureExtractorInitialized()
                                val watchUrl = "https://www.youtube.com/watch?v=$trackId"
                                val extractor = ServiceList.YouTube.getStreamExtractor(watchUrl)
                                extractor.fetchPage()

                                val tracks = extractor.relatedItems?.items
                                    ?.filterIsInstance<StreamInfoItem>()
                                    ?.mapNotNull { mapStreamItemToTrack(it) }
                                    .orEmpty()

                                postSuccess(result, tracks)
                            } catch (e: Exception) {
                                postError(result, "RELATED_ERROR", e.message)
                            }
                        }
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
        extractorExecutor?.shutdownNow()
        extractorExecutor = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun ensureExtractorInitialized() {
        if (NewPipe.getDownloader() == null) {
            NewPipe.init(OkHttpDownloader(), Localization.DEFAULT)
        }
    }

    private fun mapStreamItemToTrack(item: StreamInfoItem): Map<String, Any?>? {
        val videoId = extractVideoId(item.url) ?: return null
        return mapOf(
            "id" to videoId,
            "title" to item.name,
            "artist" to (item.uploaderName ?: ""),
            "album" to null,
            "thumbnailUrl" to item.thumbnails.firstOrNull()?.url,
            "durationMs" to if (item.duration >= 0) item.duration * 1000L else null
        )
    }

    private fun extractVideoId(url: String?): String? {
        if (url.isNullOrBlank()) return null
        val uri = Uri.parse(url)
        uri.getQueryParameter("v")?.takeIf { it.isNotBlank() }?.let { return it }
        val last = uri.lastPathSegment
        return if (!last.isNullOrBlank() && last != "watch") last else null
    }

    private fun postSuccess(result: MethodChannel.Result, value: Any?) {
        mainHandler.post { result.success(value) }
    }

    private fun postError(result: MethodChannel.Result, code: String, message: String?) {
        mainHandler.post { result.error(code, message, null) }
    }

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

    private data class PoTokenSession(
        val visitorData: String,
        val poToken: String,
        val createdAtMs: Long = System.currentTimeMillis()
    )

    private class PoTokenManager(private val context: Context) {
        @Volatile
        private var currentSession: PoTokenSession? = null
        private val maxAgeMs = 6 * 60 * 60 * 1000L

        fun getOrRefresh(forceRefresh: Boolean, onDone: (Result<PoTokenSession>) -> Unit) {
            val existing = currentSession
            val expired = existing == null ||
                (System.currentTimeMillis() - existing.createdAtMs) > maxAgeMs

            if (!forceRefresh && existing != null && !expired) {
                onDone(Result.success(existing))
                return
            }

            Handler(Looper.getMainLooper()).post {
                try {
                    val webView = WebView(context).apply {
                        settings.javaScriptEnabled = true
                        settings.domStorageEnabled = true
                        settings.cacheMode = WebSettings.LOAD_DEFAULT
                    }
                    // TODO: Brancher ici la génération réelle de visitorData et poToken
                    // issue de votre intégration PipePipe, puis mettre à jour `currentSession`.
                    val session = PoTokenSession(
                        visitorData = existing?.visitorData.orEmpty(),
                        poToken = existing?.poToken.orEmpty(),
                        createdAtMs = System.currentTimeMillis()
                    )
                    currentSession = session
                    onDone(Result.success(session))
                } catch (e: Exception) {
                    onDone(Result.failure(e))
                }
            }
        }

        fun setManual(visitorData: String, poToken: String) {
            currentSession = PoTokenSession(
                visitorData = visitorData.trim(),
                poToken = poToken.trim(),
                createdAtMs = System.currentTimeMillis()
            )
        }
    }

    companion object {
        private const val CHANNEL = "org.osound/diagnostics"
        private const val SECURITY_CHANNEL = "org.osound/security"
        private const val SYSTEM_CHANNEL = "org.osound/system"
        private const val EXTRACTOR_CHANNEL = "osound/extractor"
        private const val CRASH_FILE = "last_crash.txt"
        private const val PREFS = "osound_diagnostics"
        private const val KEY_LAST_EXIT = "last_exit_timestamp"
        private const val MAX_REPORT_CHARS = 6000

        @Volatile
        private var crashRecorderInstalled = false

        /**
- Writes the stack trace of any uncaught Java/Kotlin exception (in the
- activity, the playback service or any thread) to a private file,
- then lets the previous handler crash the app as usual.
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
