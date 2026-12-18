package app.rustium.downloader

import android.content.Context
import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.os.Handler
import android.os.Looper
import java.io.File
import java.security.MessageDigest
import java.util.concurrent.Executors

/** Small pictures of finished videos for the list, made once and kept in the cache. */
object Thumbs {
    private val pool = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    fun of(ctx: Context, path: String, done: (String?) -> Unit) {
        pool.execute {
            val out = runCatching { make(ctx, path) }.getOrNull()
            main.post { done(out) }
        }
    }

    private fun make(ctx: Context, path: String): String? {
        val src = File(path)
        if (!src.isFile) return null
        val key = MessageDigest.getInstance("SHA-1").digest("$path:${src.length()}:${src.lastModified()}".toByteArray()).joinToString("") { "%02x".format(it) }
        val out = File(ctx.cacheDir, "thumbs").apply { mkdirs() }.resolve("$key.jpg")
        if (out.exists()) return out.absolutePath
        val r = MediaMetadataRetriever()
        try {
            r.setDataSource(path)
            val duration = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: 0
            // A frame a little way in shows more than the black first frame.
            val at = (duration * 1000 / 5).coerceAtMost(10_000_000)
            val frame = r.getFrameAtTime(at, MediaMetadataRetriever.OPTION_CLOSEST_SYNC) ?: return null
            val side = 192
            val scale = side.toFloat() / minOf(frame.width, frame.height)
            val scaled = Bitmap.createScaledBitmap(frame, (frame.width * scale).toInt().coerceAtLeast(1), (frame.height * scale).toInt().coerceAtLeast(1), true)
            out.outputStream().use { scaled.compress(Bitmap.CompressFormat.JPEG, 82, it) }
            return out.absolutePath
        } finally {
            runCatching { r.release() }
        }
    }
}
