package com.screentranslator

import android.app.Activity
import android.content.Intent
import android.media.projection.MediaProjectionManager
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val PROJECTION_PERMISSION_REQUEST = 4101
    }

    private var pendingPrepare: MethodChannel.Result? = null
    private lateinit var mainChannel: MethodChannel
    private var overlayChannel: MethodChannel? = null

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PROJECTION_PERMISSION_REQUEST) return

        if (resultCode == Activity.RESULT_OK && data != null) {
            ScreenCaptureService.start(this, resultCode, data)
            pendingPrepare?.success(true)
        } else pendingPrepare?.success(false)
        pendingPrepare = null
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        mainChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.screentranslator/screen_capture",
        )
        mainChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "prepareCapture" -> requestProjection(result)
                "captureScreen" -> ScreenCaptureService.capture { payload, error ->
                    runOnUiThread {
                        if (error == null) result.success(payload)
                        else result.error("CAPTURE_FAILED", error, null)
                    }
                }
                "showTranslations" -> {
                    ScreenCaptureService.showTranslations(call.arguments as? Map<*, *>)
                    result.success(null)
                }
                "clearTranslations" -> {
                    ScreenCaptureService.clearTranslations()
                    result.success(null)
                }
                "stopCapture" -> {
                    ScreenCaptureService.clearTranslations()
                    ScreenCaptureService.stop(this)
                    result.success(null)
                }
                "attachOverlayBridge" -> {
                    val engine = FlutterEngineCache.getInstance().get("myCachedEngine")
                    if (engine == null) {
                        result.error("OVERLAY_UNAVAILABLE", "Moteur overlay introuvable", null)
                    } else {
                        overlayChannel = MethodChannel(
                            engine.dartExecutor.binaryMessenger,
                            "com.screentranslator/screen_capture",
                        ).also { bridge ->
                            bridge.setMethodCallHandler { overlayCall, overlayResult ->
                                if (overlayCall.method == "sendCommand") {
                                    mainChannel.invokeMethod("overlayCommand", overlayCall.arguments)
                                    overlayResult.success(null)
                                } else overlayResult.notImplemented()
                            }
                        }
                        result.success(null)
                    }
                }
                "sendOverlayStatus" -> {
                    overlayChannel?.invokeMethod("overlayStatus", call.arguments)
                    val arguments = call.arguments as? Map<*, *>
                    val status = arguments?.get("value")?.toString()
                    val message = arguments?.get("message")?.toString()
                    if ((status == "error" || status == "fallback") && !message.isNullOrBlank()) {
                        Toast.makeText(this, message, Toast.LENGTH_LONG).show()
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun requestProjection(result: MethodChannel.Result) {
        if (pendingPrepare != null) {
            result.error("REQUEST_PENDING", "Une autorisation est déjà demandée", null)
            return
        }
        pendingPrepare = result
        val manager = getSystemService(MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
        startActivityForResult(manager.createScreenCaptureIntent(), PROJECTION_PERMISSION_REQUEST)
    }
}
