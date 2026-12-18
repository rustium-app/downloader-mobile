package app.rustium.downloader

import android.content.Context
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import org.json.JSONArray
import org.json.JSONObject
import java.net.Inet4Address
import java.net.Inet6Address
import java.util.concurrent.ConcurrentHashMap

/**
 * Finds Wi-Fi, mobile data and Ethernet and hands them to the engine, which binds each
 * connection to one of them. With "Mobile data with Wi-Fi" on, it asks Android to keep mobile
 * data up even while Wi-Fi is connected, so both carry the same download.
 */
object NetworkWatcher {
    private const val PREFS = "networks"
    private lateinit var cm: ConnectivityManager
    private lateinit var appContext: Context
    private val caps = ConcurrentHashMap<Network, NetworkCapabilities>()
    private val links = ConcurrentHashMap<Network, LinkProperties>()
    private var cellRequest: ConnectivityManager.NetworkCallback? = null

    @Volatile
    var mobileOn = false
        private set

    fun start(context: Context) {
        appContext = context.applicationContext
        cm = appContext.getSystemService(ConnectivityManager::class.java)
        mobileOn = appContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean("mobile", false)
        val all = NetworkRequest.Builder().addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET).build()
        cm.registerNetworkCallback(all, object : ConnectivityManager.NetworkCallback() {
            override fun onCapabilitiesChanged(network: Network, c: NetworkCapabilities) {
                caps[network] = c
                push()
            }

            override fun onLinkPropertiesChanged(network: Network, lp: LinkProperties) {
                links[network] = lp
                push()
            }

            override fun onLost(network: Network) {
                caps.remove(network)
                links.remove(network)
                push()
            }
        })
        if (mobileOn) requestCell()
    }

    fun setMobile(on: Boolean) {
        mobileOn = on
        appContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean("mobile", on).apply()
        if (on) requestCell() else releaseCell()
        push()
    }

    /** Whether this phone has mobile data at all. */
    fun hasCell(): Boolean = appContext.packageManager.hasSystemFeature("android.hardware.telephony")

    private fun requestCell() {
        if (cellRequest != null) return
        val req = NetworkRequest.Builder()
            .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            .addTransportType(NetworkCapabilities.TRANSPORT_CELLULAR)
            .build()
        val cb = object : ConnectivityManager.NetworkCallback() {
            override fun onAvailable(network: Network) = push()
        }
        try {
            cm.requestNetwork(req, cb)
            cellRequest = cb
        } catch (_: SecurityException) {
        }
    }

    private fun releaseCell() {
        cellRequest?.let { runCatching { cm.unregisterNetworkCallback(it) } }
        cellRequest = null
    }

    private fun kindOf(c: NetworkCapabilities): String? = when {
        c.hasTransport(NetworkCapabilities.TRANSPORT_VPN) -> null
        c.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
        c.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ethernet"
        c.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "cell"
        else -> null
    }

    /** Sends the current list to the engine (safe to call before the engine starts). */
    fun push() {
        if (!::cm.isInitialized || !RustCore.isStarted()) return
        val active = cm.activeNetwork
        val activeCaps = active?.let { cm.getNetworkCapabilities(it) }
        // A VPN carries everything: leave routing to Android.
        if (activeCaps?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) == true) {
            RustCore.setNetworks("[]")
            return
        }
        val usable = caps.entries
            .filter { (_, c) -> c.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) && c.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) }
            .mapNotNull { (n, c) -> kindOf(c)?.let { Triple(n, c, it) } }
            .filter { (n, _, kind) -> mobileOn || n == active || (kind != "cell" && active == null) }
            .sortedBy { (n, _, kind) -> if (n == active) 0 else if (kind == "wifi") 1 else if (kind == "ethernet") 2 else 3 }
        val arr = JSONArray()
        // One entry per kind, with a stable id, so a network the user turned off stays off
        // when it reconnects.
        for ((n, _, kind) in usable.distinctBy { it.third }) {
            val lp = links[n] ?: cm.getLinkProperties(n)
            val v4 = lp?.linkAddresses?.map { it.address }?.firstOrNull { it is Inet4Address }?.hostAddress
            val v6 = lp != null &&
                lp.linkAddresses.any { val a = it.address; a is Inet6Address && !a.isLinkLocalAddress && !a.isSiteLocalAddress } &&
                lp.routes.any { it.isDefaultRoute && it.destination.address is Inet6Address }
            arr.put(JSONObject().apply {
                put("id", kind)
                put("name", when (kind) { "wifi" -> "Wi-Fi"; "cell" -> "Mobile data"; else -> "Ethernet" })
                put("kind", kind)
                put("handle", n.networkHandle)
                if (v4 != null) put("ipv4", v4)
                put("ipv6", v6)
            })
        }
        RustCore.setNetworks(arr.toString())
    }
}
