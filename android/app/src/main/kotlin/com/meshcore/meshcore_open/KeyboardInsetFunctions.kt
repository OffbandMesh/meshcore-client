package com.meshcore.meshcore_open

import android.os.Build
import android.view.WindowInsets
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Lets Dart ask Android whether the keyboard is really showing, and ask for the
 * window insets to be dispatched again (#1231).
 *
 * Works around flutter/flutter#191156: when the app is backgrounded while the
 * keyboard is animating, the engine's `ImeSyncDeferringInsetsCallback.onEnd`
 * re-dispatches the insets it cached when the keyboard opened, and Flutter keeps
 * a keyboard inset with no keyboard on screen. A fresh dispatch reaches Flutter,
 * because the engine's `animating` flag is already cleared by then.
 *
 * Remove this file, and the Dart guard that calls it, once the pinned Flutter
 * contains flutter/flutter#191453.
 */
class KeyboardInsetFunctions(
    private val activity: FlutterActivity,
) {
    private val channelName = "meshcore_open/keyboard_insets"

    fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getImeState" -> result.success(imeState())
                    "reapplyInsets" -> result.success(reapplyInsets())
                    else -> result.notImplemented()
                }
            }
    }

    private fun imeState(): Map<String, Any?> {
        // The engine installs the deferring callback only on API 30+, so the
        // bug cannot occur below it.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            return mapOf("supported" to false, "sdkInt" to Build.VERSION.SDK_INT)
        }
        val insets = activity.window?.decorView?.rootWindowInsets
            ?: return mapOf(
                "supported" to true,
                "available" to false,
                "sdkInt" to Build.VERSION.SDK_INT,
            )
        return mapOf(
            "supported" to true,
            "available" to true,
            "sdkInt" to Build.VERSION.SDK_INT,
            "imeVisible" to insets.isVisible(WindowInsets.Type.ime()),
            "imeBottomPx" to insets.getInsets(WindowInsets.Type.ime()).bottom,
            "navBottomPx" to insets.getInsets(WindowInsets.Type.navigationBars()).bottom,
        )
    }

    /**
     * Re-checks the keyboard in the same main-thread turn as the request, so a
     * keyboard that opened after Dart's last read is never sent a dispatch.
     */
    private fun reapplyInsets(): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return "unsupported"
        val view = activity.window?.decorView ?: return "no_window"
        val insets = view.rootWindowInsets ?: return "no_insets"
        if (insets.isVisible(WindowInsets.Type.ime())) return "keyboard_visible"
        view.requestApplyInsets()
        return "reapplied"
    }
}
