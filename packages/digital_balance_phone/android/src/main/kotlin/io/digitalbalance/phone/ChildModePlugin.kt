package io.digitalbalance.phone

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Çocuk modu ayarlarının Flutter tarafı (`digital_balance_phone.dart`).
 * - `get` → `{apps, minutes, biometric, password, finger, access}`
 * - `set {apps, minutes, biometric}`, `password {password}` (4–12 rakam)
 * - `start` → null ya da neden: `access` · `password` · `apps`
 */
class ChildModePlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var ctx: Context
    private lateinit var work: ExecutorService
    private val main = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ctx = binding.applicationContext
        work = Executors.newSingleThreadExecutor()
        channel = MethodChannel(binding.binaryMessenger, "digital_balance/child_mode").also { it.setMethodCallHandler(this) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        work.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val mode = PhoneChildMode.mode(ctx)
        val app = PhoneChildMode.app(ctx)
        when (call.method) {
            "get" -> later(result) {
                val c = mode.config
                mapOf(
                    "apps" to c.apps.toList(), "minutes" to c.minutes, "biometric" to c.biometric,
                    "password" to app.passwordSet(ctx),
                    "finger" to ExitActivity.available(ctx), "access" to app.connected,
                )
            }
            "set" -> later(result) {
                val c = ChildMode.Config(
                    call.argument<List<String>>("apps")!!.toSet(), call.argument<Int>("minutes")!!, call.argument<Boolean>("biometric")!!,
                )
                check(mode.configure(c)) { "çocuk modu açık ya da süre geçersiz" }
            }
            "password" -> later(result) {
                val p = call.argument<String>("password")!!
                require(PIN.matches(p)) { "parola 4-12 rakam olmalı" }
                // Erişilebilirlik kapatılmışsa mod zaten işlemiyor: unutan böyle yeni parola koyar.
                check(!mode.active || !app.connected) { "çocuk modu açık" }
                mode.stop()
                app.setPassword(ctx, p)
            }
            "start" -> result.success(
                when {
                    !app.connected -> "access"
                    !app.passwordSet(ctx) -> "password"
                    !mode.start() -> "apps"
                    else -> {
                        app.host?.refresh()
                        null
                    }
                },
            )
            else -> result.notImplemented()
        }
    }

    private fun later(result: MethodChannel.Result, block: () -> Any?) = work.execute {
        val r = runCatching(block)
        main.post {
            r.onSuccess { result.success(if (it is Unit) null else it) }.onFailure {
                Log.w("ChildMode", "yapılamadı", it)
                result.error("failed", null, null)
            }
        }
    }

    private companion object {
        val PIN = Regex("[0-9]{4,${ChildCover.MAX_PIN}}")
    }
}
