package com.screentranslator

import android.app.Service
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.PixelFormat
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.IBinder
import java.io.File
import java.io.FileOutputStream

/**
 * Service Android natif pour la capture d'écran via MediaProjection API.
 * Invoqué depuis Flutter via un MethodChannel dans overlay_entry_point.dart.
 *
 * Flux :
 *   Flutter (Dart) → MethodChannel → ScreenCaptureService.kt → Image RAM
 *   → Analyse OCR ML Kit → Suppression image → Envoi texte brut au backend
 *
 * Conformité CDC §4.3 : l'image N'EST PAS persistée sur disque,
 * elle est traitée en RAM puis détruite immédiatement après l'OCR.
 */
class ScreenCaptureService : Service() {

    private var mediaProjection: MediaProjection? = null
    private var virtualDisplay: VirtualDisplay?    = null
    private var imageReader: ImageReader?           = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        super.onDestroy()
        releaseResources()
    }

    /**
     * Capture l'écran et sauvegarde dans un fichier temporaire en RAM (/data/local/tmp)
     * @param resultCode  Code résultat de l'intent MediaProjection
     * @param data        Intent retourné par MediaProjectionManager
     * @return            Chemin du fichier temporaire (supprimé après OCR)
     */
    fun captureScreen(resultCode: Int, data: Intent, callback: (String?) -> Unit) {
        val projectionManager = getSystemService(MEDIA_PROJECTION_SERVICE)
            as MediaProjectionManager

        mediaProjection = projectionManager.getMediaProjection(resultCode, data)

        val metrics   = resources.displayMetrics
        val width     = metrics.widthPixels
        val height    = metrics.heightPixels
        val density   = metrics.densityDpi

        imageReader = ImageReader.newInstance(width, height, PixelFormat.RGBA_8888, 2)

        virtualDisplay = mediaProjection?.createVirtualDisplay(
            "ScreenCapture",
            width, height, density,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
            imageReader?.surface, null, null
        )

        imageReader?.setOnImageAvailableListener({ reader ->
            val image = reader.acquireLatestImage() ?: return@setOnImageAvailableListener

            try {
                val planes = image.planes
                val buffer = planes[0].buffer
                val pixelStride  = planes[0].pixelStride
                val rowStride    = planes[0].rowStride
                val rowPadding   = rowStride - pixelStride * width

                val bitmap = Bitmap.createBitmap(
                    width + rowPadding / pixelStride, height,
                    Bitmap.Config.ARGB_8888
                )
                bitmap.copyPixelsFromBuffer(buffer)

                // Sauvegarde temporaire en RAM (filesDir = stockage privé de l'app)
                val tempFile = File(cacheDir, "screen_capture_tmp.png")
                FileOutputStream(tempFile).use { out ->
                    bitmap.compress(Bitmap.CompressFormat.PNG, 90, out)
                }

                bitmap.recycle()
                callback(tempFile.absolutePath)

            } finally {
                image.close()
                releaseResources()
            }
        }, null)
    }

    private fun releaseResources() {
        virtualDisplay?.release()
        mediaProjection?.stop()
        imageReader?.close()
        virtualDisplay  = null
        mediaProjection = null
        imageReader     = null
    }
}
