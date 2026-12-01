package com.norday.habitos.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Column
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.text.Text
import androidx.glance.text.TextAlign
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.norday.habitos.MainActivity
import com.norday.habitos.R
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import es.antonborri.home_widget.actionStartActivity
import io.flutter.FlutterInjector

/**
 * El widget de Nori (T-009a, 2×2). No calcula nada: lee las claves que deja
 * `WidgetNori` del core (docs/funcionamiento/widget-nori.md, en el paquete).
 *
 * Sin sesión, el huevo dormido y un texto propio (el core borra también sus
 * textos al cerrar sesión). Con sesión, el dibujo de `nori_asset_<nori_animo>`
 * y el progreso de hoy. Tocar en cualquier parte abre la app.
 */
class NoriWidget : GlanceAppWidget() {

    /** Hace falta para leer el estado que escribe Dart con home_widget. */
    override val stateDefinition = HomeWidgetGlanceStateDefinition()

    /** Un solo diseño para todos los tamaños; los tamaños son de otra tarea. */
    override val sizeMode = SizeMode.Single

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        iniciarFlutter(context)
        provideContent { Contenido(context) }
    }

    @Composable
    private fun Contenido(context: Context) {
        val prefs = currentState<HomeWidgetGlanceState>().preferences
        val tieneSesion = prefs.getBoolean(CLAVE_SESION, false)

        val colorFondo = prefs.entero(CLAVE_COLOR_FONDO) ?: COLOR_FONDO_POR_DEFECTO
        val colorTexto = prefs.entero(CLAVE_COLOR_TEXTO) ?: COLOR_TEXTO_POR_DEFECTO

        val dibujo: Bitmap?
        val texto: String?
        if (tieneSesion) {
            val animo = prefs.getString(CLAVE_ANIMO, null)
            val ruta = animo?.let { prefs.getString("nori_asset_$it", null) }
            dibujo = ruta?.let { leerAsset(context, it) } ?: leerAsset(context, RUTA_HUEVO_DORMIDO)
            texto = textoProgreso(prefs)
        } else {
            dibujo = leerAsset(context, RUTA_HUEVO_DORMIDO)
            texto = context.getString(R.string.widget_nori_sin_sesion)
        }

        Column(
            modifier = GlanceModifier
                .fillMaxSize()
                .background(Color(colorFondo))
                .padding(12.dp)
                .clickable(onClick = actionStartActivity<MainActivity>(context)),
            verticalAlignment = Alignment.CenterVertically,
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            dibujo?.let {
                Image(
                    provider = ImageProvider(it),
                    contentDescription = null,
                    modifier = GlanceModifier.size(56.dp),
                )
            }
            texto?.let {
                Text(
                    text = it,
                    style = TextStyle(
                        color = ColorProvider(Color(colorTexto)),
                        fontSize = 13.sp,
                        textAlign = TextAlign.Center,
                    ),
                )
            }
        }
    }

    /**
     * El texto del progreso de hoy, o null si no hay total (sin hábitos hoy).
     * Con todo hecho, el texto de «todo hecho». Los marcadores `{hechos}` y
     * `{total}` los pone aquí el widget, que es quien sabe las cifras.
     */
    private fun textoProgreso(prefs: android.content.SharedPreferences): String? {
        val total = prefs.entero(CLAVE_TOTAL) ?: 0
        if (total <= 0) return null
        val hechos = prefs.entero(CLAVE_HECHOS) ?: 0
        if (hechos >= total) {
            prefs.getString(CLAVE_TEXTO_TODO_HECHO, null)?.let { return it }
        }
        return prefs.getString(CLAVE_TEXTO_PROGRESO, null)
            ?.replace("{hechos}", hechos.toString())
            ?.replace("{total}", total.toString())
    }

    /**
     * Pone en marcha el motor de Flutter por si la app no está abierta: sin él,
     * no se sabe la clave con la que está el asset dentro del APK. Es lo que
     * pide la documentación de Flutter para código en segundo plano.
     */
    private fun iniciarFlutter(context: Context) {
        try {
            val cargador = FlutterInjector.instance().flutterLoader()
            cargador.startInitialization(context)
            cargador.ensureInitializationComplete(context, null)
        } catch (e: Exception) {
            // Sin motor no hay dibujo: el widget sale sin imagen, no se cae.
        }
    }

    /**
     * Un PNG de los assets de Flutter del paquete del core. Null si no se
     * abre: quien llama cae al huevo, y si tampoco, sale sin dibujo.
     */
    private fun leerAsset(context: Context, ruta: String): Bitmap? =
        try {
            val clave = FlutterInjector.instance()
                .flutterLoader()
                .getLookupKeyForAsset(ruta, PAQUETE_CORE)
            context.assets.open(clave).use { BitmapFactory.decodeStream(it) }
        } catch (e: Exception) {
            null
        }

    /** Un entero aunque Dart lo haya guardado como Int o como Long (los ARGB). */
    private fun android.content.SharedPreferences.entero(clave: String): Int? =
        (all[clave] as? Number)?.toInt()

    private companion object {
        const val CLAVE_SESION = "nori_sesion"
        const val CLAVE_ANIMO = "nori_animo"
        const val CLAVE_HECHOS = "nori_hechos"
        const val CLAVE_TOTAL = "nori_total"
        const val CLAVE_TEXTO_PROGRESO = "nori_texto_progreso"
        const val CLAVE_TEXTO_TODO_HECHO = "nori_texto_todo_hecho"
        const val CLAVE_COLOR_FONDO = "nori_color_fondo"
        const val CLAVE_COLOR_TEXTO = "nori_color_texto"

        // Fondo oscuro neutro y texto claro, si la app no ha dado colores.
        const val COLOR_FONDO_POR_DEFECTO = 0xFF1F2328.toInt()
        const val COLOR_TEXTO_POR_DEFECTO = 0xFFF5F5F5.toInt()

        // Ruta relativa a packages/norday_flutter_core/ (la que guarda el core).
        const val RUTA_HUEVO_DORMIDO = "assets/mascota/Nori_huevo_dormido.png"
        const val PAQUETE_CORE = "norday_flutter_core"
    }
}
