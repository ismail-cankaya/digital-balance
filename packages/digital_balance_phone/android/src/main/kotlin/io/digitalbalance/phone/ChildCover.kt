package io.digitalbalance.phone

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.GridLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import java.util.concurrent.Executors

/**
 * İzinli olmayan her şeyin üstünü kapatan ekran: izinli uygulamalar, telefon, kalan süre ve çıkış.
 * Etkinlik değil erişilebilirlik katmanıdır; bölünmüş ekranda ve son uygulamalarda da örter.
 */
internal class ChildCover(private val service: AccessibilityService, private val face: CoverFace) {
    private val wm = service.getSystemService(WindowManager::class.java)
    private val main = Handler(Looper.getMainLooper())
    private val work = Executors.newSingleThreadExecutor()
    private var root: View? = null
    private var left: TextView? = null
    private var pin: StringBuilder? = null // dolu: parola tuşları açık
    private var passed = false // parola doğru, seçim bekleniyor
    private var shown: Pair<Int, Set<String>>? = null

    private fun dp(n: Int) = (n * service.resources.displayMetrics.density).toInt()

    fun show() {
        if (root != null) {
            // Ekran açıkken süre doldu ya da kural değişti.
            if (pin == null && !passed && shown != face.title to face.apps) rebuild() else showNote()
            return
        }
        val v = build()
        wm.addView(
            v,
            WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT, WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                PixelFormat.OPAQUE,
            ).apply { title = service.localized(face.title) },
        )
        root = v
        shown = face.title to face.apps
    }

    fun hide() {
        root?.let { runCatching { wm.removeView(it) } }
        root = null
        left = null
        pin = null
        passed = false
    }

    private fun rebuild() {
        val (keep, ok) = pin to passed
        hide()
        pin = keep
        passed = ok
        show()
    }

    private fun text(s: String, size: Float) = TextView(service).apply {
        text = s
        textSize = size
        setTextColor(Color.WHITE)
        gravity = Gravity.CENTER
        setPadding(0, dp(6), 0, dp(6))
    }

    private fun button(s: Int, f: () -> Unit) = Button(service).apply {
        setText(s)
        isAllCaps = false
        setOnClickListener { f() }
    }

    private fun build(): View {
        val column = LinearLayout(service).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(24), dp(64), dp(24), dp(48))
        }
        column.addView(text(service.localized(face.title), 26f).apply { isAccessibilityHeading = true })
        val code = pin
        if (passed) choices(column) else if (code == null) apps(column) else keys(column, code)
        return ScrollView(service).apply {
            setBackgroundColor(Color.rgb(24, 38, 62))
            isFillViewport = true
            addView(column)
        }
    }

    private fun showNote() {
        val t = face.note(service)
        if (left?.text?.toString() != t) left?.text = t
    }

    private fun apps(column: LinearLayout) {
        left = text("", 16f).also(column::addView)
        showNote()
        if (face.apps.isNotEmpty()) {
            val pm = service.packageManager
            val grid = GridLayout(service).apply { columnCount = 3 }
            val list = face.apps.mapNotNull { p ->
                try {
                    val info = pm.getApplicationInfo(p, 0)
                    Triple(p, pm.getApplicationLabel(info).toString(), pm.getApplicationIcon(info))
                } catch (_: PackageManager.NameNotFoundException) { // kaldırılmış
                    null
                }
            }.sortedBy { it.second.lowercase() }
            for ((p, label, icon) in list) {
                grid.addView(
                    LinearLayout(service).apply {
                        orientation = LinearLayout.VERTICAL
                        gravity = Gravity.CENTER
                        setPadding(dp(8), dp(12), dp(8), dp(12))
                        contentDescription = label
                        isClickable = true
                        isFocusable = true
                        setOnClickListener { open(pm.getLaunchIntentForPackage(p)) }
                        addView(ImageView(service).apply { setImageDrawable(icon) }, LinearLayout.LayoutParams(dp(56), dp(56)))
                        addView(text(label, 13f).apply { maxLines = 2 }, LinearLayout.LayoutParams(dp(88), -2))
                    },
                )
            }
            column.addView(grid, LinearLayout.LayoutParams(-2, -2).apply { topMargin = dp(16) })
        }
        column.addView(button(R.string.child_phone) { open(Intent(Intent.ACTION_DIAL)) }, spaced())
        column.addView(button(face.exit) { pin = StringBuilder(); rebuild() }, spaced())
    }

    private fun choices(column: LinearLayout) {
        for ((label, act) in face.choices) column.addView(button(label, act), spaced())
        column.addView(button(R.string.child_back) { passed = false; rebuild() }, spaced())
    }

    private fun spaced() = LinearLayout.LayoutParams(-2, -2).apply { topMargin = dp(16) }

    private fun open(i: Intent?) {
        // Ekran, uygulama gerçekten öne gelince kalkar.
        runCatching { service.startActivity((i ?: return).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) }
    }

    private fun keys(column: LinearLayout, code: StringBuilder) {
        val note = text(service.localized(R.string.child_enter), 16f).apply { accessibilityLiveRegion = View.ACCESSIBILITY_LIVE_REGION_POLITE }
        val dots = text("", 28f)
        fun draw() {
            dots.text = "•".repeat(code.length)
        }
        column.addView(note)
        column.addView(dots)
        val grid = GridLayout(service).apply { columnCount = 3 }
        val all = mutableListOf<View>()
        fun key(label: String, say: String = label, f: () -> Unit) {
            val b = Button(service).apply {
                text = label
                textSize = 22f
                contentDescription = say
                setOnClickListener { f() }
            }
            all += b
            grid.addView(b, GridLayout.LayoutParams().apply { width = dp(84); height = dp(64) })
        }
        fun check() {
            if (code.isEmpty()) return
            all.forEach { it.isEnabled = false }
            val typed = code.toString()
            work.execute {
                val r = runCatching { PhoneChildMode.app(service).check(service, typed) }.getOrNull()
                main.post {
                    if (r == PasswordCheck.Ok) {
                        pin = null
                        if (root == null) return@post // ekran bu arada kalktı
                        if (face.choices.isEmpty()) return@post face.passed()
                        passed = true
                        return@post rebuild()
                    }
                    all.forEach { it.isEnabled = true }
                    code.clear()
                    draw()
                    note.text = when (r) {
                        is PasswordCheck.Wrong -> service.localized(R.string.child_wrong, r.remaining)
                        is PasswordCheck.Locked -> service.localized(R.string.child_wait, ((r.retryAfterSeconds + 59) / 60).toInt())
                        else -> service.localized(R.string.child_failed)
                    }
                }
            }
        }
        for (n in 1..9) key("$n") { if (code.length < MAX_PIN) code.append(n); draw() }
        key("⌫", service.localized(R.string.child_delete)) { if (code.isNotEmpty()) code.setLength(code.length - 1); draw() }
        key("0") { if (code.length < MAX_PIN) code.append(0); draw() }
        key("✓", service.localized(R.string.child_ok)) { check() }
        column.addView(grid, spaced())
        if (face.biometric) column.addView(button(R.string.child_finger) { ExitActivity.open(service) }, spaced())
        column.addView(button(R.string.child_back) { pin = null; rebuild() }, spaced())
    }

    companion object {
        const val MAX_PIN = 12
    }
}
