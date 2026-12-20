package com.galswipe.galswipe.reminders

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.Configuration
import android.content.pm.PackageManager
import android.os.Build
import android.provider.MediaStore
import android.util.Log
import com.galswipe.galswipe.MainActivity
import com.galswipe.galswipe.R
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import android.text.format.DateFormat
import java.text.NumberFormat
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

// Settings, alarm and notification for the "review your new photos" reminder.
// Lives outside the activity because the alarm and boot receivers need it too.
// The settings are only stored here (SharedPreferences), Flutter reads them through ReminderBridge.
class ReminderManager(context: Context) {

    companion object {
        const val ACTION_FIRE = "com.galswipe.galswipe.REMINDER_FIRE"
        const val ACTION_TEST = "com.galswipe.galswipe.REMINDER_TEST"
        const val EXTRA_OPEN_ROUND = "galswipe.openReminderRound"

        private const val TAG = "GalSwipeReminder"
        private const val PREFS = "galswipe_reminders"
        private const val CHANNEL_ID = "review_reminders"
        private const val NOTIFICATION_ID = 4301
        private const val REQUEST_ALARM = 4302
        private const val REQUEST_OPEN = 4303
        private const val REQUEST_TEST = 4305
        private const val TEST_DELAY_MILLIS = 60_000L

        private const val KEY_ENABLED = "enabled"
        private const val KEY_UNIT = "unit"
        private const val KEY_COUNT = "count"
        private const val KEY_HOUR = "hour"
        private const val KEY_MINUTE = "minute"
        private const val KEY_SINCE = "sinceMillis"
        private const val KEY_LAST_FIRED = "lastFiredMillis"
        private const val KEY_NEXT = "nextAtMillis"
        private const val KEY_LANGUAGE = "language"

        // must match ReviewStore._keptFileName in lib/data/review_store.dart
        private const val KEPT_FILE = "kept_ids.bin"
    }

    private val app = context.applicationContext
    private val prefs: SharedPreferences = app.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    val enabled get() = prefs.getBoolean(KEY_ENABLED, false)

    fun state(): Map<String, Any?> = mapOf(
        "enabled" to enabled,
        "unit" to prefs.getString(KEY_UNIT, ReminderSchedule.UNIT_DAYS),
        "count" to prefs.getInt(KEY_COUNT, 7),
        "hour" to prefs.getInt(KEY_HOUR, 19),
        "minute" to prefs.getInt(KEY_MINUTE, 0),
        "sinceMillis" to prefs.getLong(KEY_SINCE, 0L),
        "nextAtMillis" to if (enabled) prefs.getLong(KEY_NEXT, 0L) else 0L,
        "notificationsAllowed" to notificationsAllowed(),
    )

    // The app's language ("de", "en"), so the notification matches the app even when
    // it differs from the phone's language. Empty = phone language.
    fun setLanguage(language: String) {
        prefs.edit().putString(KEY_LANGUAGE, language).apply()
    }

    private fun localized(): Context {
        val language = prefs.getString(KEY_LANGUAGE, null)
        if (language.isNullOrEmpty()) return app
        val config = Configuration(app.resources.configuration)
        config.setLocale(Locale.forLanguageTag(language))
        return app.createConfigurationContext(config)
    }

    // The first time reminders get switched on, the round starts counting from now.
    fun configure(enabled: Boolean, unit: String, count: Int, hour: Int, minute: Int) {
        val edit = prefs.edit()
            .putBoolean(KEY_ENABLED, enabled)
            .putString(KEY_UNIT, if (unit == ReminderSchedule.UNIT_MONTHS) unit else ReminderSchedule.UNIT_DAYS)
            .putInt(KEY_COUNT, count.coerceIn(1, 365))
            .putInt(KEY_HOUR, hour.coerceIn(0, 23))
            .putInt(KEY_MINUTE, minute.coerceIn(0, 59))
        if (prefs.getLong(KEY_SINCE, 0L) == 0L) edit.putLong(KEY_SINCE, System.currentTimeMillis())
        edit.apply()
        reschedule()
    }

    // A reminder round was finished: photos added after [sinceMillis] belong to the next one.
    fun completeRound(sinceMillis: Long) {
        prefs.edit().putLong(KEY_SINCE, sinceMillis).apply()
        cancelNotification()
        reschedule()
    }

    fun reschedule() {
        val alarms = app.getSystemService(AlarmManager::class.java) ?: return
        val pending = alarmIntent()
        if (!enabled) {
            alarms.cancel(pending)
            prefs.edit().remove(KEY_NEXT).apply()
            return
        }
        val anchor = maxOf(prefs.getLong(KEY_SINCE, 0L), prefs.getLong(KEY_LAST_FIRED, 0L))
            .takeIf { it > 0L } ?: System.currentTimeMillis()
        val next = ReminderSchedule.nextAt(
            anchorMillis = anchor,
            unit = prefs.getString(KEY_UNIT, ReminderSchedule.UNIT_DAYS) ?: ReminderSchedule.UNIT_DAYS,
            count = prefs.getInt(KEY_COUNT, 7),
            hour = prefs.getInt(KEY_HOUR, 19),
            minute = prefs.getInt(KEY_MINUTE, 0),
            nowMillis = System.currentTimeMillis(),
        )
        prefs.edit().putLong(KEY_NEXT, next).apply()
        // Inexact is fine for a weekly/monthly reminder and needs no exact-alarm permission.
        // allowWhileIdle so Doze doesn't hold it back for days.
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, pending)
    }

    // Called from the alarm, on a background thread.
    fun onAlarm() {
        if (!enabled) return
        val now = System.currentTimeMillis()
        prefs.edit().putLong(KEY_LAST_FIRED, now).apply()
        try {
            val since = prefs.getLong(KEY_SINCE, now)
            val count = countNewPhotos(since)
            if (count != 0) showNotification(count, since)
        } catch (e: Exception) {
            Log.w(TAG, "reminder failed", e)
        } finally {
            reschedule()
        }
    }

    // For trying it out: same alarm path as the real reminder, but in a minute, always shows
    // the notification and leaves the schedule alone. The app can be closed meanwhile.
    fun scheduleTest(): Long {
        val at = System.currentTimeMillis() + TEST_DELAY_MILLIS
        val pending = PendingIntent.getBroadcast(
            app,
            REQUEST_TEST,
            Intent(app, ReminderReceiver::class.java).setAction(ACTION_TEST),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        app.getSystemService(AlarmManager::class.java)
            ?.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
        return at
    }

    // Called from the test alarm, on a background thread.
    fun onTestAlarm() {
        try {
            val since = prefs.getLong(KEY_SINCE, 0L).takeIf { it > 0L } ?: System.currentTimeMillis()
            showNotification(countNewPhotos(since), since, test = true)
        } catch (e: Exception) {
            Log.w(TAG, "test reminder failed", e)
        }
    }

    /**
     * Photos added since [sinceMillis] that haven't been kept yet. Same rule as the
     * "new photos" round in Flutter (CleaningMode.newSince). -1 = can't read the gallery.
     */
    fun countNewPhotos(sinceMillis: Long): Int {
        if (!canReadImages()) return -1
        val kept = readKeptIds()
        val cursor = app.contentResolver.query(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            arrayOf(MediaStore.Images.Media._ID),
            "${MediaStore.Images.Media.DATE_ADDED} >= ?",
            arrayOf((sinceMillis / 1000).toString()),
            null,
        ) ?: return -1
        cursor.use { c ->
            var count = 0
            while (c.moveToNext()) {
                if (!kept.contains(c.getLong(0))) count++
            }
            return count
        }
    }

    fun notificationsAllowed(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            app.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        return app.getSystemService(NotificationManager::class.java)?.areNotificationsEnabled() ?: false
    }

    private fun canReadImages(): Boolean {
        val permissions = when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE -> listOf(
                Manifest.permission.READ_MEDIA_IMAGES,
                Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED,
            )
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> listOf(Manifest.permission.READ_MEDIA_IMAGES)
            else -> listOf(Manifest.permission.READ_EXTERNAL_STORAGE)
        }
        return permissions.any { app.checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }
    }

    // ReviewStore writes the kept ids as raw int64s in the platform's byte order
    private fun readKeptIds(): Set<Long> {
        val file = File(app.filesDir, KEPT_FILE)
        if (!file.exists()) return emptySet()
        return try {
            val buffer = ByteBuffer.wrap(file.readBytes()).order(ByteOrder.nativeOrder())
            val ids = HashSet<Long>(buffer.remaining() / 8)
            while (buffer.remaining() >= 8) ids.add(buffer.getLong())
            ids
        } catch (e: Exception) {
            Log.w(TAG, "could not read kept ids", e)
            emptySet()
        }
    }

    private fun showNotification(count: Int, sinceMillis: Long, test: Boolean = false) {
        if (!notificationsAllowed()) return
        val manager = app.getSystemService(NotificationManager::class.java) ?: return
        val res = localized().resources
        val locale = res.configuration.locales[0]
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                res.getString(R.string.reminder_channel_name),
                NotificationManager.IMPORTANCE_DEFAULT,
            ).apply {
                description = res.getString(R.string.reminder_channel_description)
            }
        )

        // "13. Dezember" / "December 13"
        val day = SimpleDateFormat(DateFormat.getBestDateTimePattern(locale, "dMMMM"), locale)
            .format(Date(sinceMillis))
        val title = when (count) {
            -1 -> res.getString(R.string.reminder_title_generic)
            else -> res.getQuantityString(
                R.plurals.reminder_title_new_photos,
                count,
                NumberFormat.getIntegerInstance(locale).format(count),
                day,
            )
        }.let { if (test) res.getString(R.string.reminder_title_test, it) else it }
        val open = Intent(app, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            .putExtra(EXTRA_OPEN_ROUND, true)
        val contentIntent = PendingIntent.getActivity(
            app,
            REQUEST_OPEN,
            open,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val notification = Notification.Builder(app, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(res.getString(R.string.reminder_text))
            .setContentIntent(contentIntent)
            .setAutoCancel(true)
            .setCategory(Notification.CATEGORY_REMINDER)
            .build()
        manager.notify(NOTIFICATION_ID, notification)
    }

    private fun cancelNotification() {
        app.getSystemService(NotificationManager::class.java)?.cancel(NOTIFICATION_ID)
    }

    private fun alarmIntent(): PendingIntent = PendingIntent.getBroadcast(
        app,
        REQUEST_ALARM,
        Intent(app, ReminderReceiver::class.java).setAction(ACTION_FIRE),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
}
