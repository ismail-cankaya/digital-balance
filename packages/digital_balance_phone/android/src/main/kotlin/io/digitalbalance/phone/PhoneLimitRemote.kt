package io.digitalbalance.phone

import android.content.Context
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.buildJsonObject

/** Eşli cihazın günlük süreye ulaştığı yer; uygulama kendi protokolünden çağırır (ADR-0010). */
object PhoneLimitRemote {
    /** Biçimi: contract/README.md "Telefon". */
    fun view(ctx: Context): JsonObject {
        val l = PhoneChildMode.limit(ctx)
        l.tick(PhoneChildMode.clock(ctx), using = false) // hizmet kapalıyken de bugünü göstersin
        return buildJsonObject {
            put("allowed", JsonPrimitive(l.allowed))
            put("access", JsonPrimitive(PhoneChildMode.app(ctx).connected))
            put("days", JsonArray(l.rule.days.map(::JsonPrimitive)))
            put("from", JsonPrimitive(l.rule.from))
            put("to", JsonPrimitive(l.rule.to))
            put("apps", JsonArray(l.rule.apps.sorted().map(::JsonPrimitive)))
            put("today", JsonPrimitive(l.today))
            put("used", JsonPrimitive(l.usedMs / 1000))
            put("left", l.leftMs?.let { JsonPrimitive((it + 999) / 1000) } ?: JsonNull)
            put("over", l.over?.let { JsonPrimitive(it.name.lowercase()) } ?: JsonNull)
            put("free", JsonPrimitive(l.free))
        }
    }

    /** false: telefonda izin kapalı ya da kural geçersiz. */
    fun set(ctx: Context, days: List<Int>, from: Int, to: Int, apps: Set<String>) =
        change(ctx) { it.set(PhoneLimit.Rule(days, from, to, apps)) }

    fun give(ctx: Context, minutes: Int) = change(ctx) { it.give(minutes) }
    fun free(ctx: Context, on: Boolean) = change(ctx) { it.free(on) }
    fun allowed(ctx: Context) = PhoneChildMode.limit(ctx).allowed

    private fun change(ctx: Context, f: (PhoneLimit) -> Boolean) =
        f(PhoneChildMode.limit(ctx)).also { if (it) PhoneChildMode.changed(ctx) }
}
