package app.rustium.downloader

import android.content.Context
import java.io.File

/** Sample mode for screenshots: its own app data, never the owner's downloads. */
object Sample {
    @Volatile
    var on = false

    /** The app's own folder [name], or its sample twin while sample mode is on. */
    fun dir(ctx: Context, name: String): File = if (on) File(File(ctx.filesDir, "sample"), name) else File(ctx.filesDir, name)
}
