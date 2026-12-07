package com.ccextractor.ultimate_alarm_clock

import org.junit.Assert.assertEquals
import org.junit.Test

// Days strings start on Sunday: index 0 = Sunday, 1 = Monday, ... 6 = Saturday.
class GetLatestAlarmTest {
    private val sunday = 0
    private val monday = 1
    private val saturday = 6

    @Test
    fun dailyAlarm_rings_tomorrow() {
        assertEquals(1, getDaysUntilNextAlarm("1111111", monday))
    }

    @Test
    fun todayAndTomorrowSelected_rings_tomorrow() {
        assertEquals(1, getDaysUntilNextAlarm("0110000", monday))
    }

    @Test
    fun onlyTodaySelected_rings_nextWeek() {
        assertEquals(7, getDaysUntilNextAlarm("0100000", monday))
    }

    @Test
    fun laterDayThisWeek_rings_onThatDay() {
        // Wednesday only, today is Monday
        assertEquals(2, getDaysUntilNextAlarm("0001000", monday))
    }

    @Test
    fun wrapsAroundTheWeek() {
        // Sunday only, today is Saturday
        assertEquals(1, getDaysUntilNextAlarm("1000000", saturday))
    }

    @Test
    fun oneTimeAlarm_rings_tomorrow() {
        assertEquals(1, getDaysUntilNextAlarm("0000000", sunday))
    }
}
