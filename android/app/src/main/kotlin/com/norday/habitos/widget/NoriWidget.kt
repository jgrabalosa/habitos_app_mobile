package com.norday.habitos.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import java.time.LocalDate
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
        val pintado = QuePintar.calcular(leerDatos(prefs), LocalDate.now())

        val colorFondo = prefs.entero(CLAVE_COLOR_FONDO) ?: COLOR_FONDO_POR_DEFECTO
        val colorTexto = prefs.entero(CLAVE_COLOR_TEXTO) ?: COLOR_TEXTO_POR_DEFECTO

        // Si la ruta no se abre, el huevo; si tampoco, sale sin dibujo.
        val dibujo = leerAsset(context, pintado.rutaDibujo)
            ?: leerAsset(context, QuePintar.RUTA_HUEVO_DORMIDO)
        val texto = when (pintado.estado) {
            EstadoWidget.SIN_SESION -> context.getString(R.string.widget_nori_sin_sesion)
            EstadoWidget.CON_SESION -> pintado.textoProgreso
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
     * Lo que dejó la app en el almacén del widget, tal cual, para QuePintar.
     * Los textos y las rutas se toman por prefijo de clave.
     */
    private fun leerDatos(prefs: android.content.SharedPreferences): DatosWidget {
        val todas = prefs.all
        fun textosPorPrefijo(prefijo: String): Map<String, String> =
            todas.filterKeys { it.startsWith(prefijo) }
                .mapNotNull { (k, v) -> (v as? String)?.let { k to it } }
                .toMap()

        val textos = textosPorPrefijo("nori_frase_") + textosPorPrefijo("nori_texto_")
        val rutas = textosPorPrefijo("nori_asset_")
        return DatosWidget(
            sesion = prefs.getBoolean(CLAVE_SESION, false),
            fecha = prefs.getString("nori_fecha", null),
            fase = prefs.getString("nori_fase", null),
            animo = prefs.getString(CLAVE_ANIMO, null),
            animosSiguientes = prefs.getString("nori_animos_siguientes", null),
            hechos = prefs.entero(CLAVE_HECHOS),
            total = prefs.entero(CLAVE_TOTAL),
            avance = prefs.doble("nori_avance"),
            progresoFecha = prefs.getString("nori_progreso_fecha", null),
            rutasDibujo = rutas,
            textos = textos,
        )
    }

    /**
     * Un doble que home_widget guarda como Long con los bits (y una marca
     * `home_widget.double.<clave>`). Si no es Long, es un número normal.
     */
    private fun android.content.SharedPreferences.doble(clave: String): Double? {
        val crudo = all[clave] as? Number ?: return null
        return if (crudo is Long && getBoolean("home_widget.double.$clave", false)) {
            Double.fromBits(crudo)
        } else {
            crudo.toDouble()
        }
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
        const val CLAVE_COLOR_FONDO = "nori_color_fondo"
        const val CLAVE_COLOR_TEXTO = "nori_color_texto"

        // Fondo oscuro neutro y texto claro, si la app no ha dado colores.
        const val COLOR_FONDO_POR_DEFECTO = 0xFF1F2328.toInt()
        const val COLOR_TEXTO_POR_DEFECTO = 0xFFF5F5F5.toInt()

        // Las rutas de los dibujos son relativas a packages/norday_flutter_core/.
        const val PAQUETE_CORE = "norday_flutter_core"
    }
}
