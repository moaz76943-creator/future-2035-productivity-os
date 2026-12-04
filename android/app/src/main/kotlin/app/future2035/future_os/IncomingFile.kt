package app.future2035.future_os

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * A deck file opened with the app or sent to it (channel `future_os/incoming`).
 * Read as UTF-8 text (at most 5 MB), handed to Dart once and never kept here.
 */
class IncomingFile(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "future_os/incoming")
    private var pending: String? = read(activity.intent)

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "take" -> {
                    result.success(pending)
                    if (pending != null) {
                        pending = null
                        // So that recreating the activity does not read the same file again.
                        activity.intent = Intent()
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    /** A file received while the app is already open. */
    fun onNewIntent(intent: Intent) {
        read(intent)?.let { channel.invokeMethod("opened", it) }
    }

    fun dispose() = channel.setMethodCallHandler(null)

    @Suppress("DEPRECATION")
    private fun uriOf(intent: Intent): Uri? = when (intent.action) {
        Intent.ACTION_VIEW -> intent.data
        Intent.ACTION_SEND ->
            if (Build.VERSION.SDK_INT >= 33) intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
            else intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
        else -> null
    }

    private fun read(intent: Intent?): String? {
        val uri = intent?.let { uriOf(it) } ?: return null
        return try {
            activity.contentResolver.openInputStream(uri)?.use { stream ->
                val out = java.io.ByteArrayOutputStream()
                val buffer = ByteArray(8192)
                var total = 0
                while (true) {
                    val n = stream.read(buffer)
                    if (n < 0) break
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
