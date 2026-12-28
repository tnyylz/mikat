package com.tunay.mikat

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONObject

class MikatDailyVerseWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val raw = widgetData.getString(VERSE_PAYLOAD_KEY, null)
        val parsed = parseVerse(raw)

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.mikat_daily_verse_widget)

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                1,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.verse_widget_root, pendingIntent)

            views.setTextViewText(R.id.verse_widget_badge, parsed.badge)
            if (parsed.arabic.isNotBlank()) {
                views.setViewVisibility(R.id.verse_widget_arabic, View.VISIBLE)
                views.setTextViewText(R.id.verse_widget_arabic, parsed.arabic)
            } else {
                views.setViewVisibility(R.id.verse_widget_arabic, View.GONE)
            }
            views.setTextViewText(R.id.verse_widget_translation, parsed.translation)
            views.setTextViewText(R.id.verse_widget_surah, parsed.surah)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun parseVerse(raw: String?): VerseData {
        if (raw.isNullOrBlank()) {
            return VerseData(
                badge = "Mîkat",
                arabic = "",
                translation = "Mîkat",
                surah = "",
            )
        }
        return try {
            val root = JSONObject(raw)
            VerseData(
                badge = root.optString("badge", "Mîkat"),
                arabic = root.optString("arabic", ""),
                translation = root.optString("translation", "Mîkat"),
                surah = root.optString("surah", ""),
            )
        } catch (_: Exception) {
            VerseData(
                badge = "Mîkat",
                arabic = "",
                translation = "Mîkat",
                surah = "",
            )
        }
    }

    private data class VerseData(
        val badge: String,
        val arabic: String,
        val translation: String,
        val surah: String,
    )

    companion object {
        private const val VERSE_PAYLOAD_KEY = "mikat_daily_verse_payload"
    }
}
