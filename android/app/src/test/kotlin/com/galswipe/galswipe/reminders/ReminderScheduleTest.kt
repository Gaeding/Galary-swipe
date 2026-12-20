package com.galswipe.galswipe.reminders

import org.junit.Assert.assertEquals
import org.junit.Test
import java.util.Calendar
import java.util.TimeZone

class ReminderScheduleTest {

    private val berlin: TimeZone = TimeZone.getTimeZone("Europe/Berlin")

    private fun at(year: Int, month: Int, day: Int, hour: Int = 0, minute: Int = 0): Long =
        Calendar.getInstance(berlin).apply {
            clear()
            set(year, month - 1, day, hour, minute, 0)
        }.timeInMillis

    private fun next(anchor: Long, unit: String, count: Int, now: Long, hour: Int = 19, minute: Int = 0) =
        ReminderSchedule.nextAt(anchor, unit, count, hour, minute, now, berlin)

    @Test
    fun daysAreAddedToTheAnchorDay() {
        val anchor = at(2026, 12, 20, 11, 10)
        assertEquals(at(2026, 12, 27, 19), next(anchor, ReminderSchedule.UNIT_DAYS, 7, now = anchor))
    }

    @Test
    fun monthsAreCalendarMonths() {
        val anchor = at(2027, 1, 31, 9)
        assertEquals(at(2027, 2, 28, 19), next(anchor, ReminderSchedule.UNIT_MONTHS, 1, now = anchor))
        assertEquals(at(2027, 4, 30, 19), next(anchor, ReminderSchedule.UNIT_MONTHS, 3, now = anchor))
    }

    @Test
    fun keepsTheLocalTimeAcrossDaylightSaving() {
        val anchor = at(2027, 3, 25, 12)
        assertEquals(at(2027, 4, 1, 19), next(anchor, ReminderSchedule.UNIT_DAYS, 7, now = anchor))
    }

    @Test
    fun overdueGoesOutAtTheNextReminderTime() {
        val anchor = at(2026, 12, 1, 10)
        // 19:00 today is still ahead
        assertEquals(at(2026, 12, 20, 19), next(anchor, ReminderSchedule.UNIT_DAYS, 7, now = at(2026, 12, 20, 11)))
        // already past 19:00, so tomorrow
        assertEquals(at(2026, 12, 21, 19), next(anchor, ReminderSchedule.UNIT_DAYS, 7, now = at(2026, 12, 20, 21)))
    }

    @Test
    fun countBelowOneCountsAsOne() {
        val anchor = at(2026, 12, 20, 8)
        assertEquals(at(2026, 12, 21, 19), next(anchor, ReminderSchedule.UNIT_DAYS, 0, now = anchor))
    }
}
