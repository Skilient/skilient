package com.skilient.skilient_mobile

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import kotlin.math.max
import kotlin.math.roundToInt

class MainActivity : FlutterActivity() {
    companion object {
        private const val IMAGE_CHANNEL = "com.skilient.mobile/image_encoder"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, IMAGE_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "encodeWebp") {
                    val bytes = call.argument<ByteArray>("bytes")
                    val maxDimension = call.argument<Int>("maxDimension") ?: 1920
                    val quality = (call.argument<Int>("quality") ?: 82).coerceIn(1, 100)
                    if (bytes == null || bytes.isEmpty()) {
                        result.error("INVALID_ARGS", "Image bytes are required.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val encoded = encodeToWebp(bytes, maxDimension, quality)
                        result.success(encoded)
                    } catch (e: Exception) {
                        result.error("ENCODE_FAILED", e.message ?: "Failed to encode WebP.", null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun encodeToWebp(
        input: ByteArray,
        maxDimension: Int,
        quality: Int
    ): Map<String, Any> {
        val original = BitmapFactory.decodeByteArray(input, 0, input.size)
            ?: throw IllegalArgumentException("Unable to decode image bytes.")

        val longest = max(original.width, original.height)
        val bitmap = if (maxDimension > 0 && longest > maxDimension) {
            val scale = maxDimension.toFloat() / longest.toFloat()
            val targetW = max(1, (original.width * scale).roundToInt())
            val targetH = max(1, (original.height * scale).roundToInt())
            Bitmap.createScaledBitmap(original, targetW, targetH, true).also {
                if (it !== original) original.recycle()
            }
        } else {
            original
        }

        val width = bitmap.width
        val height = bitmap.height
        val out = ByteArrayOutputStream()
        val format = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Bitmap.CompressFormat.WEBP_LOSSY
        } else {
            @Suppress("DEPRECATION")
            Bitmap.CompressFormat.WEBP
        }
        val ok = bitmap.compress(format, quality, out)
        bitmap.recycle()
        if (!ok) {
            throw IllegalStateException("Bitmap WebP compression returned false.")
        }
        return mapOf(
            "bytes" to out.toByteArray(),
            "width" to width,
            "height" to height,
        )
    }
}
