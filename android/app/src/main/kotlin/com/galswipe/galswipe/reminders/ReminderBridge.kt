package com.galswipe.galswipe.reminders

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.os.Build
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// Flutter side: lib/platform/reminder_api.dart
class ReminderBridge(
    private val activity: Activity,
    private val channel: MethodChannel,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "galswipe/reminders"
        private const val REQUEST_NOTIFICATIONS = 4304
    }

    private val manager = ReminderManager(activity)
    private var pendingPermission: MethodChannel.Result? = null

    // set when the app was opened from the reminder notification, Flutter picks it up once
    private var openRoundRequested = false

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "state" -> {
                // a force stop clears all alarms without telling anyone, so set it again on every start
                if (manager.enabled) manager.reschedule()
                result.success(manager.state())
            }

            "configure" -> {
                manager.configure(
                    enabled = call.argument<Boolean>("enabled") ?: false,
                    unit = call.argument<String>("unit") ?: ReminderSchedule.UNIT_DAYS,
                    count = (call.argument<Any>("count") as? Number)?.toInt() ?: 7,
                    hour = (call.argument<Any>("hour") as? Number)?.toInt() ?: 19,
                    minute = (call.argument<Any>("minute") as? Number)?.toInt() ?: 0,
                )
                result.success(manager.state())
            }

            "completeRound" -> {
                val since = (call.argument<Any>("sinceMillis") as? Number)?.toLong()
                    ?: System.currentTimeMillis()
                manager.completeRound(since)
                result.success(manager.state())
            }

            "scheduleTest" -> result.success(manager.scheduleTest())

            "setLanguage" -> {
                manager.setLanguage(call.argument<String>("language") ?: "")
                result.success(null)
            }

            "requestNotificationPermission" -> requestNotificationPermission(result)

            "takeOpenRequest" -> {
                result.success(openRoundRequested)
                openRoundRequested = false
            }

            else -> result.notImplemented()
        }
    }

    // from MainActivity, for the launch intent and onNewIntent
    fun handleIntent(intent: Intent?, appRunning: Boolean) {
        if (intent?.getBooleanExtra(ReminderManager.EXTRA_OPEN_ROUND, false) != true) return
        // reopened from recents keeps the old extras, that isn't a tap on the notification
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        intent.removeExtra(ReminderManager.EXTRA_OPEN_ROUND)
        if (appRunning) {
            channel.invokeMethod("openRound", null)
        } else {
            openRoundRequested = true
        }
    }

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU || manager.notificationsAllowed()) {
            result.success(manager.notificationsAllowed())
            return
        }
        if (pendingPermission != null) {
            result.error("busy", "A permission request is already showing", null)
            return
        }
        pendingPermission = result
        activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQUEST_NOTIFICATIONS)
    }

    fun onRequestPermissionsResult(requestCode: Int) {
        if (requestCode != REQUEST_NOTIFICATIONS) return
        pendingPermission?.success(manager.notificationsAllowed())
        pendingPermission = null
    }

    fun dispose() {
        pendingPermission = null
    }
}
