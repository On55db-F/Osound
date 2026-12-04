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
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONObject
import org.schabi.newpipe.extractor.NewPipe
import org.schabi.newpipe.extractor.ServiceList
import org.schabi.newpipe.extractor.localization.Localization
import org.schabi.newpipe.extractor.stream.StreamInfoItem
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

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

        val executor = Executors.newCachedThreadPool().also { extractorExecutor = it }
        poTokenManager = PoTokenManager(
            context = applicationContext,
            ioExecutor = executor,
            mainHandler = mainHandler
        )

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "lastExitReason" -> result.success(lastExitReport())
                    else -> result.notImplemented()
                }
            }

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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SYSTEM_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openSoundSettings" -> {
                        try {
                            startActivity(Intent(Settings.ACTION_SOUND_SETTINGS))
                        } catch (_: Exception) {
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, EXTRACTOR_CHANNEL)
            .setMethodCallHandler { call, result ->
                val activeExecutor = extractorExecutor ?: Executors.newCachedThreadPool().also {
                    extractorExecutor = it
                }
                when (call.method) {
                    "refreshPoToken" -> {
                        val force = call.argument<Boolean>("force") ?: true
                        poTokenManager.getOrRefresh(forceRefresh = force) { res ->
                            res.onSuccess { session ->
                                postSuccess(
                                    result,
                                    mapOf(
                                        "visitorData" to session.visitorData,
                                        "poToken" to session.poToken,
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
                        activeExecutor.execute {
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

                        poTokenManager.getOrRefresh(
                            forceRefresh = false,
                            contentBinding = trackId
                        ) { tokenResult ->
                            activeExecutor.execute {
                                try {
                                    ensureExtractorInitialized()
                                    val session = tokenResult.getOrNull()
                                    val watchUrl = "https://www.youtube.com/watch?v=$trackId"
                                    val extractor = ServiceList.YouTube.getStreamExtractor(watchUrl)
                                    extractor.fetchPage()

                                    val candidates = extractor.audioStreams
                                        .filter { stream ->
                                            val candidateStrategy =
                                                stream.format?.mimeType ?: "newpipe_audio"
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
                        activeExecutor.execute {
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
                        activeExecutor.execute {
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

        val updaterChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, Updater.CHANNEL)
        updater = Updater(this, updaterChannel).also { u ->
            updaterChannel.setMethodCallHandler { call, result -> u.handle(call, result) }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        updater?.dispose()
        updater = null
        if (::poTokenManager.isInitialized) {
            poTokenManager.dispose()
        }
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

    private fun lastExitReport(): String? {
        val parts = mutableListOf<String>()
        val crashFile = File(filesDir, CRASH_FILE)
        if (crashFile.exists()) {
            parts += crashFile.readText().take(MAX_REPORT_CHARS)
            crashFile.delete()
        }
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
            ApplicationExitInfo.REASON_EXIT_SELF -> return null
            ApplicationExitInfo.REASON_USER_REQUESTED -> return null
            ApplicationExitInfo.REASON_USER_STOPPED -> return null
            else -> "raison ${info.reason}"
        }
        val time = SimpleDateFormat("dd/MM HH:mm:ss", Locale.FRANCE).format(Date(info.timestamp))
        val header = "$reason, le $time" +
            (info.description?.let { " ($it)" } ?: "")

        val trace = try {
            info.traceInputStream?.use { stream ->
                val bytes = ByteArray(MAX_REPORT_CHARS)
                val read = stream.read(bytes)
                if (read > 0) String(bytes, 0, read) else null
            }
        } catch (_: Exception) {
            null
        }
        return if (trace.isNullOrBlank()) header else "$header\n$trace"
    }

    private data class PoTokenSession(
        val visitorData: String,
        val poToken: String,
        val createdAtMs: Long = System.currentTimeMillis()
    )

    /**
     * Fournisseur de PoToken : à implémenter avec la logique BotGuard/WebView
     * de PipePipe ou votre générateur externe (contentBinding = videoId ou visitorData).
     */
    private fun interface PoTokenProvider {
        fun mintPoToken(
            context: Context,
            visitorData: String,
            contentBinding: String?,
            onComplete: (Result<String>) -> Unit
        )
    }

    private class PoTokenManager(
        private val context: Context,
        private val ioExecutor: ExecutorService,
        private val mainHandler: Handler,
        private val tokenProvider: PoTokenProvider = PoTokenProvider { _, _, _, cb ->
            // Remplacer ici par l'exécution BotGuard/WebView de PipePipe lorsque
            // vous intégrez son générateur de PoToken ; renvoie "" tant qu'aucun
            // générateur BotGuard n'est branché pour éviter de renvoyer un faux jeton.
            cb(Result.success(""))
        }
    ) {
        private val prefs = context.getSharedPreferences(POTOKEN_PREFS, Context.MODE_PRIVATE)
        private val httpClient = OkHttpClient.Builder()
            .connectTimeout(10, TimeUnit.SECONDS)
            .readTimeout(15, TimeUnit.SECONDS)
            .build()

        @Volatile
        private var currentSession: PoTokenSession? = loadPersistedSession()

        @Volatile
        private var manualOverride: PoTokenSession? = null

        @Volatile
        private var activeWebView: WebView? = null

        private val maxAgeMs = 6 * 60 * 60 * 1000L

        fun getOrRefresh(
            forceRefresh: Boolean,
            contentBinding: String? = null,
            onDone: (Result<PoTokenSession>) -> Unit
        ) {
            manualOverride?.let { manual ->
                if (manual.visitorData.isNotEmpty() || manual.poToken.isNotEmpty()) {
                    onDone(Result.success(manual))
                    return
                }
            }

            val existing = currentSession
            val expired = existing == null ||
                (System.currentTimeMillis() - existing.createdAtMs) > maxAgeMs

            if (!forceRefresh && existing != null && !expired) {
                onDone(Result.success(existing))
                return
            }

            ioExecutor.execute {
                try {
                    val visitorData = fetchVisitorData(existing?.visitorData)
                    mainHandler.post {
                        try {
                            val webView = activeWebView ?: WebView(context).apply {
                                settings.javaScriptEnabled = true
                                settings.domStorageEnabled = true
                                settings.cacheMode = WebSettings.LOAD_DEFAULT
                                activeWebView = this
                            }
                            tokenProvider.mintPoToken(
                                context = webView.context,
                                visitorData = visitorData,
                                contentBinding = contentBinding
                            ) { tokenRes ->
                                val mintedToken = tokenRes.getOrElse { "" }
                                val session = PoTokenSession(
                                    visitorData = visitorData,
                                    poToken = mintedToken.ifBlank { existing?.poToken.orEmpty() },
                                    createdAtMs = System.currentTimeMillis()
                                )
                                currentSession = session
                                persistSession(session)
                                onDone(Result.success(session))
                            }
                        } catch (e: Exception) {
                            onDone(Result.failure(e))
                        }
                    }
                } catch (e: Exception) {
                    mainHandler.post { onDone(Result.failure(e)) }
                }
            }
        }

        fun setManual(visitorData: String, poToken: String) {
            val cleanVisitor = visitorData.trim()
            val cleanToken = poToken.trim()
            manualOverride = if (cleanVisitor.isEmpty() && cleanToken.isEmpty()) {
                null
            } else {
                PoTokenSession(
                    visitorData = cleanVisitor,
                    poToken = cleanToken,
                    createdAtMs = System.currentTimeMillis()
                )
            }
        }

        fun dispose() {
            mainHandler.post {
                activeWebView?.apply {
                    stopLoading()
                    removeAllViews()
                    destroy()
                }
                activeWebView = null
            }
        }

        private fun fetchVisitorData(fallback: String?): String {
            val bodyJson = JSONObject().apply {
                put(
                    "context",
                    JSONObject().apply {
                        put(
                            "client",
                            JSONObject().apply {
                                put("clientName", "WEB")
                                put("clientVersion", "2.20261201.01.00")
                                put("platform", "DESKTOP")
                            }
                        )
                    }
                )
            }
            val request = Request.Builder()
                .url("https://www.youtube.com/youtubei/v1/visitor_id?prettyPrint=false")
                .header("Content-Type", "application/json")
                .header(
                    "User-Agent",
                    "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:128.0) Gecko/20100101 Firefox/128.0"
                )
                .post(bodyJson.toString().toRequestBody("application/json".toMediaType()))
                .build()

            return try {
                httpClient.newCall(request).execute().use { resp ->
                    if (!resp.isSuccessful) return fallback.orEmpty()
                    val raw = resp.body?.string().orEmpty()
                    val root = JSONObject(raw)
                    val visitor = root
                        .optJSONObject("responseContext")
                        ?.optString("visitorData")
                        .orEmpty()
                    visitor.ifBlank { fallback.orEmpty() }
                }
            } catch (_: Exception) {
                fallback.orEmpty()
            }
        }

        private fun loadPersistedSession(): PoTokenSession? {
            val visitor = prefs.getString(KEY_VISITOR_DATA, null).orEmpty()
            val token = prefs.getString(KEY_PO_TOKEN, null).orEmpty()
            val ts = prefs.getLong(KEY_CREATED_AT, 0L)
            if (visitor.isEmpty() && token.isEmpty()) return null
            if (System.currentTimeMillis() - ts > maxAgeMs) return null
            return PoTokenSession(visitorData = visitor, poToken = token, createdAtMs = ts)
        }

        private fun persistSession(session: PoTokenSession) {
            prefs.edit()
                .putString(KEY_VISITOR_DATA, session.visitorData)
                .putString(KEY_PO_TOKEN, session.poToken)
                .putLong(KEY_CREATED_AT, session.createdAtMs)
                .apply()
        }
    }

    companion object {
        private const val CHANNEL = "org.osound/diagnostics"
        private const val SECURITY_CHANNEL = "org.osound/security"
        private const val SYSTEM_CHANNEL = "org.osound/system"
        private const val EXTRACTOR_CHANNEL = "osound/extractor"
        private const val POTOKEN_PREFS = "osound_potoken_session"
        private const val KEY_VISITOR_DATA = "visitor_data"
        private const val KEY_PO_TOKEN = "po_token"
        private const val KEY_CREATED_AT = "created_at_ms"
        private const val CRASH_FILE = "last_crash.txt"
        private const val PREFS = "osound_diagnostics"
        private const val KEY_LAST_EXIT = "last_exit_timestamp"
        private const val MAX_REPORT_CHARS = 6000

        @Volatile
        private var crashRecorderInstalled = false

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
                }
                previous?.uncaughtException(thread, error)
            }
        }
    }
}
