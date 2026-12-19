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
        Words.channels(this)
        NetworkWatcher.start(this)
    }
}
