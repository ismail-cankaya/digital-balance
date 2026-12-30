package io.digitalbalance.phone

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import java.io.File
import java.nio.file.Files
import java.nio.file.StandardCopyOption.ATOMIC_MOVE
import java.nio.file.StandardCopyOption.REPLACE_EXISTING
import java.time.Instant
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
    /** Dakika. [days] pazartesiden başlar, 0: o gün sınır yok. [from] ile [to] aynıysa saat sınırı yok. */
    @Serializable
    data class Rule(val days: List<Int> = List(7) { 0 }, val from: Int = 0, val to: Int = 0, val apps: Set<String> = emptySet()) {
        val valid
            get() = days.size == 7 && days.all { it in 0..DAY } && from in 0 until DAY && to in 0 until DAY &&
                apps.size <= MAX_APPS && apps.all { it.length in 1..255 }
        val some get() = from != to || days.any { it > 0 }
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
    private var s = runCatching { json.decodeFromString<Saved>(file.readText()) }.getOrDefault(Saved())
    private val front = FrontWindow(false) { it in s.rule.apps }
    private var unsaved = 0L
    private var minute = 0
    private var ticked = false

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
            val close = if (s.rule.from == s.rule.to) null else Math.floorMod(s.rule.to - minute, DAY) * MIN
            return listOfNotNull(limit, close).minOrNull()?.plus(s.giftMs)
        }

    /** Ekran kapatılmalı mı: süre doldu ve önde sayılan bir uygulama var. */
    val covered: Boolean @Synchronized get() = over != null && front.closed

    private fun inHours(): Boolean {
        val (from, to) = s.rule.from to s.rule.to
        return if (from <= to) from == to || minute in from until to else minute >= from || minute < to
    }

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
        val local = Instant.ofEpochMilli(now).atZone(c.zone)
        minute = local.hour * 60 + local.minute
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
        private const val MIN = 60_000L
        private const val SAVE_EVERY = 15_000L
        private const val MAX_STEP = 5_000L
        private const val DRIFT = 5 * 60_000L
    }
}
