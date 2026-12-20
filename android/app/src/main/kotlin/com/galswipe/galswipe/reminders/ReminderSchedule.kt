package com.galswipe.galswipe.reminders

import java.util.Calendar
import java.util.TimeZone

// Pure date maths for the review reminder, no Android types so it can be unit tested.
object ReminderSchedule {

    const val UNIT_DAYS = "days"
    const val UNIT_MONTHS = "months"

    /**
     * Next reminder after [anchorMillis] (the last finished round or the last reminder,
     * whichever is later): anchor day + interval, at [hour]:[minute] local time.
     * Months are calendar months, so Jan 31 + 1 month = Feb 28/29.
     * If that moment has already passed (phone was off, settings changed) the
     * reminder goes out at the next [hour]:[minute] instead of being skipped.
     */
    fun nextAt(
        anchorMillis: Long,
        unit: String,
        count: Int,
        hour: Int,
        minute: Int,
        nowMillis: Long,
        timeZone: TimeZone = TimeZone.getDefault(),
    ): Long {
        val step = count.coerceAtLeast(1)
        val due = Calendar.getInstance(timeZone).apply {
            timeInMillis = anchorMillis
            if (unit == UNIT_MONTHS) add(Calendar.MONTH, step) else add(Calendar.DAY_OF_MONTH, step)
            atTime(hour, minute)
        }
        if (due.timeInMillis > nowMillis) return due.timeInMillis

        val soon = Calendar.getInstance(timeZone).apply {
            timeInMillis = nowMillis
            atTime(hour, minute)
            if (timeInMillis <= nowMillis) add(Calendar.DAY_OF_MONTH, 1)
        }
        return soon.timeInMillis
    }

    private fun Calendar.atTime(hour: Int, minute: Int) {
        set(Calendar.HOUR_OF_DAY, hour.coerceIn(0, 23))
        set(Calendar.MINUTE, minute.coerceIn(0, 59))
        set(Calendar.SECOND, 0)
        set(Calendar.MILLISECOND, 0)
    }
}
