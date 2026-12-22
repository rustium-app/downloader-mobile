package app.rustium.downloader

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Environment
import android.provider.OpenableColumns
import android.provider.Settings
import android.webkit.MimeTypeMap
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val pending = mutableListOf<String>()
    private var linkSink: EventChannel.EventSink? = null
    private var jobSink: EventChannel.EventSink? = null
    private var pickResult: MethodChannel.Result? = null
    private var multicast: WifiManager.MulticastLock? = null
    private var voice: Voice? = null

    companion object {
        private const val PICK_TORRENT = 41
        private const val ASK_NOTIFY = 42
        private const val ASK_STORAGE = 43
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        val messenger = engine.dartExecutor.binaryMessenger
        intent?.let { read(it)?.let(pending::add) }
        // Sample mode for store and website screenshots: a separate, empty list and folder, so
        // pictures never show the owner's own downloads. Only from `adb shell am start --ez
        // rustium.sample true`; it lasts until the app is closed.
        if (intent?.getBooleanExtra("rustium.sample", false) == true) Sample.on = true

        EventChannel(messenger, "rustium/links").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(args: Any?, sink: EventChannel.EventSink) {
                linkSink = sink
            }

            override fun onCancel(args: Any?) {
                linkSink = null
            }
        })

        VideoJobs.init(this, downloadsDir().absolutePath) { m -> jobSink?.success(m) }
        EventChannel(messenger, "rustium/jobs/events").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(args: Any?, sink: EventChannel.EventSink) {
                jobSink = sink
            }

            override fun onCancel(args: Any?) {
                jobSink = null
            }
        })

        voice = Voice(this, messenger)

        MethodChannel(messenger, "rustium/native").setMethodCallHandler { call, result ->
            when (call.method) {
                "edition" -> result.success(BuildConfig.FLAVOR)
                "version" -> result.success(BuildConfig.VERSION_NAME)
                "paths" -> result.success(mapOf("data" to Sample.dir(this, "engine").absolutePath, "downloads" to downloadsDir().absolutePath))
                "deviceName" -> result.success(deviceName())
                "deviceModel" -> result.success(DeviceName.get())
                "takeLinks" -> {
                    result.success(pending.toList())
                    pending.clear()
                }
                "engineStarted" -> {
                    NetworkWatcher.push()
                    result.success(null)
                }
                "open" -> result.success(open(call.argument<String>("path") ?: ""))
                "share" -> {
                    share(call.argument<String>("path") ?: "")
                    result.success(null)
                }
                "keepRunning" -> {
                    DownloadService.start(this)
                    result.success(null)
                }
                "notificationsAllowed" -> result.success(NotificationManagerCompat.from(this).areNotificationsEnabled())
                "askNotifications" -> {
                    if (Build.VERSION.SDK_INT >= 33) {
                        ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), ASK_NOTIFY)
                    }
                    result.success(null)
                }
                "setMobileData" -> {
                    NetworkWatcher.setMobile(call.argument<Boolean>("on") == true)
                    result.success(null)
                }
                "mobileData" -> result.success(mapOf("available" to NetworkWatcher.hasCell(), "on" to NetworkWatcher.mobileOn))
                "pickTorrent" -> {
                    pickResult = result
                    val i = Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*")
                        .putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/x-bittorrent", "application/octet-stream"))
                    try {
                        startActivityForResult(i, PICK_TORRENT)
                    } catch (_: ActivityNotFoundException) {
                        pickResult = null
                        result.success(null)
                    }
                }
                "thumbnail" -> Thumbs.of(this, call.argument<String>("path") ?: "") { result.success(it) }
                "shareImage" -> {
                    shareImage(call.argument<ByteArray>("png") ?: ByteArray(0), call.argument<String>("name") ?: "rustium.png")
                    result.success(null)
                }
                "setLanguage" -> {
                    Words.setLanguage(applicationContext, call.argument<String>("lang") ?: "")
                    result.success(null)
                }
                "setWords" -> result.success(null)
                "openWeb" -> {
                    val u = call.argument<String>("url") ?: ""
                    if (u.startsWith("https://")) runCatching { startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(u)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) }
                    result.success(null)
                }
                "shareText" -> {
                    val t = call.argument<String>("text") ?: ""
                    runCatching { startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, t), null)) }
                    result.success(null)
                }
                "notificationSettings" -> {
                    val i = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    runCatching { startActivity(i) }
                    result.success(null)
                }
                "setNotifyDone" -> {
                    getSharedPreferences("app", MODE_PRIVATE).edit().putBoolean("notifyDone", call.argument<Boolean>("on") != false).apply()
                    result.success(null)
                }
                "tvListening" -> {
                    tvListening(call.argument<Boolean>("on") == true)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(messenger, "rustium/jobs").setMethodCallHandler { call, result ->
            when (call.method) {
                "list" -> result.success(VideoJobs.list())
                "videoInfo" -> VideoJobs.info(call.argument<String>("url") ?: "") { r ->
                    r.fold({ result.success(it) }, { result.error("video", it.message, null) })
                }
                "addVideo" -> runCatching {
                    VideoJobs.add(
                        call.argument("url")!!, call.argument("format") ?: "best", call.argument("title") ?: "Video", call.argument("audioOnly") ?: false,
                        call.argument<String>("subLang"), call.argument<Boolean>("subAuto") ?: false,
                    )
                }.fold({ result.success(it) }, { result.error("video", it.message, null) })
                "pause" -> {
                    VideoJobs.pause(call.argument("id")!!)
                    result.success(null)
                }
                "resume" -> {
                    VideoJobs.resume(call.argument("id")!!)
                    result.success(null)
                }
                "remove" -> {
                    VideoJobs.remove(call.argument("id")!!, call.argument("deleteFile") ?: false)
                    result.success(null)
                }
                "updateVideo" -> VideoJobs.update { r -> r.fold({ result.success(it) }, { result.error("video", it.message, null) }) }
                else -> result.notImplemented()
            }
        }

        EventChannel(messenger, "rustium/speed/events").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(args: Any?, sink: EventChannel.EventSink) {
                SpeedTest.setSink { m -> sink.success(m) }
            }

            override fun onCancel(args: Any?) {
                SpeedTest.setSink(null)
            }
        })
        MethodChannel(messenger, "rustium/speed").setMethodCallHandler { call, result ->
            when (call.method) {
                "networks" -> result.success(SpeedTest.networks(this))
                "start" -> {
                    SpeedTest.start(applicationContext, call.argument<List<String>>("networks") ?: emptyList(), call.argument<Boolean>("upload") != false, call.argument<Boolean>("together") == true)
                    result.success(null)
                }
                "stop" -> {
                    SpeedTest.stop()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        if (Build.VERSION.SDK_INT < 29 &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED
        ) {
            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE), ASK_STORAGE)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val link = read(intent) ?: return
        val sink = linkSink
        if (sink != null) sink.success(link) else pending.add(link)
    }

    /** A shared link, magnet link, pairing code or .torrent file from another app. */
    private fun read(intent: Intent): String? = when (intent.action) {
        Intent.ACTION_SEND -> intent.getStringExtra(Intent.EXTRA_TEXT)?.trim()?.takeIf { it.isNotEmpty() }
        Intent.ACTION_VIEW -> intent.data?.let { uri ->
            when (uri.scheme) {
                "magnet", "rustium", "http", "https" -> uri.toString()
                "content", "file" -> copyIn(uri)
                else -> null
            }
        }
        else -> null
    }

    /** Copies a .torrent file the user opened into the cache, where the engine can read it. */
    private fun copyIn(uri: Uri): String? = runCatching {
        var name = "opened.torrent"
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
            if (c.moveToFirst()) c.getString(0)?.let { name = it }
        }
        if (!name.endsWith(".torrent", ignoreCase = true)) name += ".torrent"
        val out = File(cacheDir, "torrents").apply { mkdirs() }.resolve(name.replace('/', '_'))
        contentResolver.openInputStream(uri)?.use { input -> out.outputStream().use { input.copyTo(it) } }
        out.absolutePath
    }.getOrNull()

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == PICK_TORRENT) {
            val r = pickResult
            pickResult = null
            r?.success(data?.data?.let { copyIn(it) })
        }
    }

    /** Download/Rustium when the phone lets us write there, else the app's own folder. */
    private fun downloadsDir(): File {
        if (Sample.on) return File(getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: filesDir, "RustiumSample").apply { mkdirs() }
        val public = File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS), "Rustium")
        val canWrite = Build.VERSION.SDK_INT >= 29 ||
            ContextCompat.checkSelfPermission(this, Manifest.permission.WRITE_EXTERNAL_STORAGE) == PackageManager.PERMISSION_GRANTED
        if (canWrite && (public.isDirectory || public.mkdirs())) {
            val probe = File(public, ".rustium-probe")
            if (runCatching { probe.writeText("ok"); probe.delete() }.getOrDefault(false)) return public
        }
        return File(getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: filesDir, "Rustium").apply { mkdirs() }
    }

    private fun deviceName(): String {
        val named = runCatching { Settings.Global.getString(contentResolver, Settings.Global.DEVICE_NAME) }.getOrNull()
        return named?.takeIf { it.isNotBlank() } ?: Build.MODEL ?: "Phone"
    }

    private fun uriFor(file: File): Uri = FileProvider.getUriForFile(this, "$packageName.files", file)

    private fun mimeOf(file: File): String =
        MimeTypeMap.getSingleton().getMimeTypeFromExtension(file.extension.lowercase()) ?: "*/*"

    private fun open(path: String): Boolean {
        val f = File(path)
        if (!f.exists()) return false
        if (f.isDirectory) {
            // A torrent with several files: open the first playable one, else the folder's first file.
            val first = f.walkTopDown().filter { it.isFile }.sortedByDescending { it.length() }.firstOrNull() ?: return false
            return open(first.absolutePath)
        }
        val i = Intent(Intent.ACTION_VIEW).setDataAndType(uriFor(f), mimeOf(f)).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            startActivity(Intent.createChooser(i, f.name).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
    }

    private fun share(path: String) {
        val f = File(path)
        if (!f.isFile) return
        val i = Intent(Intent.ACTION_SEND).setType(mimeOf(f)).putExtra(Intent.EXTRA_STREAM, uriFor(f)).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        runCatching { startActivity(Intent.createChooser(i, f.name)) }
    }

    /** The speed test card, shared as a picture. */
    private fun shareImage(png: ByteArray, name: String) {
        val f = File(cacheDir, "share").apply { mkdirs() }.resolve(name)
        f.writeBytes(png)
        val i = Intent(Intent.ACTION_SEND).setType("image/png").putExtra(Intent.EXTRA_STREAM, uriFor(f)).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        runCatching { startActivity(Intent.createChooser(i, null)) }
    }

    /** TVs announce themselves by multicast, which Android drops unless the app asks. */
    private fun tvListening(on: Boolean) {
        if (on) {
            if (multicast == null) {
                multicast = applicationContext.getSystemService(WifiManager::class.java).createMulticastLock("rustium:tv").apply {
                    setReferenceCounted(false)
                    acquire()
                }
            }
        } else {
            multicast?.let { runCatching { it.release() } }
            multicast = null
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == Voice.ASK_MIC) voice?.permissionResult(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
    }

    override fun onDestroy() {
        tvListening(false)
        voice?.close()
        super.onDestroy()
    }
}
