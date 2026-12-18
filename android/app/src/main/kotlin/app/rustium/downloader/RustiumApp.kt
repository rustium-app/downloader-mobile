package app.rustium.downloader

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build

class RustiumApp : Application() {
    override fun onCreate() {
        super.onCreate()
        // Load the engine library before Flutter opens it, so both share one copy.
        RustCore
        if (Build.VERSION.SDK_INT >= 26) {
            val nm = getSystemService(NotificationManager::class.java)
            nm.createNotificationChannel(
                NotificationChannel(DownloadService.CHANNEL, "Downloads", NotificationManager.IMPORTANCE_LOW).apply {
                    description = "Progress while files download"
                    setShowBadge(false)
                },
            )
            nm.createNotificationChannel(
                NotificationChannel(DownloadService.CHANNEL_DONE, "Finished", NotificationManager.IMPORTANCE_DEFAULT).apply {
                    description = "When downloads finish"
                },
            )
        }
        NetworkWatcher.start(this)
    }
}
