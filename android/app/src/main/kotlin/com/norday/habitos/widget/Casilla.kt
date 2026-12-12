package com.norday.habitos.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF

/**
 * La casilla redonda de cada hábito del 4×2 (T-249). Como el [Anillo], se pinta
 * como Bitmap: Glance no dibuja arcos y así las tres casillas (pendiente, a
 * medias y hecha) comparten trazo y tamaño.
 *  - Pendiente: un aro vacío de [EstiloWidget.CASILLA_ARO_DP] en [colorAro].
 *  - A medias: el mismo aro con un arco de [colorHecho] desde arriba, en sentido
 *    horario, de `completados / meta` de la vuelta.
 *  - Hecha: un círculo relleno de [colorHecho] con el check en [colorCheck]
 *    (la tinta de lo hecho de la identidad; blanco por defecto).
 */
object Casilla {

    /** El check por defecto de la casilla hecha, si el core no manda tinta. */
    private const val COLOR_CHECK = 0xFFFFFFFF.toInt()

    /** [fraccion] (de 0 a 1) solo cuenta en [EstadoCasilla.A_MEDIAS]. */
    fun dibujar(
        context: Context,
        estado: EstadoCasilla,
        fraccion: Float,
        colorHecho: Int,
        colorAro: Int,
        colorCheck: Int = COLOR_CHECK,
    ): Bitmap {
        val densidad = context.resources.displayMetrics.density
        val lado = (EstiloWidget.CASILLA_DP * densidad).toInt().coerceAtLeast(1)
        val bitmap = Bitmap.createBitmap(lado, lado, Bitmap.Config.ARGB_8888)
        val lienzo = Canvas(bitmap)
        val ladoF = lado.toFloat()

        if (estado == EstadoCasilla.HECHO) {
            val relleno = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.FILL
                color = colorHecho
            }
            lienzo.drawOval(RectF(0f, 0f, ladoF, ladoF), relleno)
            val trazo = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = ladoF * 0.11f
                strokeCap = Paint.Cap.ROUND
                strokeJoin = Paint.Join.ROUND
                color = colorCheck
            }
            val check = Path().apply {
                moveTo(ladoF * 0.28f, ladoF * 0.52f)
                lineTo(ladoF * 0.44f, ladoF * 0.68f)
                lineTo(ladoF * 0.73f, ladoF * 0.34f)
            }
            lienzo.drawPath(check, trazo)
            return bitmap
        }

        val grosor = EstiloWidget.CASILLA_ARO_DP * densidad
        val medio = grosor / 2f
        val caja = RectF(medio, medio, ladoF - medio, ladoF - medio)
        val pincel = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = grosor
            color = colorAro
        }
        lienzo.drawOval(caja, pincel)
        if (estado == EstadoCasilla.A_MEDIAS) {
            pincel.color = colorHecho
            lienzo.drawArc(caja, -90f, fraccion.coerceIn(0f, 1f) * 360f, false, pincel)
        }
        return bitmap
    }
}
