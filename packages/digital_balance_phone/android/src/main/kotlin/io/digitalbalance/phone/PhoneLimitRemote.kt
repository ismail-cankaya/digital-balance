package io.digitalbalance.phone

import android.content.Context
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import java.time.LocalTime
import java.time.format.DateTimeFormatter
import java.util.Locale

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
            val (from, to) = oldHours(l.rule)
            put("from", JsonPrimitive(from))
            put("to", JsonPrimitive(to))
            put("windows", JsonArray(l.rule.windows.map(::windowJson)))
            put("closed", JsonArray(l.rule.closed.sorted().map(::JsonPrimitive)))
            put("date", JsonPrimitive(l.date.toString()))
            l.opens?.let { put("opens", JsonPrimitive(it.format(DateTimeFormatter.ISO_LOCAL_DATE_TIME))) }
            put("apps", JsonArray(l.rule.apps.sorted().map(::JsonPrimitive)))
            put("today", JsonPrimitive(l.today))
            put("used", JsonPrimitive(l.usedMs / 1000))
            put("left", l.leftMs?.let { JsonPrimitive((it + 999) / 1000) } ?: JsonNull)
            put("over", l.over?.let { JsonPrimitive(it.name.lowercase()) } ?: JsonNull)
            put("free", JsonPrimitive(l.free))
        }
    }

    /** `balance.phone.set`'in parametreleri. false: telefonda izin kapalı ya da kural geçersiz. */
    fun set(ctx: Context, params: JsonObject) = change(ctx) { l -> ruleOf(params, l.rule)?.let(l::set) ?: false }

    fun give(ctx: Context, minutes: Int) = change(ctx) { it.give(minutes) }
    fun free(ctx: Context, on: Boolean) = change(ctx) { it.free(on) }
    fun allowed(ctx: Context) = PhoneChildMode.limit(ctx).allowed

    private fun change(ctx: Context, f: (PhoneLimit) -> Boolean) =
        f(PhoneChildMode.limit(ctx)).also { if (it) PhoneChildMode.changed(ctx) }
}

/** 1.7'nin tek aralığı; günler ayrıysa 0–0. */
internal fun oldHours(r: PhoneLimit.Rule): Pair<Int, Int> =
    r.windows.singleOrNull()?.takeIf { it.days.toSet().size == 7 }?.let { it.from to it.to } ?: (0 to 0)

private fun clock(m: Int) = "%02d:%02d".format(Locale.ROOT, m / 60, m % 60)

private fun windowJson(w: PhoneLimit.Window) = buildJsonObject {
    put("days", JsonArray(w.days.map(::JsonPrimitive)))
    put("from", JsonPrimitive(clock(w.from)))
    put("to", JsonPrimitive(clock(w.to)))
}

/**
 * İstekteki kural; bozuksa null. `windows` yoksa istek 1.7'nin uygulamasındandır: `from` ile `to` ona
 * gösterilenle aynıysa [now] saatleri kalır.
 */
internal fun ruleOf(p: JsonObject, now: PhoneLimit.Rule): PhoneLimit.Rule? = runCatching {
    fun ints(e: JsonElement?) = e!!.jsonArray.map { it.jsonPrimitive.int }
    val rule = PhoneLimit.Rule(ints(p["days"]), apps = p["apps"]!!.jsonArray.map { a ->
        a.jsonPrimitive.also { require(it.isString) }.content
    }.toSet())
    val list = p["windows"]
    if (list == null) {
        val hours = p["from"]!!.jsonPrimitive.int to p["to"]!!.jsonPrimitive.int
        if (hours == oldHours(now)) {
            rule.copy(windows = now.windows, closed = now.closed)
        } else {
            rule.copy(windows = PhoneLimit.everyDay(hours.first, hours.second))
        }
    } else {
        fun minute(e: JsonElement?) = LocalTime.parse(e!!.jsonPrimitive.content).let { it.hour * 60 + it.minute }
        rule.copy(
            windows = list.jsonArray.map { w ->
                w.jsonObject.let { PhoneLimit.Window(ints(it["days"]), minute(it["from"]), minute(it["to"])) }
            },
            closed = p["closed"]?.let(::ints).orEmpty().toSet(),
        )
    }
}.getOrNull()
