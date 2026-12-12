package com.norday.habitos.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF

/**
 * El anillo de progreso del 2×2 (T-166). Glance no dibuja arcos, así que se
 * pinta aquí como Bitmap: el resto del círculo en [colorResto] (que ya llega con
 * su opacidad) y el arco de lo hecho, desde arriba y en sentido horario, en
 * [colorAcento], sobre un disco relleno de [colorDisco] que ocupa todo el lado.
 * Las cifras y «hoy» van aparte, encima, como texto de Glance.
 */
object Anillo {

    /** Diámetro y grosor, en dp, tal como los pide el diseño. */
    const val DIAMETRO_DP = 56
    const val GROSOR_DP = 5

    /** El resto del anillo es el texto suave al 30 %. */
    const val ALFA_RESTO = 0.3f

    /** El disco de detrás es el color de fondo de la identidad al 65 %. */
    const val ALFA_DISCO = 0.65f

    /** Lo mismo con alfa: [color] ARGB con su alfa multiplicado por [factor]. */
    fun conOpacidad(color: Int, factor: Float): Int {
        val alfa = ((color ushr 24) * factor).toInt().coerceIn(0, 255)
        return (alfa shl 24) or (color and 0x00FFFFFF)
    }

    /** [barrido] en grados, de 0 (vacío) a 360 (completo). */
    fun dibujar(
        context: Context,
        barrido: Float,
        colorAcento: Int,
        colorTextoSuave: Int,
        colorDisco: Int,
    ): Bitmap {
        val densidad = context.resources.displayMetrics.density
        val lado = (DIAMETRO_DP * densidad).toInt().coerceAtLeast(1)
        val grosor = GROSOR_DP * densidad
        val bitmap = Bitmap.createBitmap(lado, lado, Bitmap.Config.ARGB_8888)
        val lienzo = Canvas(bitmap)
        val medio = grosor / 2f
        val caja = RectF(medio, medio, lado - medio, lado - medio)
        // Primero el disco relleno, que ocupa todo el lado; encima, el anillo.
        val disco = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.FILL
            color = colorDisco
        }
        lienzo.drawOval(RectF(0f, 0f, lado.toFloat(), lado.toFloat()), disco)
        val pincel = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = grosor
        }
        pincel.color = conOpacidad(colorTextoSuave, ALFA_RESTO)
        lienzo.drawOval(caja, pincel)
        val arco = barrido.coerceIn(0f, 360f)
        if (arco > 0f) {
            pincel.color = colorAcento
            lienzo.drawArc(caja, -90f, arco, false, pincel)
        }
        return bitmap
    }
}
