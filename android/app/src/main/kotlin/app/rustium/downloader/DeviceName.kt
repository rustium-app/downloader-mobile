package app.rustium.downloader

import android.os.Build

/** The phone's everyday name ("Galaxy S23 Ultra", "Pixel 9 Pro"), never the name its owner gave it. */
object DeviceName {
    private val galaxy = mapOf(
        "S901" to "Galaxy S22", "S906" to "Galaxy S22+", "S908" to "Galaxy S22 Ultra",
        "S911" to "Galaxy S23", "S916" to "Galaxy S23+", "S918" to "Galaxy S23 Ultra", "S711" to "Galaxy S23 FE",
        "S921" to "Galaxy S24", "S926" to "Galaxy S24+", "S928" to "Galaxy S24 Ultra", "S721" to "Galaxy S24 FE",
        "S931" to "Galaxy S25", "S936" to "Galaxy S25+", "S938" to "Galaxy S25 Ultra", "S937" to "Galaxy S25 Edge",
        "F936" to "Galaxy Z Fold4", "F721" to "Galaxy Z Flip4", "F946" to "Galaxy Z Fold5", "F731" to "Galaxy Z Flip5",
        "F956" to "Galaxy Z Fold6", "F741" to "Galaxy Z Flip6", "F966" to "Galaxy Z Fold7", "F766" to "Galaxy Z Flip7",
        "A546" to "Galaxy A54", "A556" to "Galaxy A55", "A566" to "Galaxy A56", "A346" to "Galaxy A34", "A356" to "Galaxy A35",
        "A366" to "Galaxy A36", "A256" to "Galaxy A25", "A266" to "Galaxy A26", "A155" to "Galaxy A15", "A165" to "Galaxy A16",
        "M346" to "Galaxy M34", "M356" to "Galaxy M35", "E346" to "Galaxy F34",
    )

    fun get(): String {
        val market = runCatching {
            val get = Class.forName("android.os.SystemProperties").getMethod("get", String::class.java)
            listOf("ro.product.marketname", "ro.product.vendor.marketname", "ro.vendor.oplus.market.name", "ro.config.marketing_name", "ro.vivo.market.name")
                .map { get.invoke(null, it) as? String ?: "" }
                .firstOrNull { it.isNotBlank() }
        }.getOrNull()
        if (!market.isNullOrBlank()) return market
        val model = Build.MODEL ?: ""
        val code = Regex("^SM-([A-Z]\\d{3})").find(model)?.groupValues?.get(1)
        if (code != null) galaxy[code]?.let { return it }
        val maker = (Build.MANUFACTURER ?: "").replaceFirstChar { it.uppercase() }
        return if (maker.isEmpty() || model.startsWith(maker, ignoreCase = true) || model.startsWith("Pixel")) model else "$maker $model"
    }
}
