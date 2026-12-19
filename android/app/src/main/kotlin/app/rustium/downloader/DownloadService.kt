package app.rustium.downloader

import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import org.json.JSONObject

/**
 * Keeps the process, and so every download, running while the app is in the background.
 * Shows one notification with live progress and Pause all / Resume all, and stops itself a few
 * seconds after nothing is left to do.
 */
class DownloadService : Service() {
    companion object {
        const val CHANNEL = "downloads"
        const val CHANNEL_DONE = "finished"
        private const val ID = 7
        private const val ID_DONE = 8
        private const val PAUSE = "app.rustium.downloader.PAUSE_ALL"
        private const val RESUME = "app.rustium.downloader.RESUME_ALL"
        private const val IDLE_STOP_MS = 8000L

        fun start(context: Context) {
            val i = Intent(context, DownloadService::class.java)
            runCatching { ContextCompat.startForegroundService(context, i) }
        }
    }

    /** Notification buttons, handled without opening the app. */
    class Actions : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.action) {
                PAUSE -> {
                    RustCore.pauseAll()
                    VideoJobs.pauseAll()
                }
                RESUME -> {
                    RustCore.resumeAll()
                    VideoJobs.resumeAll()
                    start(context)
                }
            }
        }
    }

    private val main = Handler(Looper.getMainLooper())
    private var idleSince = 0L
    private var hadWork = false
    private var wake: PowerManager.WakeLock? = null
    private var wifi: WifiManager.WifiLock? = null

    private val tick = object : Runnable {
        override fun run() {
            update()
            main.postDelayed(this, 1000)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        val pm = getSystemService(PowerManager::class.java)
        wake = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "rustium:downloads").apply { setReferenceCounted(false) }
        @Suppress("DEPRECATION")
        val mode = if (Build.VERSION.SDK_INT >= 29) WifiManager.WIFI_MODE_FULL_HIGH_PERF else WifiManager.WIFI_MODE_FULL_HIGH_PERF
        wifi = applicationContext.getSystemService(WifiManager::class.java).createWifiLock(mode, "rustium:downloads").apply { setReferenceCounted(false) }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val n = build(Status.read())
        if (Build.VERSION.SDK_INT >= 29) {
            ServiceCompat.startForeground(this, ID, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC)
        } else {
            startForeground(ID, n)
        }
        idleSince = 0
        wake?.acquire(6 * 60 * 60 * 1000L)
        wifi?.acquire()
        main.removeCallbacks(tick)
        main.post(tick)
        return START_NOT_STICKY
    }

    /** Android 15 limits data-sync services; stop cleanly when told to. */
    override fun onTimeout(startId: Int, fgsType: Int) {
        RustCore.pauseAll()
        stopSelf()
    }

    override fun onDestroy() {
        main.removeCallbacks(tick)
        runCatching { wake?.release() }
        runCatching { wifi?.release() }
        super.onDestroy()
    }

    private fun update() {
        val s = Status.read()
        val nm = getSystemService(NotificationManager::class.java)
        val working = s.active + s.queued > 0
        if (working) {
            hadWork = true
            idleSince = 0
            nm.notify(ID, build(s))
            return
        }
        if (idleSince == 0L) idleSince = System.currentTimeMillis()
        nm.notify(ID, build(s))
        if (System.currentTimeMillis() - idleSince > IDLE_STOP_MS) {
            val wanted = getSharedPreferences("app", MODE_PRIVATE).getBoolean("notifyDone", true)
            if (hadWork && s.paused == 0 && wanted) nm.notify(ID_DONE, done())
            ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
            stopSelf()
        }
    }

    private fun openApp(): PendingIntent = PendingIntent.getActivity(
        this, 0,
        Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    private fun action(name: String): PendingIntent = PendingIntent.getBroadcast(
        this, name.hashCode(),
        Intent(this, Actions::class.java).setAction(name),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    private fun build(s: Status): Notification {
        val r = Words.res(this)
        val title = when {
            s.active > 0 -> if (s.active == 1 && s.first != null) r.getString(R.string.notification_downloading_name, s.first) else r.getQuantityString(R.plurals.notification_downloading_files, s.active, s.active)
            s.queued > 0 -> r.getQuantityString(R.plurals.notification_waiting, s.queued, s.queued)
            s.paused > 0 -> r.getQuantityString(R.plurals.notification_paused, s.paused, s.paused)
            else -> r.getString(R.string.notification_finished)
        }
        val parts = mutableListOf<String>()
        if (s.down > 0) parts += Words.speed(r, s.down)
        if (s.all > 0) parts += "${(s.have * 100 / s.all).coerceIn(0, 100)}%"
        s.eta?.let { parts += r.getString(R.string.notification_time_left, Words.eta(r, it)) }
        val b = NotificationCompat.Builder(this, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_download)
            .setColor(0xFF22F0E6.toInt())
            .setContentTitle(title)
            .setContentText(parts.joinToString("  ·  "))
            .setContentIntent(openApp())
            .setOngoing(s.active + s.queued > 0)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setCategory(NotificationCompat.CATEGORY_PROGRESS)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
        if (s.active > 0) {
            if (s.all > 0) b.setProgress(1000, (s.have * 1000 / s.all).toInt(), false) else b.setProgress(0, 0, true)
            b.addAction(0, r.getString(R.string.notification_pause_all), action(PAUSE))
        } else if (s.paused > 0) {
            b.addAction(0, r.getString(R.string.notification_resume_all), action(RESUME))
        }
        return b.build()
    }

    private fun done(): Notification {
        val r = Words.res(this)
        return NotificationCompat.Builder(this, CHANNEL_DONE)
            .setSmallIcon(R.drawable.ic_stat_download)
            .setColor(0xFF3DF5A7.toInt())
            .setContentTitle(r.getString(R.string.notification_finished))
            .setContentText(r.getString(R.string.notification_tap_to_open))
            .setContentIntent(openApp())
            .setAutoCancel(true)
            .build()
    }

    /** Engine and yt-dlp work together. */
    private data class Status(
        val active: Int, val queued: Int, val paused: Int, val down: Long,
        val have: Long, val all: Long, val eta: Long?, val first: String?,
    ) {
        companion object {
            fun read(): Status {
                val text = runCatching { RustCore.summary() }.getOrDefault("")
                val v = VideoJobs.summary()
                if (text.isEmpty()) return Status(v.active, v.queued, v.paused, v.speed, 0, 0, null, v.first)
                val j = JSONObject(text)
                return Status(
                    active = j.optInt("active") + v.active,
                    queued = j.optInt("queued") + v.queued,
                    paused = j.optInt("paused") + v.paused,
                    down = j.optLong("down") + v.speed,
                    have = j.optLong("have"),
                    all = j.optLong("all"),
                    eta = if (j.isNull("eta")) null else j.optLong("eta"),
                    first = if (j.isNull("first")) v.first else j.optString("first"),
                )
            }
        }
    }
}

fun speed(bps: Long): String = "${size(bps)}/s"

fun size(bytes: Long): String {
    if (bytes < 1000) return "$bytes B"
    val units = arrayOf("KB", "MB", "GB", "TB")
    var v = bytes / 1000.0
    var i = 0
    while (v >= 1000 && i < units.size - 1) {
        v /= 1000
        i++
    }
    val digits = if (v >= 100) 0 else if (v >= 10) 1 else 2
    return "%.${digits}f %s".format(v, units[i])
}

fun eta(secs: Long): String = when {
    secs < 60 -> "$secs s"
    secs < 3600 -> "${secs / 60} min"
    else -> "${secs / 3600} h ${(secs % 3600) / 60} min"
}
