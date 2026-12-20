package com.galswipe.galswipe.reminders

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

// Alarm fired -> count new photos and notify. Alarms don't survive a reboot,
// an app update or a clock/timezone change, so those just set it again.
class ReminderReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val manager = ReminderManager(context)
        when (intent.action) {
            ReminderManager.ACTION_FIRE -> {
                // the MediaStore query can take a moment on big galleries, keep it off the main thread
                val pending = goAsync()
                Thread {
                    try {
                        manager.onAlarm()
                    } finally {
                        pending.finish()
                    }
                }.start()
            }

            ReminderManager.ACTION_TEST -> {
                val pending = goAsync()
                Thread {
                    try {
                        manager.onTestAlarm()
                    } finally {
                        pending.finish()
                    }
                }.start()
            }

            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            -> if (manager.enabled) manager.reschedule()
        }
    }
}
