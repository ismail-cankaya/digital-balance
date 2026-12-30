package io.digitalbalance.phone

import android.app.KeyguardManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import android.provider.Settings
import android.telecom.TelecomManager
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityWindowInfo
import android.widget.Toast
import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import java.io.File
import java.time.ZoneId

/** Çocuk modunun süreçteki tek durumu. */
object PhoneChildMode {
    @Volatile private var mode: ChildMode? = null
    @Volatile private var app: ChildModeApp? = null

    /** Çıkış onayı penceresi önde. */
    @Volatile var exitShown = false

    /** Pencere istendi; açılmazsa ekran kısa sürede yeniden kapanır. */
    @Volatile var exitAsked = 0L

    val leaving: Boolean get() = exitShown || exitAsked > 0 && SystemClock.elapsedRealtime() - exitAsked < 3_000

    fun app(ctx: Context): ChildModeApp = app ?: synchronized(this) { app ?: ChildModeApp.find(ctx).also { app = it } }

    fun mode(ctx: Context): ChildMode =
        mode ?: synchronized(this) { mode ?: ChildMode(File(app(ctx).dir(ctx), "child-mode.json")).also { mode = it } }

    @Volatile private var limit: PhoneLimit? = null

    /** Günlük süre; eşli cihaz buradan okur ve değiştirir. */
    fun limit(ctx: Context): PhoneLimit =
        limit ?: synchronized(this) { limit ?: PhoneLimit(File(app(ctx).dir(ctx), "phone-limit.json")).also { limit = it } }

    /** Kural ya da mod değişti: hizmetteki taraf kendini yeniler. */
    fun changed(ctx: Context) {
        val app = app(ctx)
        Handler(Looper.getMainLooper()).post { app.host?.refresh() }
    }

    internal fun clock(ctx: Context) = PhoneClock(
        System.currentTimeMillis(), SystemClock.elapsedRealtime(),
        Settings.Global.getInt(ctx.contentResolver, Settings.Global.BOOT_COUNT, 0), ZoneId.systemDefault(),
    )

    /** Telefonun kendi paketleri; üreticiye göre değişir. */
    fun system(ctx: Context): SystemPackages {
        val pm = ctx.packageManager
        fun of(action: String) = pm.queryIntentActivities(Intent(action), PackageManager.MATCH_SYSTEM_ONLY)
            .map { it.activityInfo.packageName }
        val calls = buildSet {
            ctx.getSystemService(TelecomManager::class.java)?.defaultDialerPackage?.let(::add)
            ctx.getSystemService(TelecomManager::class.java)?.systemDialerPackage()?.let(::add)
            addAll(of("com.android.phone.EmergencyDialer.DIAL"))
            addAll(of("android.telephony.action.EMERGENCY_ASSISTANCE"))
            addAll(CALL_SCREENS)
        }
        val keyboard = Settings.Secure.getString(ctx.contentResolver, Settings.Secure.DEFAULT_INPUT_METHOD)?.substringBefore('/')
        val permissions = Intent("android.content.pm.action.REQUEST_PERMISSIONS").resolveActivity(pm)?.packageName
        return SystemPackages(ctx.packageName, setOfNotNull("com.android.systemui", "android", keyboard, permissions), calls - ctx.packageName)
    }

    private fun TelecomManager.systemDialerPackage(): String? =
        if (Build.VERSION.SDK_INT >= 29) runCatching { getSystemDialerPackage() }.getOrNull() else null

    /** Arama ekranı telefon uygulamasından ayrı olan üreticiler. */
    private val CALL_SCREENS = setOf(
        "com.android.phone", "com.android.server.telecom", "com.android.incallui", "com.samsung.android.incallui",
    )
}

/** Erişilebilirlik hizmetine bağlı taraf: pencereleri izler, kapatan ekranı gösterir. Ana iş parçacığında. */
class ChildModeHost(private val service: AccessibilityService) {
    private val mode = PhoneChildMode.mode(service)
    private val limit = PhoneChildMode.limit(service)
    private val main = Handler(Looper.getMainLooper())
    private val power = service.getSystemService(PowerManager::class.java)
    private val keyguard = service.getSystemService(KeyguardManager::class.java)
    private val audio = service.getSystemService(AudioManager::class.java)
    private val cover = ChildCover(service, ChildFace(mode) { mode.stop(); refresh() })
    private val limitCover = ChildCover(service, LimitFace(limit, ::apply))
    private var left = Long.MAX_VALUE
    private var sys = PhoneChildMode.system(service)
    private var watching = false

    private val poll = object : Runnable {
        override fun run() {
            val on = power.isInteractive
            mode.tick(SystemClock.elapsedRealtime(), on)
            // Çocuk modunun kendi süresi vardır; o açıkken günlük süre işlemez.
            limit.tick(PhoneChildMode.clock(service), on && !mode.active && !keyguard.isKeyguardLocked)
            warn()
            look()
            // Ekran kapalıyken beklenir; açılınca [screen] yeniden başlatır.
            if (watching && on) main.postDelayed(this, if (mode.active) POLL_MS else LIMIT_POLL_MS)
        }
    }

    private val screen = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == Intent.ACTION_SCREEN_ON) start()
            apply()
        }
    }

    init {
        refresh()
    }

    /** Mod açıldı, kapandı ya da hizmet yeni bağlandı. */
    fun refresh() {
        val now = mode.active || limit.on
        if (now == watching) return apply()
        watching = now
        // Bölünmüş ekranı görmek için pencere listesi gerekir; mod kapalıyken istenmez.
        service.serviceInfo = service.serviceInfo?.apply {
            flags = if (watching) flags or AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS
            else flags and AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS.inv()
        }
        if (watching) {
            sys = PhoneChildMode.system(service)
            val f = IntentFilter().apply {
                addAction(Intent.ACTION_SCREEN_OFF)
                addAction(Intent.ACTION_SCREEN_ON)
                addAction(Intent.ACTION_USER_PRESENT)
            }
            service.registerReceiver(screen, f)
            start()
        } else {
            main.removeCallbacks(poll)
            runCatching { service.unregisterReceiver(screen) }
        }
        apply()
    }

    private fun start() {
        main.removeCallbacks(poll)
        if (watching) main.post(poll)
    }

    /** Kapanmadan 5 ve 1 dakika önce haber verir. */
    private fun warn() {
        val now = (if (mode.active) null else limit.leftMs) ?: Long.MAX_VALUE
        val due = WARN_MIN.any { now in 1..it * 60_000L && left > it * 60_000L }
        left = now
        if (due && power.isInteractive) {
            Toast.makeText(service, service.localized(R.string.limit_soon, ((now + 59_999) / 60_000).toInt()), Toast.LENGTH_LONG).show()
        }
    }

    fun onEvent(e: AccessibilityEvent) {
        if (!watching || e.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return
        val pkg = e.packageName?.toString() ?: return
        val cls = e.className?.toString().orEmpty()
        // Çıkış ekranı uygulamanın kendi etkinliği sayılır; sınıfı bu paketin adını taşır.
        val own = if (cls == ExitActivity::class.java.name) "${sys.own}.ExitActivity" else cls
        mode.window(pkg, own, sys, PhoneChildMode.leaving)
        limit.window(pkg, own, sys, PhoneChildMode.leaving)
        apply()
    }

    private fun look() {
        if (watching) {
            val seen = runCatching {
                service.windows.filter { it.type == AccessibilityWindowInfo.TYPE_APPLICATION }
                    .mapNotNull { it.root?.packageName?.toString() }.toSet()
            }.getOrDefault(emptySet())
            mode.visible(seen, sys, PhoneChildMode.leaving)
            limit.visible(seen, sys, PhoneChildMode.leaving)
        }
        apply()
    }

    private fun apply() {
        // Kilit ekranının ve çalan aramanın önüne geçilmez.
        val can = watching && !PhoneChildMode.leaving && power.isInteractive &&
            !keyguard.isKeyguardLocked && audio.mode != AudioManager.MODE_RINGTONE
        try {
            if (can && mode.covered) cover.show() else cover.hide()
            if (can && !mode.active && limit.covered) limitCover.show() else limitCover.hide()
        } catch (ex: RuntimeException) { // hizmet o anda kapanıyor
            Log.w("ChildMode", "ekran kapatılamadı", ex)
        }
    }

    fun close() {
        watching = false
        main.removeCallbacks(poll)
        runCatching { service.unregisterReceiver(screen) }
        cover.hide()
        limitCover.hide()
    }

    private companion object {
        const val POLL_MS = 1_000L

        /** Bütün gün sürer; pilden kısar. */
        const val LIMIT_POLL_MS = 3_000L
        val WARN_MIN = listOf(1, 5)
    }
}
