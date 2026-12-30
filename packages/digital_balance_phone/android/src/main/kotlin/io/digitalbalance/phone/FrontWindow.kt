package io.digitalbalance.phone

/** Öndeki pencerelere göre kapalı bir uygulamanın açık olup olmadığı. Kilitleyen sınıf eşitler. */
internal class FrontWindow(var closed: Boolean, private val open: (String) -> Boolean) {
    private var pending: Boolean? = null

    fun close() {
        closed = true
        pending = null
    }

    /** true: açık, false: kapalı, null: durum çubuğu ya da klavye, bir şey değiştirmez. */
    private fun allowed(pkg: String, sys: SystemPackages): Boolean? = when (pkg) {
        in sys.neutral -> null
        in sys.calls -> true
        else -> open(pkg)
    }

    /**
     * [pkg]'nin [cls] penceresi öne geldi. Kendi uygulamamızda yalnız etkinlikler sayılır: kapatan
     * ekranın kendisi de bu paketten pencere olayı üretir. [leaving]: çıkış onayı önde.
     */
    fun window(pkg: String, cls: String, sys: SystemPackages, leaving: Boolean) {
        val ok = (if (pkg != sys.own) allowed(pkg, sys) else if (cls.startsWith(sys.own)) leaving else null) ?: return
        closed = !ok
        pending = null
    }

    /**
     * Ekranda duran uygulama pencereleri (bölünmüş ekran ve küçük pencere dahil). Geçiş sırasında iki
     * uygulama birden görünebildiği için karar art arda iki kez aynı çıkınca uygulanır.
     */
    fun visible(pkgs: Set<String>, sys: SystemPackages, leaving: Boolean) {
        val seen = pkgs.mapNotNull { if (it == sys.own) leaving else allowed(it, sys) }
        if (seen.isEmpty()) return
        val close = false in seen
        if (pending == close) closed = close
        pending = close
    }
}
