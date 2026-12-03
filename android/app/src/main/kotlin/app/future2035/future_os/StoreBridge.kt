package app.future2035.future_os

import android.app.Activity
import android.content.Intent
import android.net.Uri
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Opens this app's Google Play page so the person can rate it (channel `future_os/store`). */
class StoreBridge(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "future_os/store")

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "openStore" -> result.success(openListing())
                else -> result.notImplemented()
            }
        }
    }

    fun dispose() = channel.setMethodCallHandler(null)

    private fun openListing(): Boolean {
        val id = activity.packageName
        return start("market://details?id=$id") ||
            start("https://play.google.com/store/apps/details?id=$id")
    }

    private fun start(url: String): Boolean = try {
        activity.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
        true
    } catch (_: Exception) {
        false
    }
}
