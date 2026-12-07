package com.example.nur_pusulasi

import android.content.Context
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

class MainActivity : FlutterActivity() {
    companion object {
        const val EK_HEDEF = "widget_hedef"
    }

    private var kanal: MethodChannel? = null

    /// Soguk acilista widget'tan gelen hedef; Flutter hazir olunca alinir.
    private var bekleyenHedef: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        bekleyenHedef = intent?.getStringExtra(EK_HEDEF)
        intent?.removeExtra(EK_HEDEF)
        super.onCreate(savedInstanceState)
    }

    /// Uygulama acikken widget'a dokunulursa hedef dogrudan Flutter'a iletilir.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val hedef = intent.getStringExtra(EK_HEDEF) ?: return
        intent.removeExtra(EK_HEDEF)
        val k = kanal
        if (k == null) bekleyenHedef = hedef else k.invokeMethod("hedef", hedef)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        kanal = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "nur_pusulasi/widgets"
        )
        kanal?.setMethodCallHandler { call, result ->
            when (call.method) {
                "hedefAl" -> {
                    result.success(bekleyenHedef)
                    bekleyenHedef = null
                }

                "sync" -> {
                    try {
                        val args = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
                        val prefs = getSharedPreferences(
                            "nur_pusulasi_widgets",
                            Context.MODE_PRIVATE
                        )

                        val times = args["prayerTimes"] as? Map<*, *> ?: emptyMap<Any, Any>()
                        val timesJson = JSONObject()
                        times.forEach { (key, value) ->
                            if (key is String && value is Number) {
                                timesJson.put(key, value.toLong())
                            }
                        }

                        prefs.edit()
                            .putString("city", args["city"]?.toString() ?: "İstanbul")
                            .putString("prayer_times_json", timesJson.toString())
                            .putString("gunluk_json", args["gunluk"]?.toString() ?: "{}")
                            .apply()

                        NurWidgetRefresh.all(this)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("WIDGET_SYNC_ERROR", e.message, null)
                    }
                }

                "setBackground" -> {
                    try {
                        val args = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
                        val path = args["path"]?.toString() ?: ""
                        val prefs = getSharedPreferences(
                            "nur_pusulasi_widgets",
                            Context.MODE_PRIVATE
                        )
                        prefs.edit().putString("widget_background_path", path).apply()
                        NurWidgetRefresh.all(this)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("WIDGET_BACKGROUND_ERROR", e.message, null)
                    }
                }

                "refresh" -> {
                    NurWidgetRefresh.all(this)
                    result.success(true)
                }

                else -> result.notImplemented()
            }
        }
    }
}
