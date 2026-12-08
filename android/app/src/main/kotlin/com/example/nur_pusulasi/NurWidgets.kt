package com.example.nur_pusulasi

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

private const val WIDGET_PREFS = "nur_pusulasi_widgets"
private const val FLUTTER_PREFS = "FlutterSharedPreferences"

object NurWidgetRefresh {
    fun all(context: Context) {
        update(context, PrayerTimesWidgetProvider::class.java, PrayerTimesWidgetProvider.Companion::update)
        update(context, DhikrWidgetProvider::class.java, DhikrWidgetProvider.Companion::update)
        GunlukTur.values().forEach { tur ->
            update(context, tur.provider) { c, m, ids -> GunlukWidget.update(c, m, ids, tur) }
        }
    }

    private fun update(
        context: Context,
        cls: Class<*>,
        ciz: (Context, AppWidgetManager, IntArray) -> Unit
    ) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(ComponentName(context, cls))
        if (ids.isNotEmpty()) ciz(context, manager, ids)
    }
}

class PrayerTimesWidgetProvider : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action == ACTION_VAKIT_YENILE) {
            NurWidgetRefresh.all(context)
            return
        }
        super.onReceive(context, intent)
    }

    override fun onUpdate(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray
    ) = update(context, manager, ids)

    companion object {
        const val ACTION_VAKIT_YENILE = "com.example.nur_pusulasi.ACTION_VAKIT_YENILE"

        /// Siradaki vakit girdiginde widget'i yeniler (izin gerektirmeyen alarm).
        private fun scheduleRefresh(context: Context, atMillis: Long) {
            val alarm = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            val intent = Intent(context, PrayerTimesWidgetProvider::class.java).apply {
                action = ACTION_VAKIT_YENILE
            }
            val pending = PendingIntent.getBroadcast(
                context,
                104,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarm.setAndAllowWhileIdle(AlarmManager.RTC, atMillis, pending)
                } else {
                    alarm.set(AlarmManager.RTC, atMillis, pending)
                }
            } catch (_: Exception) {
            }
        }

        fun update(context: Context, manager: AppWidgetManager, ids: IntArray) {
            val prefs = context.getSharedPreferences(WIDGET_PREFS, Context.MODE_PRIVATE)
            val city = prefs.getString("city", "Şehir seçilmedi") ?: "Şehir seçilmedi"
            val json = prefs.getString("prayer_times_json", "{}") ?: "{}"
            val times = JSONObject(json)
            val now = System.currentTimeMillis()

            val names = listOf("İmsak", "Güneş", "Öğle", "İkindi", "Akşam", "Yatsı")
            val keys = listOf("Imsak", "Gunes", "Ogle", "Ikindi", "Aksam", "Yatsi")

            var nextName = "Vakit bilgisi bekleniyor"
            var nextMillis = 0L
            // Gosterilecek gunun vakitleri: sonraki vakit yarinsa yarinin listesi
            var dayPrefix = ""

            for (prefix in listOf("", "yarin_")) {
                for (i in keys.indices) {
                    val millis = times.optLong(prefix + keys[i], 0L)
                    if (millis > now) {
                        nextName = names[i]
                        nextMillis = millis
                        dayPrefix = prefix
                        break
                    }
                }
                if (nextMillis > 0L) break
            }

            // Uygulama gunlerce acilmadiysa son bilinen Imsak'tan ileri say.
            if (nextMillis == 0L) {
                val imsakMillis = times.optLong("yarin_Imsak", times.optLong("Imsak", 0L))
                if (imsakMillis > 0L) {
                    var nextImsak = imsakMillis
                    while (nextImsak <= now) {
                        nextImsak += 24L * 60L * 60L * 1000L
                    }
                    nextName = names[0]
                    nextMillis = nextImsak
                }
            }

            val remaining = if (nextMillis > 0L) {
                val totalMinutes = ((nextMillis - now) / 60000L).coerceAtLeast(0L)
                val hours = totalMinutes / 60L
                val minutes = totalMinutes % 60L
                "%02d saat %02d dk kaldı".format(Locale("tr", "TR"), hours, minutes)
            } else {
                "Vakitleri yenilemek için uygulamayı açın"
            }

            // Vakit girdiginde widget kendini yenilesin (siradaki vakit degissin).
            if (nextMillis > 0L) scheduleRefresh(context, nextMillis + 1000L)

            val timeLine = keys.indices.joinToString("   ") { i ->
                val millis = times.optLong(dayPrefix + keys[i], 0L)
                val clock = if (millis > 0L) {
                    SimpleDateFormat("HH:mm", Locale("tr", "TR")).format(Date(millis))
                } else {
                    "--:--"
                }
                "${names[i]} $clock"
            }

            ids.forEach { id ->
                val views = RemoteViews(context.packageName, R.layout.widget_prayer)
                val backgroundPath = prefs.getString("widget_background_path", null)
                if (!backgroundPath.isNullOrBlank()) {
                    try {
                        val bounds = BitmapFactory.Options().apply {
                            inJustDecodeBounds = true
                        }
                        BitmapFactory.decodeFile(backgroundPath, bounds)
                        val options = BitmapFactory.Options()
                        var sample = 1
                        while (bounds.outWidth / sample > 900 ||
                            bounds.outHeight / sample > 900) {
                            sample *= 2
                        }
                        options.inSampleSize = sample
                        val bitmap = BitmapFactory.decodeFile(backgroundPath, options)
                        if (bitmap != null) {
                            views.setImageViewBitmap(R.id.widget_background, bitmap)
                        }
                    } catch (_: Exception) {
                    }
                }
                views.setTextViewText(R.id.widget_city, city)
                views.setTextViewText(R.id.widget_next_name, nextName)
                views.setTextViewText(R.id.widget_countdown, remaining)
                if (nextMillis > now && Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    val base = SystemClock.elapsedRealtime() + (nextMillis - now)
                    views.setChronometer(R.id.widget_countdown_live, base, "%s kaldı", true)
                    views.setChronometerCountDown(R.id.widget_countdown_live, true)
                    views.setViewVisibility(R.id.widget_countdown_live, View.VISIBLE)
                    views.setViewVisibility(R.id.widget_countdown, View.GONE)
                } else {
                    views.setViewVisibility(R.id.widget_countdown_live, View.GONE)
                    views.setViewVisibility(R.id.widget_countdown, View.VISIBLE)
                }
                val prayerViewIds = listOf(
                    R.id.widget_time_imsak,
                    R.id.widget_time_gunes,
                    R.id.widget_time_ogle,
                    R.id.widget_time_ikindi,
                    R.id.widget_time_aksam,
                    R.id.widget_time_yatsi
                )

                val chipIds = listOf(
                    R.id.widget_chip_imsak, R.id.widget_chip_gunes, R.id.widget_chip_ogle,
                    R.id.widget_chip_ikindi, R.id.widget_chip_aksam, R.id.widget_chip_yatsi
                )
                val labelIds = listOf(
                    R.id.widget_label_imsak, R.id.widget_label_gunes, R.id.widget_label_ogle,
                    R.id.widget_label_ikindi, R.id.widget_label_aksam, R.id.widget_label_yatsi
                )

                prayerViewIds.forEachIndexed { index, viewId ->
                    // Siradaki vakit kirmizi kutuda vurgulanir
                    val secili = nextMillis > 0L && names[index] == nextName
                    views.setInt(
                        chipIds[index], "setBackgroundResource",
                        if (secili) R.drawable.widget_chip_active else R.drawable.widget_chip
                    )
                    val beyaz = 0xFFFFFFFF.toInt()
                    views.setTextColor(labelIds[index], if (secili) beyaz else 0xFF5C7AA6.toInt())
                    views.setTextColor(viewId, if (secili) beyaz else 0xFF0A1F44.toInt())
                    val millis = times.optLong(dayPrefix + keys[index], 0L)
                    val clock = if (millis > 0L) {
                        SimpleDateFormat("HH:mm", Locale("tr", "TR"))
                            .format(Date(millis))
                    } else {
                        "--:--"
                    }
                    views.setTextViewText(viewId, clock)
                }
                views.setOnClickPendingIntent(
                    R.id.widget_prayer_root,
                    launchApp(context, 101, "vakit")
                )
                manager.updateAppWidget(id, views)
            }
        }
    }
}

/// Gunluk icerik widget'lari; hepsi ayni yerlesimi (widget_daily) kullanir.
enum class GunlukTur(
    val anahtar: String,
    val baslik: Int,
    val ikon: Int,
    val istek: Int,
    val provider: Class<out AppWidgetProvider>
) {
    AYET("ayet", R.string.widget_title_ayet, R.drawable.ic_widget_kitap, 102, DailyVerseWidgetProvider::class.java),
    DUA("dua", R.string.widget_title_dua, R.drawable.ic_widget_kalp, 105, DailyDuaWidgetProvider::class.java),
    VECIZE("vecize", R.string.widget_title_vecize, R.drawable.ic_widget_tirnak, 106, DailyVecizeWidgetProvider::class.java),
    KISSA("kissa", R.string.widget_title_kissa, R.drawable.ic_widget_sayfa, 107, DailyKissaWidgetProvider::class.java),
    RISALE("risale", R.string.widget_title_risale, R.drawable.ic_widget_isik, 108, DailyRisaleWidgetProvider::class.java)
}

object GunlukWidget {
    const val ACTION_GUN_YENILE = "com.example.nur_pusulasi.ACTION_GUN_YENILE"

    /// Uygulamanin gonderdigi paketten bugunun kaydi; bugun yoksa son bilinen gun.
    private fun bugun(context: Context, tur: GunlukTur): JSONObject? {
        val prefs = context.getSharedPreferences(WIDGET_PREFS, Context.MODE_PRIVATE)
        val paket = try {
            JSONObject(prefs.getString("gunluk_json", "{}") ?: "{}")
        } catch (_: Exception) {
            return null
        }
        val tarih = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val gun = paket.optJSONObject(tarih)
            ?: paket.keys().asSequence().toList().maxOrNull()?.let { paket.optJSONObject(it) }
        return gun?.optJSONObject(tur.anahtar)
    }

    /// Gece yarisi yeni gunun icerigine gecilir (uygulama acik olmasa da).
    private fun geceYarisiKur(context: Context) {
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val yarin = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_YEAR, 1)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 5)
        }.timeInMillis
        val pending = PendingIntent.getBroadcast(
            context,
            109,
            Intent(context, DailyVerseWidgetProvider::class.java).setAction(ACTION_GUN_YENILE),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        try {
            alarm.setAndAllowWhileIdle(AlarmManager.RTC, yarin, pending)
        } catch (_: Exception) {
        }
    }

    private fun yaz(views: RemoteViews, id: Int, metin: String) {
        views.setTextViewText(id, metin)
        views.setViewVisibility(id, if (metin.isBlank()) View.GONE else View.VISIBLE)
    }

    fun update(context: Context, manager: AppWidgetManager, ids: IntArray, tur: GunlukTur) {
        val k = bugun(context, tur)
        ids.forEach { id ->
            val views = RemoteViews(context.packageName, R.layout.widget_daily)
            views.setTextViewText(R.id.widget_daily_badge, context.getString(tur.baslik))
            views.setImageViewResource(R.id.widget_daily_icon, tur.ikon)
            views.setTextViewText(
                R.id.widget_daily_date,
                SimpleDateFormat("d MMMM", Locale("tr", "TR")).format(Date())
            )
            val arapca = k?.optString("arapca") ?: ""
            val olcu = manager.getAppWidgetOptions(id)
            val yogunluk = context.resources.displayMetrics.density
            val en = olcu.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
                .let { if (it > 0) it else 250 }.coerceIn(140, 420)
            val boy = olcu.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
                .let { if (it > 0) it else 220 }.coerceIn(110, 600)
            val resim = ArapcaCizim.ciz(
                context,
                arapca,
                ((en - 32) * yogunluk).toInt(),
                (boy * 0.36f * yogunluk).toInt()
            )
            if (resim != null) {
                views.setImageViewBitmap(R.id.widget_daily_arabic, resim)
                views.setContentDescription(R.id.widget_daily_arabic, arapca)
            }
            views.setViewVisibility(
                R.id.widget_daily_arabic,
                if (resim != null) View.VISIBLE else View.GONE
            )
            yaz(views, R.id.widget_daily_title, k?.optString("baslik") ?: "")
            views.setTextViewText(
                R.id.widget_daily_text,
                k?.optString("metin") ?: context.getString(R.string.widget_daily_waiting)
            )
            yaz(views, R.id.widget_daily_source, k?.optString("kaynak") ?: "")
            views.setOnClickPendingIntent(R.id.widget_daily_root, launchApp(context, tur.istek, tur.anahtar))
            manager.updateAppWidget(id, views)
        }
        geceYarisiKur(context)
    }
}

abstract class GunlukWidgetProvider(private val tur: () -> GunlukTur) : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action == GunlukWidget.ACTION_GUN_YENILE) {
            NurWidgetRefresh.all(context)
            return
        }
        super.onReceive(context, intent)
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        GunlukWidget.update(context, manager, ids, tur())

    /// Boyut degisince Arapca resim yeni olcuyle cizilir.
    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle?
    ) = GunlukWidget.update(context, manager, intArrayOf(id), tur())
}

class DailyVerseWidgetProvider : GunlukWidgetProvider({ GunlukTur.AYET })
class DailyDuaWidgetProvider : GunlukWidgetProvider({ GunlukTur.DUA })
class DailyVecizeWidgetProvider : GunlukWidgetProvider({ GunlukTur.VECIZE })
class DailyKissaWidgetProvider : GunlukWidgetProvider({ GunlukTur.KISSA })
class DailyRisaleWidgetProvider : GunlukWidgetProvider({ GunlukTur.RISALE })

class DhikrWidgetProvider : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action == ACTION_INCREMENT_DHIKR) {
            incrementFlutterDhikr(context)
            NurWidgetRefresh.all(context)
            return
        }
        super.onReceive(context, intent)
    }

    override fun onUpdate(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray
    ) = update(context, manager, ids)

    companion object {
        const val ACTION_INCREMENT_DHIKR =
            "com.example.nur_pusulasi.ACTION_INCREMENT_DHIKR"

        fun update(context: Context, manager: AppWidgetManager, ids: IntArray) {
            val flutter = context.getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)
            val listText = flutter.getString("flutter.zikir_zinciri", "[]") ?: "[]"
            val progressText = flutter.getString("flutter.zikir_zinciri_ilerleme", "{}") ?: "{}"

            val list = try { JSONArray(listText) } catch (_: Exception) { JSONArray() }
            val progress = try { JSONObject(progressText) } catch (_: Exception) { JSONObject() }

            val index = progress.optInt("currentIndex", 0)
                .coerceIn(0, (list.length() - 1).coerceAtLeast(0))
            val dhikr = if (list.length() > 0) list.optJSONObject(index) else null

            val name = dhikr?.optString("name", "Sübhanallah") ?: "Sübhanallah"
            val target = (dhikr?.optInt("target", 33) ?: 33).coerceAtLeast(1)
            val count = progress.optInt("currentCount", 0).coerceAtLeast(0)

            ids.forEach { id ->
                val views = RemoteViews(context.packageName, R.layout.widget_dhikr)
                views.setTextViewText(R.id.widget_dhikr_name, name)
                views.setTextViewText(R.id.widget_dhikr_count, "$count / $target")
                views.setProgressBar(R.id.widget_dhikr_progress, target, count, false)

                val intent = Intent(context, DhikrWidgetProvider::class.java).apply {
                    action = ACTION_INCREMENT_DHIKR
                }
                val pending = PendingIntent.getBroadcast(
                    context,
                    103,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_dhikr_button, pending)
                // Butona basinca sayar; widget'in geri kalani zikir sayfasini acar.
                views.setOnClickPendingIntent(
                    R.id.widget_dhikr_root,
                    launchApp(context, 110, "zikir")
                )
                manager.updateAppWidget(id, views)
            }
        }

        private fun incrementFlutterDhikr(context: Context) {
            val prefs = context.getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)
            val listText = prefs.getString("flutter.zikir_zinciri", "[]") ?: "[]"
            val list = try { JSONArray(listText) } catch (_: Exception) { JSONArray() }
            if (list.length() == 0) return

            val progressText =
                prefs.getString("flutter.zikir_zinciri_ilerleme", "{}") ?: "{}"
            val progress = try { JSONObject(progressText) } catch (_: Exception) { JSONObject() }

            var index = progress.optInt("currentIndex", 0)
                .coerceIn(0, list.length() - 1)
            var count = progress.optInt("currentCount", 0)
            var total = progress.optInt("totalCount", 0)
            var rounds = progress.optInt("completedRounds", 0)

            val target = list.optJSONObject(index)?.optInt("target", 33)?.coerceAtLeast(1) ?: 33
            count++
            total++

            if (count >= target) {
                count = 0
                index++
                if (index >= list.length()) {
                    index = 0
                    rounds++
                }
            }

            val updated = JSONObject()
                .put("currentIndex", index)
                .put("currentCount", count)
                .put("totalCount", total)
                .put("completedRounds", rounds)

            prefs.edit()
                .putString("flutter.zikir_zinciri_ilerleme", updated.toString())
                .apply()
        }
    }
}

/// Uygulamayi acar; [hedef] uygulamada acilacak bolumdur (MainActivity.EK_HEDEF).
private fun launchApp(context: Context, requestCode: Int, hedef: String): PendingIntent {
    val intent = Intent(context, MainActivity::class.java).apply {
        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        putExtra(MainActivity.EK_HEDEF, hedef)
    }
    return PendingIntent.getActivity(
        context,
        requestCode,
        intent,
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )
}


