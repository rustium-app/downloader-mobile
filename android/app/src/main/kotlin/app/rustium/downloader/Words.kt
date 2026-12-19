package app.rustium.downloader

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.res.Configuration
import android.content.res.Resources
import android.os.Build
import java.util.Locale

/** The notification's words in the language chosen in the app (strings made from lib/l10n). */
object Words {
    private const val PREFS = "rustium-words"

    fun setLanguage(ctx: Context, lang: String) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString("lang", lang).apply()
        channels(ctx)
    }

    fun res(ctx: Context): Resources {
        val lang = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString("lang", "") ?: ""
        if (lang.isEmpty()) return ctx.resources
        val conf = Configuration(ctx.resources.configuration)
        conf.setLocale(Locale.forLanguageTag(lang))
        return ctx.createConfigurationContext(conf).resources
    }

    /** Creates, or renames in the new language, the two notification categories. */
    fun channels(ctx: Context) {
        if (Build.VERSION.SDK_INT < 26) return
        val r = res(ctx)
        val nm = ctx.getSystemService(NotificationManager::class.java)
        nm.createNotificationChannel(
            NotificationChannel(DownloadService.CHANNEL, r.getString(R.string.notification_channel_progress), NotificationManager.IMPORTANCE_LOW).apply {
                description = r.getString(R.string.notification_channel_progress_about)
                setShowBadge(false)
            },
        )
        nm.createNotificationChannel(
            NotificationChannel(DownloadService.CHANNEL_DONE, r.getString(R.string.notification_channel_done), NotificationManager.IMPORTANCE_DEFAULT).apply {
                description = r.getString(R.string.notification_channel_done_about)
            },
        )
    }

    fun size(r: Resources, bytes: Long): String {
        if (bytes < 1000) return "$bytes ${r.getString(R.string.unit_b)}"
        val units = arrayOf(R.string.unit_k_b, R.string.unit_m_b, R.string.unit_g_b, R.string.unit_t_b)
        var v = bytes / 1000.0
        var i = 0
        while (v >= 1000 && i < units.size - 1) {
            v /= 1000
            i++
        }
        val digits = if (v >= 100) 0 else if (v >= 10) 1 else 2
        val n = String.format(Locale.ROOT, "%.${digits}f", v).replace(".", r.getString(R.string.decimal_point))
        return "$n ${r.getString(units[i])}"
    }

    fun speed(r: Resources, bps: Long): String {
        val s = size(r, bps)
        val cut = s.lastIndexOf(' ')
        return s.substring(0, cut) + " " + r.getString(R.string.per_second, s.substring(cut + 1))
    }

    fun eta(r: Resources, secs: Long): String = when {
        secs < 60 -> r.getString(R.string.duration_seconds, secs.toInt())
        secs < 3600 -> r.getString(R.string.duration_minutes, (secs / 60).toInt())
        (secs % 3600) / 60 == 0L -> r.getString(R.string.duration_hours, (secs / 3600).toInt())
        else -> r.getString(R.string.duration_hours_minutes, (secs / 3600).toInt(), ((secs % 3600) / 60).toInt())
    }
}
