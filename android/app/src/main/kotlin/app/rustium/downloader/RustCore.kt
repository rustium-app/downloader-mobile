package app.rustium.downloader

/** The Rust engine in this process (librustium_core.so, the same library the screens use). */
object RustCore {
    init {
        System.loadLibrary("rustium_core")
    }

    /** JSON list of networks: [{"id","name","kind":"wifi|cell|ethernet","handle","ipv4","ipv6"}]. */
    @JvmStatic external fun setNetworks(json: String)

    @JvmStatic external fun isStarted(): Boolean

    /** JSON with active, queued, paused, down, up, have, all, eta and first; "" before start. */
    @JvmStatic external fun summary(): String

    @JvmStatic external fun pauseAll()

    @JvmStatic external fun resumeAll()
}
