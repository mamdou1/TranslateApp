package com.screentranslator

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.TextView
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import androidx.core.widget.TextViewCompat
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.atomic.AtomicBoolean

/** Service foreground propriétaire du jeton MediaProjection. */
class ScreenCaptureService : Service() {
    companion object {
        private const val CHANNEL_ID = "screen_capture"
        private const val NOTIFICATION_ID = 4102
        private const val ACTION_START = "com.screentranslator.START_CAPTURE"
        private const val ACTION_STOP = "com.screentranslator.STOP_CAPTURE"
        private const val EXTRA_RESULT_CODE = "resultCode"
        private const val EXTRA_DATA = "resultData"
        @Volatile private var instance: ScreenCaptureService? = null

        fun start(context: Context, resultCode: Int, data: Intent) {
            ContextCompat.startForegroundService(context, Intent(context, ScreenCaptureService::class.java).apply {
                action = ACTION_START
                putExtra(EXTRA_RESULT_CODE, resultCode)
                putExtra(EXTRA_DATA, data)
            })
        }

        fun capture(callback: (Map<String, Any>?, String?) -> Unit) {
            instance?.captureFrame(callback)
                ?: callback(null, "Service de capture indisponible")
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, ScreenCaptureService::class.java))
        }

        fun showTranslations(arguments: Map<*, *>?) {
            instance?.renderTranslations(arguments)
        }

        fun clearTranslations() {
            instance?.clearTranslationWindows()
        }
    }

    private var projection: MediaProjection? = null
    private var virtualDisplay: VirtualDisplay? = null
    private var imageReader: ImageReader? = null
    private val captureInProgress = AtomicBoolean(false)
    private var pendingCapture: ((Map<String, Any>?, String?) -> Unit)? = null
    private val translationViews = mutableListOf<View>()
    private lateinit var windowManager: WindowManager

    override fun onCreate() {
        super.onCreate()
        instance = this
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        cacheDir.listFiles { file -> file.name.startsWith("screen_capture_") }
            ?.forEach { it.delete() }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "Capture d’écran", NotificationManager.IMPORTANCE_LOW),
            )
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopSelf()
            return START_NOT_STICKY
        }
        val notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("Manga Trad")
            .setContentText("Capture d’écran autorisée")
            .setOngoing(true)
            .setSilent(true)
            .build()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION)
        } else startForeground(NOTIFICATION_ID, notification)

        if (projection == null && intent?.action == ACTION_START) {
            val code = intent.getIntExtra(EXTRA_RESULT_CODE, 0)
            @Suppress("DEPRECATION")
            val data = if (Build.VERSION.SDK_INT >= 33) {
                intent.getParcelableExtra(EXTRA_DATA, Intent::class.java)
            } else intent.getParcelableExtra(EXTRA_DATA)
            if (data != null) {
                val manager = getSystemService(MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
                val activeProjection = manager.getMediaProjection(code, data)
                if (activeProjection != null) {
                    activeProjection.registerCallback(object : MediaProjection.Callback() {
                        override fun onStop() {
                            projection = null
                            releaseFrameResources()
                        }
                    }, Handler(Looper.getMainLooper()))
                    projection = activeProjection
                    setupVirtualDisplay()
                }
            }
        }
        return START_NOT_STICKY
    }

    private fun captureFrame(callback: (Map<String, Any>?, String?) -> Unit) {
        if (projection == null) {
            callback(null, "Autorisation de capture absente ou expirée")
            return
        }
        if (!captureInProgress.compareAndSet(false, true)) {
            callback(null, "Une capture est déjà en cours")
            return
        }
        if (virtualDisplay == null || imageReader == null) {
            captureInProgress.set(false)
            callback(null, "Écran virtuel indisponible")
            return
        }
        pendingCapture = callback
    }

    private fun setupVirtualDisplay() {
        val activeProjection = projection ?: return
        val metrics = resources.displayMetrics
        val width = metrics.widthPixels
        val height = metrics.heightPixels
        imageReader = ImageReader.newInstance(width, height, PixelFormat.RGBA_8888, 2)
        imageReader?.setOnImageAvailableListener({ reader ->
            val image = reader.acquireLatestImage() ?: return@setOnImageAvailableListener
            val callback = pendingCapture
            if (callback == null) {
                image.close()
                return@setOnImageAvailableListener
            }
            try {
                val plane = image.planes[0]
                val padding = plane.rowStride - plane.pixelStride * width
                val padded = Bitmap.createBitmap(
                    width + padding / plane.pixelStride, height, Bitmap.Config.ARGB_8888,
                )
                padded.copyPixelsFromBuffer(plane.buffer)
                val cropped = Bitmap.createBitmap(padded, 0, 0, width, height)
                val signature = computeScreenSignature(cropped)
                val file = File(cacheDir, "screen_capture_${System.currentTimeMillis()}.png")
                FileOutputStream(file).use { cropped.compress(Bitmap.CompressFormat.PNG, 95, it) }
                cropped.recycle()
                padded.recycle()
                callback(
                    mapOf(
                        "path" to file.absolutePath,
                        "width" to width,
                        "height" to height,
                        "signature" to signature,
                    ),
                    null,
                )
            } catch (error: Exception) {
                callback(null, error.message ?: "Échec de la capture")
            } finally {
                image.close()
                pendingCapture = null
                captureInProgress.set(false)
            }
        }, Handler(Looper.getMainLooper()))
        virtualDisplay = activeProjection.createVirtualDisplay(
            "ScreenTranslatorCapture", width, height, metrics.densityDpi,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
            imageReader?.surface, null, null,
        )
    }

    private fun releaseFrameResources() {
        pendingCapture?.invoke(null, "La session de capture a été arrêtée")
        pendingCapture = null
        captureInProgress.set(false)
        virtualDisplay?.release()
        virtualDisplay = null
        imageReader?.close()
        imageReader = null
    }

    /**
     * Empreinte visuelle grossière de la page. La partie haute contenant
     * l'heure et le réseau est ignorée. Chaque cellule conserve 16 niveaux de
     * luminosité, assez pour détecter un défilement sans réagir au bruit vidéo.
     */
    private fun computeScreenSignature(bitmap: Bitmap): String {
        val columns = 12
        val rows = 20
        val top = (bitmap.height * 0.08).toInt()
        val usableHeight = bitmap.height - top
        val signature = StringBuilder(columns * rows)
        for (row in 0 until rows) {
            val y = top + ((row + 0.5) * usableHeight / rows).toInt()
                .coerceIn(0, bitmap.height - 1)
            for (column in 0 until columns) {
                val x = ((column + 0.5) * bitmap.width / columns).toInt()
                    .coerceIn(0, bitmap.width - 1)
                val color = bitmap.getPixel(x, y)
                val luminance = (
                    Color.red(color) * 299 +
                        Color.green(color) * 587 +
                        Color.blue(color) * 114
                    ) / 1000
                signature.append("0123456789abcdef"[luminance / 16])
            }
        }
        return signature.toString()
    }

    private fun renderTranslations(arguments: Map<*, *>?) {
        clearTranslationWindows()
        val blocks = arguments?.get("blocks") as? List<*> ?: return
        val captureWidth = (arguments["captureWidth"] as? Number)?.toDouble() ?: return
        val captureHeight = (arguments["captureHeight"] as? Number)?.toDouble() ?: return
        val screenWidth = resources.displayMetrics.widthPixels.toDouble()
        val screenHeight = resources.displayMetrics.heightPixels.toDouble()
        val scaleX = screenWidth / captureWidth
        val scaleY = screenHeight / captureHeight

        blocks.forEach { raw ->
            val block = raw as? Map<*, *> ?: return@forEach
            val bbox = block["bbox"] as? Map<*, *> ?: return@forEach
            val coverPadding = 3.0 * resources.displayMetrics.density
            val rawX = ((bbox["x"] as? Number)?.toDouble() ?: return@forEach) * scaleX
            val rawY = ((bbox["y"] as? Number)?.toDouble() ?: return@forEach) * scaleY
            val x = maxOf(0.0, rawX - coverPadding)
            val y = maxOf(0.0, rawY - coverPadding)
            val width = ((bbox["width"] as? Number)?.toDouble()
                ?: return@forEach) * scaleX + coverPadding * 2
            val height = ((bbox["height"] as? Number)?.toDouble()
                ?: return@forEach) * scaleY + coverPadding * 2
            if (width <= 1 || height <= 1) return@forEach

            val failed = block["error"] as? Boolean ?: false
            val view = TextView(this).apply {
                text = block["text"]?.toString().orEmpty()
                setTextColor(if (failed) Color.WHITE else Color.rgb(30, 41, 59))
                gravity = Gravity.CENTER
                setPadding(5, 3, 5, 3)
                includeFontPadding = false
                maxLines = 20
                setHorizontallyScrolling(false)
                typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
                // Android mesure réellement toutes les lignes et réduit la
                // police jusqu'à ce que la traduction entière tienne dans la
                // boîte OCR. Le français étant souvent plus long, 5sp reste
                // lisible tout en évitant de couper la fin des phrases.
                TextViewCompat.setAutoSizeTextTypeUniformWithConfiguration(
                    this,
                    6,
                    20,
                    1,
                    TypedValue.COMPLEX_UNIT_SP,
                )
                background = GradientDrawable().apply {
                    cornerRadius = 8f
                    setColor(if (failed) Color.rgb(234, 88, 12) else Color.WHITE)
                    if (!failed) setStroke(2, Color.rgb(245, 245, 245))
                }
                // Fond totalement opaque : aucun fragment du texte anglais ne
                // doit rester visible derrière la traduction.
                alpha = 1f
            }
            val params = WindowManager.LayoutParams(
                width.toInt().coerceAtLeast(2),
                height.toInt().coerceAtLeast(2),
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                } else WindowManager.LayoutParams.TYPE_PHONE,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                    WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                PixelFormat.TRANSLUCENT,
            ).apply {
                gravity = Gravity.TOP or Gravity.START
                this.x = x.toInt()
                this.y = y.toInt()
                alpha = 1f
            }
            windowManager.addView(view, params)
            translationViews.add(view)
        }
        if (translationViews.isNotEmpty()) addCloseButton()
    }

    /** Bouton indépendant et tactile pour retirer immédiatement le calque. */
    private fun addCloseButton() {
        val density = resources.displayMetrics.density
        val size = (48 * density).toInt()
        val margin = (16 * density).toInt()
        val statusBarOffset = (36 * density).toInt()
        val closeButton = TextView(this).apply {
            text = "×"
            contentDescription = "Fermer la traduction"
            gravity = Gravity.CENTER
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 30f)
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.rgb(30, 41, 59))
                setStroke((2 * density).toInt(), Color.WHITE)
            }
            elevation = 12 * density
            setOnClickListener { clearTranslationWindows() }
        }
        val params = WindowManager.LayoutParams(
            size,
            size,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else WindowManager.LayoutParams.TYPE_PHONE,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.END
            x = margin
            y = statusBarOffset
        }
        windowManager.addView(closeButton, params)
        translationViews.add(closeButton)
    }

    private fun clearTranslationWindows() {
        translationViews.forEach { view ->
            try { windowManager.removeView(view) } catch (_: Exception) { }
        }
        translationViews.clear()
    }

    override fun onDestroy() {
        clearTranslationWindows()
        releaseFrameResources()
        projection?.stop()
        projection = null
        instance = null
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
