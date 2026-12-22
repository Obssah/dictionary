package com.obssah.harari_dictionary

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlin.math.ceil
import kotlin.math.min

/** Today's word on the home screen. The app hands over a month of words, so this works while the app is closed. */
class WordWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) = ids.forEach { draw(context, manager, it) }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) = draw(context, manager, id)

    companion object {
        private const val WIDE = 220

        fun fill(context: Context, content: String) {
            context.getSharedPreferences("widget", Context.MODE_PRIVATE).edit().putString("content", content).apply()
            val manager = AppWidgetManager.getInstance(context)
            manager.getAppWidgetIds(ComponentName(context, WordWidget::class.java)).forEach { draw(context, manager, it) }
        }

        private fun draw(context: Context, manager: AppWidgetManager, id: Int) {
            val small = views(context, R.layout.widget_small)
            val wide = views(context, R.layout.widget_wide)
            manager.updateAppWidget(
                id,
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    RemoteViews(mapOf(SizeF(100f, 100f) to small, SizeF(WIDE.toFloat(), 100f) to wide))
                } else if (manager.getAppWidgetOptions(id).getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH) >= WIDE) {
                    wide
                } else {
                    small
                },
            )
        }

        /** Today's word, or the last one when the app was not opened for a month. */
        private fun today(context: Context): Pair<JSONObject, JSONObject>? {
            val content = JSONObject(context.getSharedPreferences("widget", Context.MODE_PRIVATE).getString("content", null) ?: return null)
            val days = content.getJSONArray("days")
            if (days.length() == 0) return null
            val now = SimpleDateFormat("yyyy-MM-dd", Locale.ROOT).format(Date())
            val all = List(days.length()) { days.getJSONObject(it) }
            return content to (all.lastOrNull { it.getString("day") <= now } ?: all.first())
        }

        private fun views(context: Context, layout: Int) = RemoteViews(context.packageName, layout).apply {
            setOnClickPendingIntent(R.id.widget, PendingIntent.getActivity(context, 0, Intent(context, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE))
            val (content, word) = today(context) ?: return@apply
            setViewVisibility(R.id.empty, View.GONE)
            setViewVisibility(R.id.word, View.VISIBLE)
            text(R.id.note, content.getString("note"))
            text(R.id.latin, word.getString("latin"))
            text(R.id.meaning, word.getString("meaning"))
            setImageViewBitmap(R.id.ethiopic, picture(context, word.getString("ethiopic")))
            setContentDescription(R.id.ethiopic, word.getString("ethiopic"))
            if (layout == R.layout.widget_wide) text(R.id.review, word.getString("review"))
        }

        private fun RemoteViews.text(id: Int, value: String) {
            setTextViewText(id, value)
            setViewVisibility(id, if (value.isEmpty()) View.GONE else View.VISIBLE)
        }

        /** Drawn with the app's own font, because not every phone shows all Harari letters. The layout gives it its colour. */
        private fun picture(context: Context, word: String): Bitmap {
            val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                typeface = Typeface.createFromAsset(context.assets, "flutter_assets/assets/fonts/NotoSansEthiopic.ttf")
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) fontVariationSettings = "'wght' 700"
                textSize = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, 40f, context.resources.displayMetrics)
                color = Color.WHITE
            }
            // A very long phrase is drawn smaller, to stay within what a widget may hold.
            val widest = 400 * context.resources.displayMetrics.density
            paint.textSize *= min(1f, widest / paint.measureText(word).coerceAtLeast(1f))
            val lines = paint.fontMetrics
            val bitmap = Bitmap.createBitmap(ceil(paint.measureText(word)).toInt().coerceAtLeast(1), ceil(lines.descent - lines.ascent).toInt(), Bitmap.Config.ARGB_8888)
            Canvas(bitmap).drawText(word, 0f, -lines.ascent, paint)
            return bitmap
        }
    }
}
