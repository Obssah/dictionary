package com.obssah.harari_dictionary

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** The other side of lib/core/phone.dart. */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "harari/phone").setMethodCallHandler { call, result ->
            when (call.method) {
                "setIcon" -> result.success(setIcon(call.arguments as String))
                "fillWidget" -> {
                    WordWidget.fill(this, call.arguments as String)
                    result.success(null)
                }
                "android" -> result.success(Build.VERSION.SDK_INT)
                "addWidget" -> result.success(addWidget())
                else -> result.notImplemented()
            }
        }
    }

    /** Each icon is another name for this activity in the manifest. Exactly one is on. */
    private fun setIcon(name: String): Boolean {
        if (name !in ICONS) return false
        // The new one first, so that the app never disappears from the phone.
        for (icon in ICONS.sortedByDescending { it == name }) {
            packageManager.setComponentEnabledSetting(
                ComponentName(this, "$packageName.Icon_$icon"),
                if (icon == name) PackageManager.COMPONENT_ENABLED_STATE_ENABLED else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP,
            )
        }
        return true
    }

    private fun addWidget(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val manager = AppWidgetManager.getInstance(this)
        return manager.isRequestPinAppWidgetSupported && manager.requestPinAppWidget(ComponentName(this, WordWidget::class.java), null, null)
    }

    private companion object {
        val ICONS = listOf("teal", "pink", "saffron", "clay", "blue", "night")
    }
}
