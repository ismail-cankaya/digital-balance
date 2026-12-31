package io.digitalbalance.phone

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import java.io.File
import java.time.ZoneId
import java.time.ZonedDateTime
import kotlin.io.path.createTempDirectory

class PhoneLimitTest {
    private val file = File(createTempDirectory().toFile(), "phone-limit.json")
    private val sys = SystemPackages("rc", setOf("ui"), setOf("telefon"))
    private val zone = ZoneId.of("Europe/Istanbul")

    /** 4 Ocak 2027 pazartesi. */
    private var wall = at(4, 10)
    private var elapsed = 1_000_000L
    private var boot = 1

    private fun at(day: Int, hour: Int, minute: Int = 0) =
        ZonedDateTime.of(2027, 1, day, hour, minute, 0, 0, zone).toInstant().toEpochMilli()

    private fun PhoneLimit.tick(using: Boolean = true) = tick(PhoneClock(wall, elapsed, boot, zone), using)

    private fun PhoneLimit.pass(minutes: Int, using: Boolean = true) = repeat(minutes * 12) {
        wall += 5_000
        elapsed += 5_000
        tick(using)
    }

    private fun PhoneLimit.open(pkg: String) = window(pkg, "x", sys, false)

    private fun limit(minutes: Int = 60, from: Int = 0, to: Int = 0) = PhoneLimit(file).apply {
        allow(true)
        assertTrue(set(PhoneLimit.Rule(List(5) { minutes } + listOf(120, 0), PhoneLimit.everyDay(from, to), apps = setOf("okul"))))
        tick()
        open("oyun")
    }

    @Test
    fun `izin verilmeden kural konmaz`() {
        val l = PhoneLimit(file)
        assertFalse(l.set(PhoneLimit.Rule(List(7) { 60 })))
        l.allow(true)
        assertFalse(l.on)
        assertFalse(l.give(15), "sınır yokken süre verilmez")
        assertFalse(l.set(PhoneLimit.Rule(listOf(60))))
        assertFalse(l.set(PhoneLimit.Rule(List(7) { 1441 })))
        assertTrue(l.set(PhoneLimit.Rule(List(7) { 60 })))
        assertTrue(l.on)
        l.allow(false)
        assertFalse(l.on)
    }

    @Test
    fun `süre dolunca kapanır, her zaman açık uygulama ve telefon açıktır`() {
        val l = limit()
        l.pass(59)
        assertNull(l.over)
        assertEquals(60_000L, l.leftMs)
        l.pass(1)
        assertEquals(PhoneLimit.Reason.TIME, l.over)
        assertTrue(l.covered)
        l.open("ui")
        assertTrue(l.covered)
        l.open("okul")
        assertFalse(l.covered)
        l.open("telefon")
        assertFalse(l.covered)
        l.open("oyun")
        assertTrue(l.covered)
        l.pass(5)
        assertEquals(60 * 60_000L, l.usedMs)
        assertEquals(PhoneLimit.Reason.TIME, PhoneLimit(file).apply { tick() }.over, "yeniden başlatmak süre vermez")
    }

    @Test
    fun `ekran kapalıyken ve her zaman açık uygulamada süre işlemez`() {
        val l = limit()
        l.pass(10, using = false)
        l.open("okul")
        l.pass(10)
        l.open("telefon")
        l.pass(10)
        assertEquals(0L, l.usedMs)
        l.open("oyun")
        l.pass(3)
        elapsed += 3_600_000 // uyudu
        wall += 3_600_000
        l.tick()
        assertEquals(3 * 60_000L + 5_000, l.usedMs)
    }

    @Test
    fun `verilen süre önce harcanır, ertesi güne kalmaz`() {
        val l = limit(minutes = 10)
        l.pass(10)
        assertTrue(l.give(15))
        assertNull(l.over)
        assertEquals(15 * 60_000L, l.leftMs)
        l.pass(15)
        assertTrue(l.covered)
        l.free(true)
        assertNull(l.over)
        assertNull(l.leftMs)
        l.give(30)
        wall = at(5, 0, 1)
        elapsed += 14 * 3_600_000L
        l.tick()
        assertFalse(l.free)
        assertEquals(0L, l.usedMs)
        assertEquals(10 * 60_000L, l.leftMs)
    }

    @Test
    fun `kullanım saati dışında kapanır, verilen süre o zaman da açar`() {
        val l = limit(minutes = 0, from = 8 * 60, to = 21 * 60)
        assertEquals(11 * 60 * 60_000L, l.leftMs)
        wall = at(4, 20, 59)
        elapsed += wall - at(4, 10)
        l.tick()
        assertNull(l.over)
        l.pass(1)
        assertEquals(PhoneLimit.Reason.HOURS, l.over)
        l.give(15)
        l.pass(14)
        assertNull(l.over)
        l.pass(1)
        assertEquals(PhoneLimit.Reason.HOURS, l.over)
    }

    @Test
    fun `gece yarısını aşan saatler`() {
        val l = limit(minutes = 0, from = 20 * 60, to = 60)
        assertEquals(PhoneLimit.Reason.HOURS, l.over)
        for ((h, open) in listOf(20 to true, 23 to true, 24 to true, 25 to false)) {
            val next = at(4, 0) + h * 3_600_000L
            elapsed += next - wall
            wall = next
            l.tick()
            assertEquals(open, l.over == null, "$h")
        }
    }

    private fun PhoneLimit.go(day: Int, hour: Int, minute: Int = 0) {
        elapsed += at(day, hour, minute) - wall
        wall = at(day, hour, minute)
        tick()
    }

    private val weekdays = PhoneLimit.Window(listOf(1, 2, 3, 4), 9 * 60, 20 * 60)
    private val friday = PhoneLimit.Window(listOf(5), 20 * 60, 60)
    private val week = PhoneLimit.Rule(windows = listOf(weekdays, friday), closed = setOf(6))

    @Test
    fun `günlerin saatleri ayrıdır, kapalı gün açılmaz`() {
        val l = limit(minutes = 0).apply { set(week) }
        assertEquals(10 * 60 * 60_000L, l.leftMs)
        l.go(7, 21) // perşembe
        assertEquals(PhoneLimit.Reason.HOURS, l.over)
        assertEquals("2027-01-08T20:00", l.opens.toString())
        l.go(8, 23) // cuma, cumartesi 01:00'e sarkar
        assertNull(l.opens)
        assertEquals(2 * 60 * 60_000L, l.leftMs)
        l.go(9, 0, 59)
        assertNull(l.over)
        l.go(9, 1)
        assertEquals(PhoneLimit.Reason.HOURS, l.over)
        assertEquals("2027-01-10T00:00", l.opens.toString())
        l.give(15)
        assertNull(l.over)
        l.go(10, 8) // pazar serbest
        assertNull(l.over)
        assertEquals(16 * 60 * 60_000L, l.leftMs, "pazartesi gece kapanır")
        assertEquals(week, PhoneLimit(file).rule)
    }

    @Test
    fun `eski kaydın saati bütün günlere geçer`() {
        file.writeText("""{"allowed":true,"rule":{"days":[60,60,60,60,60,0,0],"from":480,"to":1260,"apps":["okul"]},"usedMs":5000}""")
        val l = PhoneLimit(file)
        assertEquals(PhoneLimit.Rule(listOf(60, 60, 60, 60, 60, 0, 0), PhoneLimit.everyDay(480, 1260), apps = setOf("okul")), l.rule)
        assertEquals(5000L, l.usedMs)
        l.give(1) // kaydeder
        assertEquals(l.rule, PhoneLimit(file).rule)
    }

    private fun ask(text: String, now: PhoneLimit.Rule = PhoneLimit.Rule()) = ruleOf(Json.parseToJsonElement(text).jsonObject, now)

    @Test
    fun `istek çözülür, eski uygulamanın isteği günlerin saatini silmez`() {
        val days = """"days":[0,0,0,0,0,0,0],"apps":[]"""
        assertEquals(
            PhoneLimit.Rule(windows = listOf(weekdays), closed = setOf(6, 7)),
            ask("""{$days,"windows":[{"days":[1,2,3,4],"from":"09:00","to":"20:00"}],"closed":[7,6]}"""),
        )
        assertEquals(week, ask("""{$days,"from":0,"to":0}""", week))
        assertEquals(480 to 1260, oldHours(ask("""{$days,"from":480,"to":1260}""", week)!!))
        assertEquals(PhoneLimit.Rule(), ask("""{$days,"from":0,"to":0}""", PhoneLimit.Rule(windows = PhoneLimit.everyDay(480, 1260))))
        for (bad in listOf("{}", """{$days}""", """{$days,"windows":[{"days":["x"],"from":"09:00","to":"20:00"}]}""", """{"days":[],"apps":[1],"windows":[]}""", """{$days,"windows":[{"days":[1],"from":"9","to":"20:00"}]}""")) {
            assertNull(ask(bad), bad)
        }
        for (bad in listOf(
            week.copy(closed = (1..7).toSet()), week.copy(closed = setOf(1)), week.copy(closed = setOf(8)),
            week.copy(windows = List(61) { friday }), week.copy(windows = listOf(friday.copy(days = emptyList()))),
        )) {
            assertFalse(bad.valid)
        }
    }

    @Test
    fun `günler kendi süresini kullanır`() {
        val l = limit()
        for ((day, minutes) in listOf(8 to 60, 9 to 120, 10 to 0, 11 to 60)) {
            elapsed += at(day, 9) - wall
            wall = at(day, 9)
            l.tick()
            assertEquals(minutes, l.today)
        }
        assertNull(limit(minutes = 0).leftMs)
    }

    @Test
    fun `saati ileri ya da geri almak süre vermez`() {
        val l = limit(minutes = 10)
        l.pass(10)
        wall = at(5, 10)
        l.tick()
        assertEquals(PhoneLimit.Reason.TIME, l.over)
        l.pass(1)
        assertEquals(PhoneLimit.Reason.TIME, l.over)
        wall = at(2, 10)
        l.tick()
        assertEquals(PhoneLimit.Reason.TIME, l.over)
        // Yeniden açılınca saate yine güvenilir.
        wall = at(5, 10)
        boot = 2
        elapsed = 5_000
        l.tick()
        assertNull(l.over)
    }

    @Test
    fun `bozuk dosya kapalı başlar`() {
        file.writeText("bozuk")
        assertFalse(PhoneLimit(file).on)
    }
}
