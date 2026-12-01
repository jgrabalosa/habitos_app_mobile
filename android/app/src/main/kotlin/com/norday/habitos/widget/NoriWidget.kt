package com.norday.habitos.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import java.time.LocalDate
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.ColorFilter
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
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.fillMaxHeight
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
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
        val colorAcento = prefs.entero(CLAVE_COLOR_ACENTO) ?: COLOR_ACENTO_POR_DEFECTO
        val colorTextoSuave = prefs.entero(CLAVE_COLOR_TEXTO_SUAVE) ?: COLOR_TEXTO_SUAVE_POR_DEFECTO

        // Si la ruta no se abre, el huevo; si tampoco, sale sin dibujo.
        val dibujo = leerAsset(context, pintado.rutaDibujo)
            ?: leerAsset(context, QuePintar.RUTA_HUEVO_DORMIDO)
        val texto = when (pintado.estado) {
            EstadoWidget.SIN_SESION -> context.getString(R.string.widget_nori_sin_sesion)
            EstadoWidget.CON_SESION -> pintado.textoProgreso
        }

        // El fondo va debajo de todo; el contenido, encima. Todo el conjunto es
        // tocable y abre la app.
        Box(
            modifier = GlanceModifier
                .fillMaxSize()
                .background(Color(colorFondo))
                .clickable(onClick = actionStartActivity<MainActivity>(context)),
        ) {
            when (pintado.fondo) {
                FondoWidget.LISO -> Unit
                FondoWidget.PROFUNDIDAD -> Estrellas(colorTexto)
                FondoWidget.NEOTOKYO -> MarcoNeon(colorAcento)
                FondoWidget.DULCE -> Image(
                    provider = ImageProvider(R.drawable.fondo_dulce_lapiz),
                    contentDescription = null,
                    modifier = GlanceModifier.fillMaxSize(),
                    colorFilter = ColorFilter.tint(ColorProvider(Color(colorTextoSuave))),
                )
            }
            Column(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .padding(12.dp),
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
    }

    /**
     * Profundidad: unas pocas estrellas pequeñas repartidas, de tamaño fijo y
     * en el color de texto con poca opacidad. Filas con espaciadores de peso
     * para que se repartan en cualquier tamaño, sin estirar ninguna estrella.
     */
    @Composable
    private fun Estrellas(color: Int) {
        val tinte = ColorFilter.tint(ColorProvider(Color(color)))
        // Seis estrellas en los bordes, cada una en su sitio por alineación:
        // el sitio se reparte con el tamaño del widget y ninguna se estira.
        Estrella(Alignment.TopStart, 8.dp, 3, tinte)
        Estrella(Alignment.TopEnd, 10.dp, 2, tinte)
        Estrella(Alignment.CenterStart, 6.dp, 2, tinte)
        Estrella(Alignment.CenterEnd, 14.dp, 4, tinte)
        Estrella(Alignment.BottomStart, 10.dp, 2, tinte)
        Estrella(Alignment.BottomEnd, 8.dp, 3, tinte)
    }

    @Composable
    private fun Estrella(alineacion: Alignment, margen: Dp, tamano: Int, tinte: ColorFilter) {
        Box(modifier = GlanceModifier.fillMaxSize(), contentAlignment = alineacion) {
            Box(modifier = GlanceModifier.padding(margen)) {
                Image(
                    provider = ImageProvider(R.drawable.fondo_estrella),
                    contentDescription = null,
                    modifier = GlanceModifier.size(tamano.dp),
                    colorFilter = tinte,
                )
            }
        }
    }

    /**
     * Neotokyo+: un filo de neón de 2 dp en el color de acento, con las
     * esquinas cortadas en diagonal. Los lados son franjas de 2 dp (no se
     * estiran de grosor) y las esquinas son diagonales de tamaño fijo, así que
     * el corte no crece con el widget.
     */
    @Composable
    private fun MarcoNeon(color: Int) {
        val acento = Color(color)
        val tinte = ColorFilter.tint(ColorProvider(acento))
        Franja(Alignment.TopStart, GlanceModifier.fillMaxWidth().height(2.dp).padding(horizontal = 10.dp), acento)
        Franja(Alignment.BottomStart, GlanceModifier.fillMaxWidth().height(2.dp).padding(horizontal = 10.dp), acento)
        Franja(Alignment.TopStart, GlanceModifier.fillMaxHeight().width(2.dp).padding(vertical = 10.dp), acento)
        Franja(Alignment.TopEnd, GlanceModifier.fillMaxHeight().width(2.dp).padding(vertical = 10.dp), acento)
        Esquina(Alignment.TopStart, R.drawable.fondo_neon_chaflan_anti, tinte)
        Esquina(Alignment.TopEnd, R.drawable.fondo_neon_chaflan_main, tinte)
        Esquina(Alignment.BottomStart, R.drawable.fondo_neon_chaflan_main, tinte)
        Esquina(Alignment.BottomEnd, R.drawable.fondo_neon_chaflan_anti, tinte)
    }

    @Composable
    private fun Franja(alineacion: Alignment, modifier: GlanceModifier, color: Color) {
        Box(modifier = GlanceModifier.fillMaxSize(), contentAlignment = alineacion) {
            Box(modifier = modifier.background(color)) {}
        }
    }

    @Composable
    private fun Esquina(alineacion: Alignment, drawable: Int, tinte: ColorFilter) {
        Box(modifier = GlanceModifier.fillMaxSize(), contentAlignment = alineacion) {
            Image(
                provider = ImageProvider(drawable),
                contentDescription = null,
                modifier = GlanceModifier.size(10.dp),
                colorFilter = tinte,
            )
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
            identidad = prefs.getString("nori_identidad", null),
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
        const val CLAVE_COLOR_ACENTO = "nori_color_acento"
        const val CLAVE_COLOR_TEXTO_SUAVE = "nori_color_texto_suave"

        // Fondo oscuro neutro y texto claro, si la app no ha dado colores.
        const val COLOR_FONDO_POR_DEFECTO = 0xFF1F2328.toInt()
        const val COLOR_TEXTO_POR_DEFECTO = 0xFFF5F5F5.toInt()
        // Acento y texto suave, si la app no los ha dado: verde esmeralda y gris claro.
        const val COLOR_ACENTO_POR_DEFECTO = 0xFF27C76F.toInt()
        const val COLOR_TEXTO_SUAVE_POR_DEFECTO = 0xFFAAB4C3.toInt()

        // Las rutas de los dibujos son relativas a packages/norday_flutter_core/.
        const val PAQUETE_CORE = "norday_flutter_core"
    }
}
