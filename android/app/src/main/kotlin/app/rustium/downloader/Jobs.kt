package app.rustium.downloader

/** Counts of the downloads yt-dlp runs, for the notification. */
data class JobsSummary(val active: Int, val queued: Int, val paused: Int, val speed: Long, val first: String?)

/** Sends one job's state (or {"id", "removed": true}) to the screens. */
typealias JobSink = (Map<String, Any?>) -> Unit
