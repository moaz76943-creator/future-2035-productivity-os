package app.future2035.future_os

import android.app.Activity
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Full-screen timer helper.
 * - `future_os/focus_tools` (methods): keepAwake(on) keeps the screen on.
 */
class FocusTools(private val activity: Activity, messenger: BinaryMessenger) {
    private val methods = MethodChannel(messenger, "future_os/focus_tools")

    init {
        methods.setMethodCallHandler { call, result ->
            when (call.method) {
                "keepAwake" -> {
                    val on = call.argument<Boolean>("on") == true
                    activity.runOnUiThread {
                        if (on) {
                            activity.window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        } else {
                            activity.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun dispose() {
        methods.setMethodCallHandler(null)
    }
}
