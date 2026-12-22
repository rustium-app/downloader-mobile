package app.rustium.downloader

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.yausername.ffmpeg.FFmpeg
import com.yausername.youtubedl_android.YoutubeDL
import com.yausername.youtubedl_android.YoutubeDLRequest
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.UUID
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors

/**
 * Video sites (YouTube, Instagram, Facebook, TikTok, X and many more, and any page yt-dlp can
 * read) through yt-dlp, with youtubedl-android. Full edition only: the Google Play build has a
 * stub. Choices match the computer's: a quality, sound only as m4a or mp3, and the video's own
 * subtitles put into the file.
 */
object VideoJobs {
    private class Job(
        val id: String,
        val url: String,
        var name: String,
        val format: String,
        val audioOnly: Boolean,
        val addedAt: Long,
        /** A subtitle language to put into the video ("en"), or null; [subAuto]: the site's speech-made one. */
        val subLang: String? = null,
        val subAuto: Boolean = false,
    ) {
        @Volatile var state = "queued"
        @Volatile var error: String? = null
        @Volatile var path = ""
        @Volatile var total: Long? = null
        @Volatile var done = 0L
        @Volatile var speed = 0L
        @Volatile var eta: Long? = null
        /** Was running when the list was saved, so it resumes on the next start. */
        var carryOn = false

        fun toMap(): Map<String, Any?> = mapOf(
            "id" to id, "url" to url, "name" to name, "path" to path,
            "kind" to if (audioOnly) "music" else "video",
            "state" to state, "error" to error, "total" to total, "done" to done,
            "speed" to speed, "eta" to eta, "addedAt" to addedAt, "resumable" to true,
        )
    }

    private lateinit var app: Context
    private lateinit var dir: File
    private var sink: JobSink = {}
    private val jobs = ConcurrentHashMap<String, Job>()
    private val pool = Executors.newFixedThreadPool(2)
    private val main = Handler(Looper.getMainLooper())
    @Volatile private var ready = false
    private val readyLock = Object()

    fun init(context: Context, downloads: String, sink: JobSink) {
        app = context.applicationContext
        dir = File(downloads)
        this.sink = sink
        if (jobs.isEmpty()) {
            load()
            // Downloads cut off when the app closed carry on by themselves.
            jobs.values.filter { it.carryOn }.forEach { run(it) }
        }
    }

    /** Unpacks Python, yt-dlp and ffmpeg once (a few seconds on first use). */
    private fun ensureReady() {
        synchronized(readyLock) {
            if (ready) return
            YoutubeDL.getInstance().init(app)
            FFmpeg.getInstance().init(app)
            ready = true
        }
    }

    fun list(): List<Map<String, Any?>> = jobs.values.map { it.toMap() }

    fun summary(): JobsSummary {
        val all = jobs.values
        return JobsSummary(
            active = all.count { it.state == "downloading" || it.state == "connecting" },
            queued = all.count { it.state == "queued" },
            paused = all.count { it.state == "paused" },
            speed = all.filter { it.state == "downloading" }.sumOf { it.speed },
            first = all.firstOrNull { it.state == "downloading" }?.name,
        )
    }

    fun info(url: String, done: (Result<Map<String, Any?>>) -> Unit) {
        pool.execute {
            val r = runCatching {
                ensureReady()
                val req = YoutubeDLRequest(url).addOption("--no-playlist").addOption("--dump-json").addOption("--no-warnings")
                val out = YoutubeDL.getInstance().execute(req).out
                val info = JSONObject(out.lines().first { it.trimStart().startsWith("{") })
                val formats = info.optJSONArray("formats")?.let { a -> (0 until a.length()).map { a.getJSONObject(it) } }.orEmpty()
                fun size(f: JSONObject) = f.optLong("filesize").takeIf { it > 0 } ?: f.optLong("filesize_approx").takeIf { it > 0 } ?: 0L
                fun has(f: JSONObject, key: String) = f.optString(key).let { it.isNotEmpty() && it != "none" && it != "null" }
                val audio = formats.filter { !has(it, "vcodec") && has(it, "acodec") }.maxByOrNull { it.optDouble("abr", 0.0) }
                val audioSize = audio?.let { size(it) } ?: 0L
                val heights = formats.filter { it.optInt("height") > 0 && has(it, "vcodec") }
                    .groupBy { it.optInt("height") }
                    .toSortedMap(compareByDescending { it })
                val choices = heights.entries.take(6).map { (h, fs) ->
                    val vsize = fs.maxByOrNull { it.optDouble("tbr", 0.0) }?.let { size(it) } ?: 0L
                    mapOf("id" to "h$h", "label" to label(h), "size" to if (vsize > 0) vsize + audioSize else null)
                }
                fun text(key: String) = info.optString(key).takeIf { it.isNotEmpty() && it != "null" }
                mapOf(
                    "title" to (text("title") ?: text("fulltitle") ?: "Video"),
                    "uploader" to text("uploader"),
                    "duration" to info.optDouble("duration", 0.0).toLong().takeIf { it > 0 },
                    "thumbnail" to text("thumbnail"),
                    "formats" to choices,
                    "subtitles" to subtitles(info),
                )
            }
            main.post { done(r.recoverCatching { throw Exception(clean(it)) }) }
        }
    }

    /**
     * The subtitle languages a video offers, as on the computer: those the site made, then the
     * speech-made captions in the video's own language only (sites translate those into every
     * language), English first, at most eight.
     */
    private fun subtitles(info: JSONObject): List<Map<String, Any>> {
        fun nameOf(lang: String, list: JSONArray?) =
            list?.optJSONObject(0)?.optString("name")?.takeIf { it.isNotEmpty() } ?: lang
        val tracks = mutableListOf<Map<String, Any>>()
        info.optJSONObject("subtitles")?.let { made ->
            for (lang in made.keys()) {
                if (lang == "live_chat") continue
                tracks += mapOf("lang" to lang, "name" to nameOf(lang, made.optJSONArray(lang)), "auto" to false)
            }
        }
        info.optJSONObject("automatic_captions")?.let { auto ->
            val own = auto.keys().asSequence().firstNotNullOfOrNull { it.removeSuffix("-orig").takeIf { o -> o != it } }
            if (own != null && tracks.none { it["lang"] == own }) {
                tracks += mapOf("lang" to own, "name" to "${nameOf(own, auto.optJSONArray(own))} (auto)", "auto" to true)
            }
        }
        return tracks.sortedBy { val l = it["lang"] as String; !(l == "en" || l.startsWith("en-")) }.take(8)
    }

    private fun label(h: Int) = when {
        h >= 2160 -> "4K"
        h >= 1440 -> "1440p"
        else -> "${h}p"
    }

    fun add(url: String, format: String, title: String, audioOnly: Boolean, subLang: String?, subAuto: Boolean): String {
        val job = Job(UUID.randomUUID().toString().take(12), url, title, format, audioOnly, System.currentTimeMillis() / 1000, subLang, subAuto)
        jobs[job.id] = job
        emit(job)
        save()
        run(job)
        return job.id
    }

    private fun run(job: Job) {
        job.state = "queued"
        job.error = null
        emit(job)
        DownloadService.start(app)
        pool.execute {
            if (job.state != "queued") return@execute
            job.state = "connecting"
            emit(job)
            try {
                ensureReady()
                dir.mkdirs()
                val req = YoutubeDLRequest(job.url)
                    .addOption("--no-playlist")
                    .addOption("--no-mtime")
                    .addOption("--newline")
                    .addOption("--progress")
                    .addOption("-o", "${dir.absolutePath}/%(title).120B [%(id)s].%(ext)s")
                    .addOption("--print", "after_move:filepath")
                if (job.audioOnly && job.format == "mp3") {
                    // The bundled ffmpeg turns the best sound into an mp3, at its best quality.
                    req.addOption("-f", "bestaudio/best")
                    req.addOption("-x")
                    req.addOption("--audio-format", "mp3")
                    req.addOption("--audio-quality", "0")
                } else if (job.audioOnly) {
                    req.addOption("-f", "bestaudio[ext=m4a]/bestaudio/best")
                    req.addOption("-x")
                    req.addOption("--audio-format", "m4a")
                } else {
                    val h = job.format.removePrefix("h").toIntOrNull()
                    req.addOption("-f", if (h == null) "bestvideo+bestaudio/best" else "bestvideo[height<=$h]+bestaudio/best[height<=$h]/best")
                    req.addOption("--merge-output-format", "mp4")
                    // The video's own subtitles, put into the file (ffmpeg is bundled).
                    job.subLang?.let { lang ->
                        req.addOption("--write-subs")
                        req.addOption("--sub-langs", lang)
                        if (job.subAuto) req.addOption("--write-auto-subs")
                        req.addOption("--embed-subs")
                    }
                }
                var lastEmit = 0L
                val resp = YoutubeDL.getInstance().execute(req, job.id, false) { progress, etaSecs, line ->
                    job.state = "downloading"
                    parse(job, progress, etaSecs, line)
                    val now = System.currentTimeMillis()
                    if (now - lastEmit > 400) {
                        lastEmit = now
                        emit(job)
                    }
                }
                val printed = resp.out.lines().map { it.trim() }.lastOrNull { it.startsWith("/") }
                val file = printed?.let { File(it) }?.takeIf { it.exists() } ?: newest()
                if (file != null) {
                    job.path = file.absolutePath
                    job.name = file.name
                    job.total = file.length()
                    job.done = file.length()
                }
                job.state = "done"
                job.speed = 0
                job.eta = null
            } catch (e: YoutubeDL.CanceledException) {
                if (job.state != "removed") job.state = "paused"
                job.speed = 0
            } catch (e: Exception) {
                if (job.state == "paused" || job.state == "removed") return@execute
                job.state = "failed"
                job.error = clean(e)
                job.speed = 0
            }
            if (job.state != "removed") {
                emit(job)
                save()
            }
        }
    }

    // "[download]  45.3% of ~ 10.00MiB at  1.20MiB/s ETA 00:05 (frag 3/20)"
    private val line = Regex("""of\s+~?\s*([\d.]+)\s*([KMGT]?i?B)\s+at\s+([\d.]+)\s*([KMGT]?i?B)/s""")

    private fun parse(job: Job, progress: Float, etaSecs: Long, text: String) {
        if (progress >= 0) {
            val m = line.find(text)
            if (m != null) {
                val total = bytes(m.groupValues[1], m.groupValues[2])
                job.total = total
                job.speed = bytes(m.groupValues[3], m.groupValues[4])
                job.done = (total * progress / 100).toLong()
            } else if (job.total != null) {
                job.done = (job.total!! * progress / 100).toLong()
            }
            job.eta = etaSecs.takeIf { it > 0 }
        }
    }

    private fun bytes(n: String, unit: String): Long {
        val v = n.toDoubleOrNull() ?: return 0
        val mult = when (unit.uppercase()) {
            "KIB" -> 1024.0; "MIB" -> 1024.0 * 1024; "GIB" -> 1024.0 * 1024 * 1024; "TIB" -> 1024.0 * 1024 * 1024 * 1024
            "KB" -> 1e3; "MB" -> 1e6; "GB" -> 1e9; "TB" -> 1e12
            else -> 1.0
        }
        return (v * mult).toLong()
    }

    private fun newest(): File? = dir.listFiles()
        ?.filter { it.isFile && !it.name.endsWith(".part") && !it.name.endsWith(".ytdl") }
        ?.maxByOrNull { it.lastModified() }

    private fun clean(e: Throwable): String {
        val text = e.message ?: e.javaClass.simpleName
        val err = text.lines().lastOrNull { it.startsWith("ERROR:") } ?: text.lines().firstOrNull { it.isNotBlank() } ?: text
        return friendly(err.removePrefix("ERROR:").trim()).take(220)
    }

    /** A short plain sentence for a yt-dlp error, as the computer words them. */
    private fun friendly(error: String): String {
        val e = error.lowercase()
        fun says(vararg words: String) = words.any { e.contains(it) }
        return when {
            says("sign in to confirm", "login required", "log in", "cookies", "private video", "members-only", "join this channel") ->
                "This video needs you signed in to the site, and the phone app can't sign in to sites."
            says("requested format is not available") -> "That quality isn't available for this video. Try Best."
            says("video unavailable", "has been removed", "not available", "does not exist", "http error 404") -> "This video isn't available."
            says("is live", "live event", "premieres in") -> "Live streams can't be downloaded yet."
            says("unsupported url") -> "No video was found at this link."
            says("timed out", "connection", "network is unreachable", "getaddrinfo", "unable to resolve") ->
                "The site could not be reached. Check the connection and try again."
            // yt-dlp starts with "[site] id: "; the rest is the reason.
            else -> error.substringAfter("] ", error).let { r -> r.substringBefore(": ").let { id -> if (id.contains(' ') || id == r) r else r.substringAfter(": ") } }
        }
    }

    fun pause(id: String) {
        val job = jobs[id] ?: return
        if (job.state == "done") return
        job.state = "paused"
        job.speed = 0
        runCatching { YoutubeDL.getInstance().destroyProcessById(id) }
        emit(job)
        save()
    }

    fun resume(id: String) {
        val job = jobs[id] ?: return
        if (job.state == "paused" || job.state == "failed") run(job)
    }

    fun remove(id: String, deleteFile: Boolean) {
        val job = jobs.remove(id) ?: return
        job.state = "removed"
        runCatching { YoutubeDL.getInstance().destroyProcessById(id) }
        if (deleteFile && job.path.isNotEmpty()) runCatching { File(job.path).delete() }
        main.post { sink(mapOf("id" to id, "removed" to true)) }
        save()
    }

    fun pauseAll() = jobs.values.filter { it.state == "downloading" || it.state == "connecting" || it.state == "queued" }.forEach { pause(it.id) }

    fun resumeAll() = jobs.values.filter { it.state == "paused" }.forEach { resume(it.id) }

    fun update(done: (Result<String>) -> Unit) {
        pool.execute {
            val r = runCatching {
                ensureReady()
                when (YoutubeDL.getInstance().updateYoutubeDL(app, YoutubeDL.UpdateChannel.STABLE)) {
                    YoutubeDL.UpdateStatus.DONE -> "Updated to ${YoutubeDL.getInstance().versionName(app) ?: "the newest version"}"
                    else -> "Video support is up to date"
                }
            }
            main.post { done(r) }
        }
    }

    private fun emit(job: Job) {
        val m = job.toMap()
        main.post { sink(m) }
    }

    private fun file() = Sample.dir(app, "video-jobs.json").also { it.parentFile?.mkdirs() }

    private fun save() {
        val arr = JSONArray()
        for (j in jobs.values) {
            arr.put(JSONObject().apply {
                put("id", j.id); put("url", j.url); put("name", j.name); put("format", j.format)
                put("audioOnly", j.audioOnly); put("addedAt", j.addedAt); put("path", j.path)
                put("subLang", j.subLang ?: JSONObject.NULL); put("subAuto", j.subAuto)
                put("total", j.total ?: JSONObject.NULL); put("done", j.done)
                // A download cut off by the app closing comes back paused.
                put("state", if (j.state == "done" || j.state == "failed") j.state else "paused")
                put("error", j.error ?: JSONObject.NULL)
                put("carryOn", j.state == "queued" || j.state == "connecting" || j.state == "downloading")
            })
        }
        runCatching { file().writeText(arr.toString()) }
    }

    private fun load() {
        val text = runCatching { file().readText() }.getOrNull() ?: return
        val arr = runCatching { JSONArray(text) }.getOrNull() ?: return
        for (i in 0 until arr.length()) {
            val o = arr.getJSONObject(i)
            val j = Job(
                o.getString("id"), o.getString("url"), o.optString("name"), o.optString("format", "best"), o.optBoolean("audioOnly"), o.optLong("addedAt"),
                if (o.isNull("subLang")) null else o.optString("subLang").takeIf { it.isNotEmpty() }, o.optBoolean("subAuto"),
            )
            j.state = o.optString("state", "paused")
            j.path = o.optString("path")
            j.total = if (o.isNull("total")) null else o.optLong("total")
            j.done = o.optLong("done")
            j.error = if (o.isNull("error")) null else o.optString("error")
            j.carryOn = o.optBoolean("carryOn") && j.state == "paused"
            jobs[j.id] = j
        }
    }
}
