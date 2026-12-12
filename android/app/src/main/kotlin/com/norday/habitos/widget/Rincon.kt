package com.norday.habitos.widget

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.Rect
import android.graphics.Shader

/**
 * El rincón del cuarto del 4×2 (T-249): el PNG del cuarto recortado al tamaño del
 * rincón, con el borde derecho **fundido** al fondo, para que el cuarto y la lista
 * se vean como una sola pieza y no como dos. El fundido es un degradado de alfa
 * (de 255 a 0) en los últimos [FUNDIDO_DP] dp, aplicado con `DST_IN`; debajo queda
 * el color de fondo de la identidad.
 */
object Rincon {

    /** El ancho del fundido, en dp, contado desde el borde derecho. */
    const val FUNDIDO_DP = 36

    /**
     * Una copia de [cuarto] de [ancho] × [alto] px: centrada y recortada (como
     * `ContentScale.Crop`) y con el alfa bajando a 0 en los últimos [fundido] px.
     */
    fun dibujar(cuarto: Bitmap, ancho: Int, alto: Int, fundido: Int): Bitmap {
        val w = ancho.coerceAtLeast(1)
        val h = alto.coerceAtLeast(1)
        val salida = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val lienzo = Canvas(salida)

        // Crop centrado: la parte del cuarto con la misma proporción que el rincón.
        val escala = maxOf(w.toFloat() / cuarto.width, h.toFloat() / cuarto.height)
        val srcW = (w / escala).toInt().coerceIn(1, cuarto.width)
        val srcH = (h / escala).toInt().coerceIn(1, cuarto.height)
        val srcX = (cuarto.width - srcW) / 2
        val srcY = (cuarto.height - srcH) / 2
        lienzo.drawBitmap(
            cuarto,
            Rect(srcX, srcY, srcX + srcW, srcY + srcH),
            Rect(0, 0, w, h),
            Paint(Paint.FILTER_BITMAP_FLAG),
        )

        // El fundido: opaco hasta [w - fundido] y de ahí a transparente, con DST_IN.
        val ancho0 = fundido.coerceIn(0, w)
        if (ancho0 > 0) {
            val inicio = (w - ancho0).toFloat() / w
            val pincel = Paint().apply {
                shader = LinearGradient(
                    0f, 0f, w.toFloat(), 0f,
                    intArrayOf(OPACO, OPACO, TRANSPARENTE),
                    floatArrayOf(0f, inicio, 1f),
                    Shader.TileMode.CLAMP,
                )
                xfermode = PorterDuffXfermode(PorterDuff.Mode.DST_IN)
            }
            lienzo.drawRect(0f, 0f, w.toFloat(), h.toFloat(), pincel)
        }
        return salida
    }

    private const val OPACO = 0xFFFFFFFF.toInt()
    private const val TRANSPARENTE = 0x00FFFFFF
}
