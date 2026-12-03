package com.example.nur_pusulasi

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Typeface
import android.text.Layout
import android.text.SpannableString
import android.text.Spanned
import android.text.StaticLayout
import android.text.TextDirectionHeuristics
import android.text.TextPaint
import android.text.TextUtils
import android.text.style.MetricAffectingSpan

/// Widget'lar ozel yazi tipi kullanamaz; Arapca/Osmanlica metin uygulamadaki
/// hatla resme cizilir. Rika'da isareti olmayan kelime Amiri ile yazilir.
/// Ayarlarda Matbu seciliyse (uygulamadaki gibi) tamami Amiri olur.
object ArapcaCizim {
    private const val KLASOR = "flutter_assets/assets/fonts/"
    private var rika: Typeface? = null
    private var amiri: Typeface? = null

    private class Hat(private val tip: Typeface) : MetricAffectingSpan() {
        override fun updateMeasureState(p: TextPaint) {
            p.typeface = tip
        }

        override fun updateDrawState(p: TextPaint) {
            p.typeface = tip
        }
    }

    private fun yukle(context: Context) {
        if (rika == null) {
            rika = Typeface.createFromAsset(context.assets, KLASOR + "ArefRuqaa-Regular.ttf")
            amiri = Typeface.createFromAsset(context.assets, KLASOR + "Amiri-Regular.ttf")
        }
    }

    private fun bicimle(metin: String, matbu: Boolean): CharSequence {
        val span = SpannableString(metin)
        val bayrak = Spanned.SPAN_EXCLUSIVE_EXCLUSIVE
        val sina = Paint().apply { typeface = rika }
        Regex("\\S+").findAll(metin).forEach { m ->
            val kelime = m.value
            var i = 0
            var tam = !matbu
            while (tam && i < kelime.length) {
                val kod = kelime.codePointAt(i)
                val adet = Character.charCount(kod)
                if (!sina.hasGlyph(kelime.substring(i, i + adet))) tam = false
                i += adet
            }
            val hat = if (tam) rika else amiri
            span.setSpan(Hat(hat!!), m.range.first, m.range.last + 1, bayrak)
        }
        return span
    }

    private fun yerlesim(metin: CharSequence, boya: TextPaint, en: Int, satir: Int) =
        StaticLayout.Builder.obtain(metin, 0, metin.length, boya, en)
            .setAlignment(Layout.Alignment.ALIGN_CENTER)
            .setTextDirection(TextDirectionHeuristics.RTL)
            .setIncludePad(true)
            .setLineSpacing(0f, 1.05f)
            .setMaxLines(satir)
            .setEllipsize(TextUtils.TruncateAt.END)
            .build()

    /// [metin]i [en]x[boy] piksele sigdirir; once yazi kuculur, yine sigmazsa
    /// son satir "..." ile biter. Yazi tipi okunamazsa null.
    fun ciz(context: Context, metin: String, en: Int, boy: Int): Bitmap? {
        if (metin.isBlank() || en <= 0 || boy <= 0) return null
        return try {
            yukle(context)
            val matbu = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                .getString("flutter.arabic_font_style", "rika") == "matbu"
            val yazi = bicimle(metin, matbu)
            val sp = context.resources.displayMetrics.scaledDensity
            val boya = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                color = 0xFF142747.toInt()
                typeface = if (matbu) amiri else rika
            }
            var punto = 23
            var y: StaticLayout
            do {
                boya.textSize = punto * sp
                y = yerlesim(yazi, boya, en, Int.MAX_VALUE)
                punto--
            } while (y.height > boy && punto >= 13)
            if (y.height > boy) {
                val satir = (0 until y.lineCount).count { y.getLineBottom(it) <= boy }
                y = yerlesim(yazi, boya, en, satir.coerceAtLeast(1))
            }
            val bitmap = Bitmap.createBitmap(en, y.height.coerceAtLeast(1), Bitmap.Config.ARGB_8888)
            bitmap.density = context.resources.displayMetrics.densityDpi
            y.draw(Canvas(bitmap))
            bitmap
        } catch (_: Exception) {
            null
        }
    }
}
