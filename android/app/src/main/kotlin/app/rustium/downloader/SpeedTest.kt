package app.rustium.downloader

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Handler
import android.os.Looper
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicLong
import kotlin.concurrent.thread
import kotlin.random.Random

/**
 * Measures each network on its own (ping, download, upload) and then all of them at once, the
 * way Rustium downloads. Every connection is opened on one chosen network with
 * Network.openConnection, so Wi-Fi and mobile data are measured apart. Test files come from
 * Cloudflare's public speed test (speed.cloudflare.com).
 */
object SpeedTest {
    private const val DOWN = "https://speed.cloudflare.com/__down?bytes="
    private const val UP = "https://speed.cloudflare.com/__up"
    private const val DOWN_SECONDS = 8.0
    private const val UP_SECONDS = 6.0
    /** Mobile data plans are not free: stop a network's download test after this much. */
    private const val CELL_CAP = 120L * 1000 * 1000
    // Mobile data spent on uploading, and on the all-at-once download: about 400 MB at most in all.
    private const val CELL_UP_CAP = 60L * 1000 * 1000
    private const val ALL_CAP = 200L * 1000 * 1000

    private val main = Handler(Looper.getMainLooper())
    private val stop = AtomicBoolean(false)
    @Volatile private var running = false
    private var sink: ((Map<String, Any?>) -> Unit)? = null

    fun setSink(s: ((Map<String, Any?>) -> Unit)?) {
        sink = s
    }

    private fun emit(m: Map<String, Any?>) = main.post { sink?.invoke(m) }

    private fun cm(ctx: Context) = ctx.getSystemService(ConnectivityManager::class.java)

    private fun kindOf(c: NetworkCapabilities?): String? = when {
        c == null -> null
        c.hasTransport(NetworkCapabilities.TRANSPORT_VPN) -> null
        // Phones list extra mobile networks for calls and picture messages (IMS, MMS) that
        // reach no internet: only one that carries the internet counts.
        !c.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) -> null
        !c.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_RESTRICTED) -> null
        c.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
        c.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ethernet"
        c.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "cell"
        else -> null
    }

    private fun nameOf(kind: String) = when (kind) {
        "wifi" -> "Wi-Fi"
        "cell" -> "Mobile data"
        else -> "Ethernet"
    }

    /** Usable networks now, plus mobile data if the phone has it (it is brought up for the test). */
    fun networks(ctx: Context): List<Map<String, Any?>> {
        val cm = cm(ctx)
        @Suppress("DEPRECATION")
        val found = cm.allNetworks.mapNotNull { n -> kindOf(cm.getNetworkCapabilities(n))?.let { it to n } }.distinctBy { it.first }
        val out = found.map { (k, _) -> mapOf("id" to k, "name" to nameOf(k), "kind" to k) }.toMutableList()
        if (out.none { it["kind"] == "cell" } && NetworkWatcher.hasCell()) out += mapOf("id" to "cell", "name" to "Mobile data", "kind" to "cell")
        return out.sortedBy { listOf("wifi", "ethernet", "cell").indexOf(it["kind"]) }
    }

    fun stop() = stop.set(true)

    fun start(ctx: Context, ids: List<String>, upload: Boolean, together: Boolean = false) {
        if (running) return
        running = true
        stop.set(false)
        thread(name = "rustium-speedtest") {
            var cellCallback: ConnectivityManager.NetworkCallback? = null
            try {
                val cm = cm(ctx)
                val nets = mutableMapOf<String, Network>()
                @Suppress("DEPRECATION")
                for (n in cm.allNetworks) kindOf(cm.getNetworkCapabilities(n))?.let { k -> nets.putIfAbsent(k, n) }
                if ("cell" in ids && "cell" !in nets) {
                    // Bring mobile data up next to Wi-Fi for the length of the test.
                    val got = java.util.concurrent.CountDownLatch(1)
                    val cb = object : ConnectivityManager.NetworkCallback() {
                        override fun onAvailable(network: Network) {
                            nets["cell"] = network
                            got.countDown()
                        }
                    }
                    cm.requestNetwork(NetworkRequest.Builder().addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET).addTransportType(NetworkCapabilities.TRANSPORT_CELLULAR).build(), cb)
                    cellCallback = cb
                    got.await(8, java.util.concurrent.TimeUnit.SECONDS)
                }
                val chosen = ids.mapNotNull { id -> nets[id]?.let { id to it } }
                if (chosen.isEmpty()) {
                    emit(mapOf("phase" to "error", "message" to "No network to test"))
                    return@thread
                }
                // Each network alone first (Wi-Fi, Ethernet, then mobile data, the order the list
                // comes in), then all of them at once, the way Rustium downloads.
                for ((id, n) in chosen) {
                    if (stop.get()) break
                    ping(id, n)
                    if (stop.get()) break
                    download(id, listOf(n), if (id == "cell") CELL_CAP else Long.MAX_VALUE)
                    if (upload && !stop.get()) upload(id, n, if (id == "cell") CELL_UP_CAP else Long.MAX_VALUE)
                }
                if (together && chosen.size > 1 && !stop.get()) {
                    download("all", chosen.map { it.second }, if (chosen.any { it.first == "cell" }) ALL_CAP else Long.MAX_VALUE)
                }
            } catch (e: Exception) {
                emit(mapOf("phase" to "error", "message" to (e.message ?: "The test stopped")))
            } finally {
                cellCallback?.let { cb -> runCatching { cm(ctx).unregisterNetworkCallback(cb) } }
                running = false
                emit(mapOf("phase" to "done"))
            }
        }
    }

    private fun open(n: Network, url: String): HttpURLConnection = (n.openConnection(URL(url)) as HttpURLConnection).apply {
        connectTimeout = 6000
        readTimeout = 8000
        useCaches = false
        setRequestProperty("User-Agent", "RustiumDownloader/0.1 speed test")
    }

    private fun ping(id: String, n: Network) {
        val times = mutableListOf<Long>()
        repeat(5) {
            if (stop.get()) return
            runCatching {
                val t0 = System.nanoTime()
                val c = open(n, DOWN + "0")
                c.inputStream.use { it.readBytes() }
                times += (System.nanoTime() - t0) / 1_000_000
            }
        }
        // The first request also sets up the connection; the best of the rest is the ping.
        val best = (if (times.size > 1) times.drop(1) else times).minOrNull() ?: 0
        emit(mapOf("phase" to "ping", "network" to id, "ping" to best))
    }

    private fun download(id: String, nets: List<Network>, cap: Long) {
        val bytes = AtomicLong(0)
        val deadline = System.nanoTime() + (DOWN_SECONDS * 1e9).toLong()
        val workers = nets.flatMap { n ->
            (0 until 6).map {
                thread(name = "speed-down") {
                    val buf = ByteArray(64 * 1024)
                    while (!stop.get() && System.nanoTime() < deadline && bytes.get() < cap) {
                        runCatching {
                            val c = open(n, DOWN + "25000000")
                            c.inputStream.use { input ->
                                while (!stop.get() && System.nanoTime() < deadline && bytes.get() < cap) {
                                    val r = input.read(buf)
                                    if (r < 0) break
                                    bytes.addAndGet(r.toLong())
                                }
                            }
                            c.disconnect()
                        }
                    }
                }
            }
        }
        report(id, "down", bytes, deadline, workers)
    }

    private fun upload(id: String, n: Network, cap: Long) {
        val bytes = AtomicLong(0)
        val deadline = System.nanoTime() + (UP_SECONDS * 1e9).toLong()
        val chunk = Random.nextBytes(1024 * 1024)
        val workers = (0 until 4).map {
            thread(name = "speed-up") {
                while (!stop.get() && System.nanoTime() < deadline && bytes.get() < cap) {
                    runCatching {
                        val c = open(n, UP)
                        c.requestMethod = "POST"
                        c.doOutput = true
                        c.setFixedLengthStreamingMode(chunk.size * 4)
                        c.setRequestProperty("Content-Type", "application/octet-stream")
                        c.outputStream.use { out ->
                            repeat(4) {
                                if (stop.get() || System.nanoTime() >= deadline || bytes.get() >= cap) return@runCatching
                                var off = 0
                                while (off < chunk.size) {
                                    val len = minOf(64 * 1024, chunk.size - off)
                                    out.write(chunk, off, len)
                                    bytes.addAndGet(len.toLong())
                                    off += len
                                }
                            }
                        }
                        c.inputStream.use { it.readBytes() }
                        c.disconnect()
                    }
                }
            }
        }
        report(id, "up", bytes, deadline, workers)
    }

    /** Samples the speed every 250 ms; the result leaves out the first second's ramp-up. */
    private fun report(id: String, phase: String, bytes: AtomicLong, deadline: Long, workers: List<Thread>) {
        val start = System.nanoTime()
        var last = 0L
        var lastT = start
        var smooth = 0.0
        var settledBytes = -1L
        var settledT = 0L
        while (System.nanoTime() < deadline && !stop.get() && workers.any { it.isAlive }) {
            Thread.sleep(250)
            val now = System.nanoTime()
            val b = bytes.get()
            val rate = (b - last) * 1e9 / (now - lastT)
            smooth = if (smooth == 0.0) rate else smooth * 0.6 + rate * 0.4
            last = b
            lastT = now
            if (settledBytes < 0 && now - start > 1_000_000_000L) {
                settledBytes = b
                settledT = now
            }
            emit(mapOf("phase" to phase, "network" to id, "bps" to smooth.toLong(), "progress" to ((now - start).toDouble() / (deadline - start)).coerceIn(0.0, 1.0)))
        }
        workers.forEach { runCatching { it.join(1500) } }
        val end = System.nanoTime()
        val total = bytes.get()
        val final = if (settledBytes >= 0 && end > settledT) ((total - settledBytes) * 1e9 / (end - settledT)).toLong() else (total * 1e9 / (end - start)).toLong()
        emit(mapOf("phase" to phase, "network" to id, "bps" to final, "final" to true))
    }
}
