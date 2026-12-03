package org.osound.osound

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.content.pm.Signature
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest
import java.util.concurrent.Executors

/**
 * Native side of the built-in updater (lib/data/update/).
 *
 * Dart downloads the release APK from the official GitHub repository; this
 * class then:
 *  - describes the device (app version, supported ABIs) so Dart can pick the
 *    right release asset;
 *  - checks the downloaded file (SHA-256, package name, version, and that it
 *    is signed with the SAME certificate as the installed app);
 *  - installs it over the current app with a PackageInstaller session
 *    (Android's normal update flow: user data is kept);
 *  - cleans up: the APK is deleted as soon as Android has its own copy, and
 *    leftovers (download folder, unfinished install sessions) are removed at
 *    the next launch.
 *
 * Android itself also refuses an update signed with another key; the check
 * here only gives a clear message before the system dialog.
 */
class Updater(private val activity: Activity, private val channel: MethodChannel) {

    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var receiverRegistered = false

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "deviceInfo" -> result.success(deviceInfo())
            "canInstall" -> result.success(canInstall())
            "openInstallSettings" -> {
                openInstallSettings()
                result.success(null)
            }
            "openUrl" -> {
                val url = call.argument<String>("url")
                if (url == null || !url.startsWith("https://")) {
                    result.error("bad_url", "Adresse refusée", null)
                } else {
                    activity.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                    result.success(null)
                }
            }
            "verify" -> background(result) {
                verify(
                    File(call.argument<String>("path")!!),
                    call.argument<String>("sha256"),
                    call.argument<String>("versionName")!!,
                )
            }
            "install" -> background(result) {
                install(File(call.argument<String>("path")!!))
                null
            }
            "cleanup" -> background(result) {
                cleanup()
                null
            }
            else -> result.notImplemented()
        }
    }

    fun dispose() {
        if (receiverRegistered) {
            try {
                activity.applicationContext.unregisterReceiver(statusReceiver)
            } catch (_: Exception) {
            }
            receiverRegistered = false
        }
        worker.shutdown()
    }

    // ------------------------------------------------------------------------
    // Device

    private fun deviceInfo(): Map<String, Any?> {
        val info = installedPackage()
        @Suppress("DEPRECATION")
        val versionCode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            info.versionCode.toLong()
        }
        return mapOf(
            "versionName" to info.versionName,
            "versionCode" to versionCode,
            // Most preferred first (e.g. arm64-v8a, armeabi-v7a, armeabi).
            "abis" to Build.SUPPORTED_ABIS.toList(),
            "sdkInt" to Build.VERSION.SDK_INT,
        )
    }

    private fun canInstall(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            activity.packageManager.canRequestPackageInstalls()

    /** Android 8+: "Install unknown apps" page for Osound. */
    private fun openInstallSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            activity.startActivity(
                Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:${activity.packageName}"),
                )
            )
        } else {
            activity.startActivity(Intent(Settings.ACTION_SECURITY_SETTINGS))
        }
    }

    // ------------------------------------------------------------------------
    // Verification

    /**
     * Returns null if [apk] can be installed, otherwise a short French reason
     * shown to the user (and the file is deleted).
     */
    private fun verify(apk: File, expectedSha256: String?, expectedVersion: String): String? {
        val reason = verifyReason(apk, expectedSha256, expectedVersion)
        if (reason != null) apk.delete()
        return reason
    }

    private fun verifyReason(apk: File, expectedSha256: String?, expectedVersion: String): String? {
        if (!apk.isFile) return "Fichier téléchargé introuvable"

        if (expectedSha256 != null && !sha256(apk).equals(expectedSha256, ignoreCase = true)) {
            return "Le fichier téléchargé est corrompu (empreinte SHA-256 différente)"
        }

        val archive = archivePackage(apk) ?: return "Ce fichier n'est pas une application Android valide"
        if (archive.packageName != activity.packageName) {
            return "Ce fichier n'est pas Osound (${archive.packageName})"
        }
        if (archive.versionName != expectedVersion) {
            return "Version inattendue dans le fichier (${archive.versionName})"
        }

        val installed = signerDigests(installedPackage())
        val update = signerDigests(archive)
        if (installed.isEmpty() || update.isEmpty()) {
            return "Impossible de lire la signature de l'application"
        }
        if (installed != update) {
            return "Signature différente de l'application installée : mise à jour refusée"
        }
        return null
    }

    @Suppress("DEPRECATION")
    private fun installedPackage(): PackageInfo {
        val pm = activity.packageManager
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            PackageManager.GET_SIGNING_CERTIFICATES
        } else {
            PackageManager.GET_SIGNATURES
        }
        return pm.getPackageInfo(activity.packageName, flags)
    }

    @Suppress("DEPRECATION")
    private fun archivePackage(apk: File): PackageInfo? {
        // Both flags on Android 9+: some versions only fill one of the two
        // fields for a file that isn't installed.
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            PackageManager.GET_SIGNING_CERTIFICATES or PackageManager.GET_SIGNATURES
        } else {
            PackageManager.GET_SIGNATURES
        }
        return activity.packageManager.getPackageArchiveInfo(apk.absolutePath, flags)
    }

    /** SHA-256 of each certificate currently signing the package. */
    @Suppress("DEPRECATION")
    private fun signerDigests(info: PackageInfo): Set<String> {
        val signatures: Array<Signature>? =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && info.signingInfo != null) {
                info.signingInfo!!.apkContentsSigners
            } else {
                info.signatures
            }
        return signatures.orEmpty().map { hex(digest(it.toByteArray())) }.toSet()
    }

    private fun sha256(file: File): String {
        val md = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { input ->
            val buffer = ByteArray(64 * 1024)
            while (true) {
                val read = input.read(buffer)
                if (read < 0) break
                md.update(buffer, 0, read)
            }
        }
        return hex(md.digest())
    }

    private fun digest(bytes: ByteArray) = MessageDigest.getInstance("SHA-256").digest(bytes)

    private fun hex(bytes: ByteArray) = bytes.joinToString("") { "%02x".format(it) }

    // ------------------------------------------------------------------------
    // Installation

    private fun install(apk: File) {
        registerStatusReceiver()
        val installer = activity.packageManager.packageInstaller
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
        params.setAppPackageName(activity.packageName)
        params.setSize(apk.length())
        val sessionId = installer.createSession(params)
        try {
            installer.openSession(sessionId).use { session ->
                session.openWrite("osound.apk", 0, apk.length()).use { out ->
                    apk.inputStream().use { it.copyTo(out, 64 * 1024) }
                    session.fsync(out)
                }
                // Android now has its own copy: the download is no longer needed.
                apk.delete()

                val intent = Intent(ACTION_INSTALL_STATUS).setPackage(activity.packageName)
                var flags = PendingIntent.FLAG_UPDATE_CURRENT
                // The system adds the result to the intent: it must be mutable.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) flags = flags or PendingIntent.FLAG_MUTABLE
                val pending = PendingIntent.getBroadcast(activity, sessionId, intent, flags)
                session.commit(pending.intentSender)
            }
        } catch (e: Exception) {
            try {
                installer.abandonSession(sessionId)
            } catch (_: Exception) {
            }
            throw e
        }
    }

    private val statusReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
            if (status == PackageInstaller.STATUS_PENDING_USER_ACTION) {
                // Android's own confirmation screen ("Update this app?").
                val confirm: Intent? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    intent.getParcelableExtra(Intent.EXTRA_INTENT)
                }
                if (confirm != null) {
                    activity.startActivity(confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    return
                }
            }
            // On success the app is replaced and restarted by the system, so
            // this mostly reports failures and cancellations.
            channel.invokeMethod(
                "installStatus",
                mapOf(
                    "status" to when (status) {
                        PackageInstaller.STATUS_SUCCESS -> "success"
                        PackageInstaller.STATUS_FAILURE_ABORTED -> "cancelled"
                        PackageInstaller.STATUS_FAILURE_CONFLICT,
                        PackageInstaller.STATUS_FAILURE_INCOMPATIBLE -> "conflict"
                        PackageInstaller.STATUS_FAILURE_STORAGE -> "storage"
                        else -> "failure"
                    },
                    "message" to intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE),
                ),
            )
        }
    }

    private fun registerStatusReceiver() {
        if (receiverRegistered) return
        val filter = IntentFilter(ACTION_INSTALL_STATUS)
        val context = activity.applicationContext
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(statusReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            context.registerReceiver(statusReceiver, filter)
        }
        receiverRegistered = true
    }

    // ------------------------------------------------------------------------
    // Cleanup

    /** Removes the download folder and any install session left unfinished. */
    private fun cleanup() {
        File(activity.cacheDir, UPDATE_DIR).deleteRecursively()
        val installer = activity.packageManager.packageInstaller
        for (session in installer.mySessions) {
            try {
                installer.abandonSession(session.sessionId)
            } catch (_: Exception) {
            }
        }
    }

    // ------------------------------------------------------------------------

    /** Runs [work] off the main thread and answers Dart on the main thread. */
    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        worker.execute {
            try {
                val value = work()
                main.post { result.success(value) }
            } catch (e: Exception) {
                main.post { result.error("updater", e.message ?: e.toString(), null) }
            }
        }
    }

    companion object {
        const val CHANNEL = "org.osound/updater"

        /** Folder under the app's cache dir where Dart downloads the APK. */
        const val UPDATE_DIR = "updates"

        private const val ACTION_INSTALL_STATUS = "org.osound.osound.UPDATE_INSTALL_STATUS"
    }
}
