package com.tunay.mikat

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject

class MikatPrayerWidgetProvider : HomeWidgetProvider() {

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_WIDGET_ROLLOVER) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, MikatPrayerWidgetProvider::class.java)
            )
            if (ids.isNotEmpty()) {
                onUpdate(context, manager, ids)
            }
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val rawPayload = widgetData.getString(PAYLOAD_KEY, null)
        val nowMs = System.currentTimeMillis()
        val parsed = parseNextPrayers(rawPayload, nowMs)

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.mikat_prayer_widget)

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val launchPendingIntent = PendingIntent.getActivity(
                context,
                0,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, launchPendingIntent)

            views.setTextViewText(R.id.widget_city, parsed.city)
            views.setTextViewText(R.id.widget_prayer_name, parsed.prayerName)
            views.setTextViewText(R.id.widget_prayer_time, parsed.prayerTime)

            if (parsed.slots.isNotEmpty()) {
                views.setViewVisibility(R.id.widget_slots_row, View.VISIBLE)
                val labelIds = intArrayOf(
                    R.id.widget_slot1_label,
                    R.id.widget_slot2_label,
                    R.id.widget_slot3_label,
                )
                val timeIds = intArrayOf(
                    R.id.widget_slot1_time,
                    R.id.widget_slot2_time,
                    R.id.widget_slot3_time,
                )
                for (slotIdx in 0 until 3) {
                    val slot = parsed.slots.getOrNull(slotIdx)
                    views.setTextViewText(labelIds[slotIdx], slot?.label ?: "--")
                    views.setTextViewText(timeIds[slotIdx], slot?.time ?: "--:--")
                }
            } else {
                views.setViewVisibility(R.id.widget_slots_row, View.GONE)
            }

            if (parsed.nextEpochMs != null && parsed.nextEpochMs > nowMs) {
                val remainingMs = parsed.nextEpochMs - nowMs
                val baseElapsed = SystemClock.elapsedRealtime() + remainingMs
                views.setViewVisibility(R.id.widget_chronometer, View.VISIBLE)
                views.setChronometer(R.id.widget_chronometer, baseElapsed, "%s", true)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    views.setChronometerCountDown(R.id.widget_chronometer, true)
                }
            } else {
                views.setViewVisibility(R.id.widget_chronometer, View.GONE)
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }

        if (parsed.nextEpochMs != null && parsed.nextEpochMs > nowMs) {
            scheduleNextRollover(context, parsed.nextEpochMs + 1000L)
        }
    }

    private fun scheduleNextRollover(context: Context, triggerAtMs: Long) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
            ?: return
        val intent = Intent(context, MikatPrayerWidgetProvider::class.java).apply {
            action = ACTION_WIDGET_ROLLOVER
        }
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            ROLLOVER_REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val canExact = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            alarmManager.canScheduleExactAlarms()
        } else {
            true
        }

        if (canExact) {
            alarmManager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerAtMs,
                pendingIntent,
            )
        } else {
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerAtMs,
                pendingIntent,
            )
        }
    }

    private fun parseNextPrayers(rawJson: String?, nowMs: Long): WidgetDisplayData {
        if (rawJson.isNullOrBlank()) {
            return WidgetDisplayData(
                city = "Mîkat",
                prayerName = "--",
                prayerTime = "--:--",
                nextEpochMs = null,
                slots = emptyList(),
            )
        }

        return try {
            val root = JSONObject(rawJson)
            val city = root.optString("city", "Mîkat")
            val noLocation = root.optString("noLocationText", "Mîkat")
            val entries = root.optJSONArray("entries") ?: JSONArray()

            val upcoming = mutableListOf<PrayerSlot>()
            var firstEpochMs: Long? = null

            for (i in 0 until entries.length()) {
                val entry = entries.getJSONObject(i)
                val epochMs = entry.optLong("epochMs", 0L)
                if (epochMs > nowMs) {
                    if (firstEpochMs == null) firstEpochMs = epochMs
                    upcoming.add(
                        PrayerSlot(
                            label = entry.optString("label", "--"),
                            time = entry.optString("timeText", "--:--"),
                        )
                    )
                    if (upcoming.size == 3) break
                }
            }

            if (upcoming.isNotEmpty()) {
                WidgetDisplayData(
                    city = city,
                    prayerName = upcoming[0].label,
                    prayerTime = upcoming[0].time,
                    nextEpochMs = firstEpochMs,
                    slots = upcoming,
                )
            } else {
                WidgetDisplayData(
                    city = city,
                    prayerName = noLocation,
                    prayerTime = "--:--",
                    nextEpochMs = null,
                    slots = emptyList(),
                )
            }
        } catch (_: Exception) {
            WidgetDisplayData(
                city = "Mîkat",
                prayerName = "--",
                prayerTime = "--:--",
                nextEpochMs = null,
                slots = emptyList(),
            )
        }
    }

    private data class PrayerSlot(
        val label: String,
        val time: String,
    )

    private data class WidgetDisplayData(
        val city: String,
        val prayerName: String,
        val prayerTime: String,
        val nextEpochMs: Long?,
        val slots: List<PrayerSlot>,
    )

    companion object {
        private const val PAYLOAD_KEY = "mikat_widget_payload"
        private const val ACTION_WIDGET_ROLLOVER = "com.tunay.mikat.ACTION_WIDGET_ROLLOVER"
        private const val ROLLOVER_REQUEST_CODE = 6001
    }
}
