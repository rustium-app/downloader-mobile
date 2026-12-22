package app.rustium.downloader

import android.content.Context

/** The Google Play edition has no video-site downloads: every call is a no-op. */
object VideoJobs {
    fun init(context: Context, downloads: String, sink: JobSink) {}
    fun list(): List<Map<String, Any?>> = emptyList()
    fun summary() = JobsSummary(0, 0, 0, 0, null)
    fun info(url: String, done: (Result<Map<String, Any?>>) -> Unit) = done(Result.failure(UnsupportedOperationException("Not in this edition")))
    fun add(url: String, format: String, title: String, audioOnly: Boolean, subLang: String?, subAuto: Boolean): String = throw UnsupportedOperationException("Not in this edition")
    fun pause(id: String) {}
    fun resume(id: String) {}
    fun remove(id: String, deleteFile: Boolean) {}
    fun pauseAll() {}
    fun resumeAll() {}
    fun update(done: (Result<String>) -> Unit) = done(Result.success(""))
}
