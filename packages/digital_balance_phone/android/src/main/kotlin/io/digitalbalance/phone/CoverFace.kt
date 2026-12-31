package io.digitalbalance.phone

import android.content.Context
import java.time.format.DateTimeFormatter

/** Kapatan ekranın neyi gösterdiği: çocuk modu ya da dolan günlük süre. */
internal interface CoverFace {
    val title: Int
    fun note(ctx: Context): String

    /** Açılabilecek uygulamalar. */
    val apps: Set<String>

    /** Parola tuşlarını açan düğme. */
    val exit: Int
    val biometric: Boolean

    /** Parola doğruysa seçilecekler; boşsa [passed] hemen çağrılır. */
    val choices: List<Pair<Int, () -> Unit>>
    fun passed() {}
}

internal class ChildFace(private val mode: ChildMode, private val done: () -> Unit) : CoverFace {
    override val title = R.string.child_title
    override val exit = R.string.child_exit
    override val biometric get() = mode.config.biometric
    override val choices get() = emptyList<Pair<Int, () -> Unit>>()
    override val apps get() = if (mode.leftMs == 0L) emptySet() else mode.config.apps
    override fun passed() = done()

    override fun note(ctx: Context) = when (val ms = mode.leftMs) {
        null -> ctx.localized(R.string.child_hint)
        0L -> ctx.localized(R.string.child_time_up)
        else -> ctx.localized(R.string.child_left, ((ms + 59_999) / 60_000).toInt())
    }
}

internal class LimitFace(private val limit: PhoneLimit, private val done: () -> Unit) : CoverFace {
    override val title
        get() = if (limit.over == PhoneLimit.Reason.HOURS) R.string.limit_hours_title else R.string.limit_title
    override val exit = R.string.limit_parent

    /** Telefonda kayıtlı parmak izi çocuğun olabilir. */
    override val biometric = false
    override val apps get() = limit.rule.apps
    override val choices
        get() = listOf(
            R.string.limit_give_15 to { give(15) },
            R.string.limit_give_60 to { give(60) },
            R.string.limit_free to { limit.free(true); done() },
        )

    private fun give(minutes: Int) {
        limit.give(minutes)
        done()
    }

    /** "09:00", yarından sonraysa "salı 09:00". */
    private fun opens(ctx: Context): String {
        val at = limit.opens ?: return ""
        val far = at.toLocalDate() > limit.date.plusDays(1)
        return at.format(DateTimeFormatter.ofPattern(if (far) "EEEE HH:mm" else "HH:mm", PhoneChildMode.app(ctx).resources(ctx).resources.configuration.locales[0]))
    }

    override fun note(ctx: Context) = if (limit.over == PhoneLimit.Reason.HOURS) {
        ctx.localized(R.string.limit_opens, opens(ctx))
    } else {
        ctx.localized(R.string.limit_tomorrow)
    }
}
