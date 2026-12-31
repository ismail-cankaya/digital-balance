package io.digitalbalance.phone

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import java.io.File
import java.nio.file.Files
import java.nio.file.StandardCopyOption.ATOMIC_MOVE
import java.nio.file.StandardCopyOption.REPLACE_EXISTING
import java.time.Instant
import java.time.LocalDate
import java.time.LocalDateTime
import java.time.ZoneId
import kotlin.math.abs

/** Telefonun saatleri; Android tarafı okur. */
data class PhoneClock(
    /** Duvar saati. */
    val wall: Long,
    /** Açılıştan beri geçen süre, uyku dahil. */
    val elapsed: Long,
    /** Kaçıncı açılış. */
    val boot: Int,
    val zone: ZoneId,
)

/**
 * Telefonun günlük süresi ve kullanım saatleri (ADR-0010). Kural eşli bilgisayardan gelir. Android'e
 * dokunmaz. Gün gece yarısı değişir; saati ileri almak yeni gün getirmez.
 */
class PhoneLimit(private val file: File) {
    /** Kullanım saati. [days] 1 (pazartesi) – 7; [to] [from]'dan küçükse ertesi gündür. */
    @Serializable
    data class Window(val days: List<Int>, val from: Int, val to: Int) {
        val valid
            get() = days.isNotEmpty() && days.all { it in 1..7 } && from in 0 until DAY && to in 0 until DAY && from != to
    }

    /**
     * Dakika. [days] pazartesiden başlar, 0: o gün sınır yok. Ne [windows] ne [closed] içinde olan günde
     * saat sınırı yoktur, [closed] günler bütün gün kapalıdır.
     */
    @Serializable
    data class Rule(
        val days: List<Int> = List(7) { 0 },
        val windows: List<Window> = emptyList(),
        val closed: Set<Int> = emptySet(),
        val apps: Set<String> = emptySet(),
    ) {
        val valid
            get() = days.size == 7 && days.all { it in 0..DAY } &&
                windows.size <= MAX_WINDOWS && windows.all { it.valid && it.days.none(closed::contains) } &&
                closed.size < 7 && closed.all { it in 1..7 } &&
                apps.size <= MAX_APPS && apps.all { it.length in 1..255 }
        val some get() = windows.isNotEmpty() || closed.isNotEmpty() || days.any { it > 0 }

        /** [day] gününün [minute] dakikasında kullanılabilir. Önceki geceden sarkan saat de geçer. */
        fun open(day: Int, minute: Int): Boolean {
            val before = if (day == 1) 7 else day - 1
            var chosen = day in closed
            for (w in windows) {
                val today = day in w.days
                chosen = chosen || today
                if (w.from < w.to) {
                    if (today && minute in w.from until w.to) return true
                } else if (today && minute >= w.from || before in w.days && minute < w.to) {
                    return true
                }
            }
            return !chosen
        }
    }

    /** 1.7 ve öncesinin kaydı: her gün aynı tek aralık. */
    @Serializable
    private data class Old(val rule: Hours = Hours()) {
        @Serializable
        data class Hours(val from: Int = 0, val to: Int = 0)
    }

    @Serializable
    private data class Saved(
        val allowed: Boolean = false,
        val rule: Rule = Rule(),
        /** Sayılan günün bitişi; 0: daha başlamadı. */
        val end: Long = 0,
        /** Haftanın günü, 1 pazartesi. */
        val day: Int = 1,
        val usedMs: Long = 0,
        /** Verilen süre; önce o harcanır. */
        val giftMs: Long = 0,
        val free: Boolean = false,
        val wall: Long = 0,
        val elapsed: Long = 0,
        val boot: Int = -1,
    )

    enum class Reason { TIME, HOURS }

    private val json = Json { ignoreUnknownKeys = true }
    private var s = runCatching { read(file.readText()) }.getOrDefault(Saved())
    private val front = FrontWindow(false) { it in s.rule.apps }
    private var unsaved = 0L
    private var local = LocalDateTime.MIN
    private val minute get() = local.hour * 60 + local.minute
    private var ticked = false

    private fun read(text: String): Saved {
        val saved = json.decodeFromString<Saved>(text)
        val (from, to) = json.decodeFromString<Old>(text).rule
        return if (from == to) saved else saved.copy(rule = saved.rule.copy(windows = everyDay(from, to)))
    }

    val rule: Rule @Synchronized get() = s.rule

    /** Eşli cihazlar kural koyabilir. */
    val allowed: Boolean @Synchronized get() = s.allowed
    val on: Boolean @Synchronized get() = s.allowed && s.rule.some
    val usedMs: Long @Synchronized get() = s.usedMs
    val free: Boolean @Synchronized get() = s.free

    /** Bugünün sınırı, dakika; 0: yok. */
    val today: Int @Synchronized get() = s.rule.days[s.day - 1]

    /** Süre doldu ya da kullanım saati dışında; değilse null. */
    val over: Reason?
        @Synchronized get() = when {
            !on || s.free || s.giftMs > 0 -> null
            !inHours() -> Reason.HOURS
            today > 0 && s.usedMs >= today * MIN -> Reason.TIME
            else -> null
        }

    /** Kapanmaya kalan süre; bugün kapanmayacaksa null. */
    val leftMs: Long?
        @Synchronized get() {
            if (!on || s.free) return null
            if (!inHours()) return s.giftMs
            val limit = if (today > 0) (today * MIN - s.usedMs).coerceAtLeast(0) else null
            val close = until(1) { !it }?.let { it * MIN }
            return listOfNotNull(limit, close).minOrNull()?.plus(s.giftMs)
        }

    /** Telefonun günü. */
    val date: LocalDate @Synchronized get() = local.toLocalDate()

    /** Kullanım saati dışındaysa yeniden açılacağı an, telefonun saatiyle. */
    val opens: LocalDateTime?
        @Synchronized get() = if (!on || inHours()) null else until(7) { it }?.let { local.withSecond(0).withNano(0).plusMinutes(it.toLong()) }

    /** [local] gününden [days] gün sonrasına kadar, açıklığın [want] olduğu ilk ana kalan dakika. */
    private fun until(days: Int, want: (Boolean) -> Boolean): Int? {
        val edges = (s.rule.windows.flatMap { listOf(it.from, it.to) } + 0).distinct().sorted()
        for (d in 0..days) for (m in edges) {
            val left = d * DAY + m - minute
            if (left > 0 && left <= days * DAY && want(s.rule.open((s.day - 1 + d) % 7 + 1, m))) return left
        }
        return null
    }

    /** Ekran kapatılmalı mı: süre doldu ve önde sayılan bir uygulama var. */
    val covered: Boolean @Synchronized get() = over != null && front.closed

    private fun inHours() = s.rule.open(s.day, minute)

    @Synchronized
    fun allow(on: Boolean) = save(s.copy(allowed = on))

    /** false: izin yok ya da kural geçersiz. */
    @Synchronized
    fun set(r: Rule): Boolean {
        if (!s.allowed || !r.valid) return false
        save(s.copy(rule = r))
        return true
    }

    /** Yalnız bugün için; kullanım saati dışında da açar. */
    @Synchronized
    fun give(minutes: Int): Boolean {
        if (!on || minutes !in 1..DAY) return false
        save(s.copy(giftMs = (s.giftMs + minutes * MIN).coerceAtMost(DAY * MIN)))
        return true
    }

    /** Bugün sınır uygulanmasın. */
    @Synchronized
    fun free(on: Boolean): Boolean {
        if (!this.on) return false
        save(s.copy(free = on))
        return true
    }

    /**
     * Süreyi işletir ve gerekirse güne geçer. [using]: ekran açık ve kilitsiz. Süre yalnız sayılan bir
     * uygulama öndeyken işler.
     */
    @Synchronized
    fun tick(c: PhoneClock, using: Boolean) {
        val same = c.boot == s.boot && c.elapsed >= s.elapsed && s.end > 0
        val gone = c.elapsed - s.elapsed
        // Aynı açılışta saat, geçen süreden ayrılamaz: ayrılmışsa elle değiştirilmiştir.
        val now = if (same && abs(s.wall + gone - c.wall) > DRIFT) s.wall + gone else c.wall
        local = Instant.ofEpochMilli(now).atZone(c.zone).toLocalDateTime()
        val step = if (ticked && same) gone.coerceAtMost(MAX_STEP) else 0
        ticked = true
        var next = s.copy(wall = now, elapsed = c.elapsed, boot = c.boot)
        val fresh = now >= s.end
        if (fresh) {
            next = next.copy(
                end = local.toLocalDate().plusDays(1).atStartOfDay(c.zone).toInstant().toEpochMilli(),
                day = local.dayOfWeek.value, usedMs = 0, giftMs = 0, free = false,
            )
        } else if (on && using && front.closed && over == null) {
            val gift = next.giftMs.coerceAtMost(step)
            next = next.copy(giftMs = next.giftMs - gift, usedMs = next.usedMs + step - gift)
            unsaved += step
        }
        if (fresh || unsaved >= SAVE_EVERY) save(next) else s = next
    }

    @Synchronized
    fun window(pkg: String, cls: String, sys: SystemPackages, leaving: Boolean) = front.window(pkg, cls, sys, leaving)

    @Synchronized
    fun visible(pkgs: Set<String>, sys: SystemPackages, leaving: Boolean) = front.visible(pkgs, sys, leaving)

    private fun save(next: Saved) {
        val tmp = File(file.path + ".tmp")
        tmp.writeText(json.encodeToString(Saved.serializer(), next))
        Files.move(tmp.toPath(), file.toPath(), ATOMIC_MOVE, REPLACE_EXISTING)
        s = next
        unsaved = 0
    }

    companion object {
        const val DAY = 24 * 60
        const val MAX_APPS = 200
        const val MAX_WINDOWS = 60

        /** Aynıysa boş: saat sınırı yok. */
        fun everyDay(from: Int, to: Int) = if (from == to) emptyList() else listOf(Window((1..7).toList(), from, to))
        private const val MIN = 60_000L
        private const val SAVE_EVERY = 15_000L
        private const val MAX_STEP = 5_000L
        private const val DRIFT = 5 * 60_000L
    }
}
