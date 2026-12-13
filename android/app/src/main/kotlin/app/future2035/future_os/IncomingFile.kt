package app.future2035.future_os

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import java.util.concurrent.Executors
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * A deck file opened with the app or sent to it (channel `future_os/incoming`).
 * Read as UTF-8 text (at most 5 MB), handed to Dart once and never kept here.
 */
class IncomingFile(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "future_os/incoming")
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var pending = activity.intent
    private var disposed = false

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "take" -> {
                    val launch = pending
                    pending = null
                    load(launch) { text ->
                        if (text != null && activity.intent === launch) activity.intent = Intent()
                        result.success(text)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    /** A file received while the app is already open. */
    fun onNewIntent(intent: Intent) {
        load(intent) { text -> if (text != null) channel.invokeMethod("opened", text) }
    }

    private fun load(intent: Intent?, deliver: (String?) -> Unit) {
        if (disposed) return
        worker.execute {
            val text = read(intent)
            main.post { if (!disposed) deliver(text) }
        }
    }

    fun dispose() {
        disposed = true
        pending = null
        channel.setMethodCallHandler(null)
        worker.shutdownNow()
    }

    // Legacy file managers can still open public downloads and documents.
    // Never let an external intent select a file in the app's private storage.
    @Suppress("DEPRECATION")
    private fun checkedUri(uri: Uri): Uri? = when (uri.scheme) {
        "content" -> uri.takeIf {
            val authority = it.authority.orEmpty()
            authority.isNotBlank() && it.userInfo == null &&
                !authority.equals(activity.packageName, ignoreCase = true) &&
                !authority.startsWith(activity.packageName + ".", ignoreCase = true)
        }
        "file" -> {
            val file = java.io.File(uri.path.orEmpty()).canonicalFile
            val public = listOf(Environment.DIRECTORY_DOWNLOADS, Environment.DIRECTORY_DOCUMENTS)
            if (public.any {
                val root = Environment.getExternalStoragePublicDirectory(it).canonicalPath
                file.path.startsWith(root + java.io.File.separator)
            } && file.isFile) Uri.fromFile(file) else null
        }
        else -> null
    }

    @Suppress("DEPRECATION")
    private fun uriOf(intent: Intent): Uri? = when (intent.action) {
        Intent.ACTION_VIEW -> intent.data
        Intent.ACTION_SEND ->
            if (Build.VERSION.SDK_INT >= 33) intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
            else intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
        else -> null
    }

    private fun read(intent: Intent?): String? {
        return try {
            val uri = intent?.let { uriOf(it) }?.let { checkedUri(it) } ?: return null
            activity.contentResolver.openInputStream(uri)?.use { stream ->
                val out = java.io.ByteArrayOutputStream()
                val buffer = ByteArray(8192)
                var total = 0
                while (true) {
                    if (Thread.currentThread().isInterrupted) return null
                    val n = stream.read(buffer)
                    if (n < 0) break
                    if (n == 0) return null
                    total += n
                    if (total > MAX_BYTES) return null
                    out.write(buffer, 0, n)
                }
                String(out.toByteArray(), Charsets.UTF_8)
            }
        } catch (e: Exception) {
            null
        }
    }

    private companion object {
        const val MAX_BYTES = 5 * 1024 * 1024
    }
}
