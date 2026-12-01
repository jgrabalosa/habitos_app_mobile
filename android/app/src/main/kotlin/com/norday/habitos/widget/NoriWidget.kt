package com.norday.habitos.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.ColorFilter
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalSize
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.ContentScale
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxHeight
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.semantics.contentDescription
import androidx.glance.semantics.semantics
import androidx.glance.text.FontWeight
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
import java.time.LocalDate

/**
 * El widget de Nori (T-009a; tamaños y Nori vestida en T-009c). No calcula nada:
 * lee las claves que deja `WidgetNori` del core (docs/funcionamiento/widget-nori.md,
 * en el paquete). Qué se pinta lo decide [QuePintar]; aquí solo se dibuja.
 *
 * Tres tamaños (SizeMode.Responsive), cada uno con su disposición:
 *  - 2×1: Nori a la izquierda y el progreso corto («3 de 5») a la derecha.
 *  - 2×2 (por defecto): Nori grande en el centro; debajo, la barra y el progreso.
 *  - 4×2: Nori a la izquierda; a la derecha, su nombre, la frase y la barra.
 *
 * Sin sesión, el huevo dormido y un texto propio. Tocar en cualquier parte abre la app.
 */
class NoriWidget : GlanceAppWidget() {

    /** Hace falta para leer el estado que escribe Dart con home_widget. */
    override val stateDefinition = HomeWidgetGlanceStateDefinition()

    /**
     * Los tres tamaños son los mínimos de cada uno (ver nori_widget_info.xml):
     * 2×1 = 110×40 dp, 2×2 = 110×110 dp, 4×2 = 250×110 dp.
     */
    override val sizeMode = SizeMode.Responsive(
        setOf(
            DpSize(110.dp, 40.dp),
            DpSize(110.dp, 110.dp),
            DpSize(250.dp, 110.dp),
        ),
    )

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
        val colorSuperficie = prefs.entero(CLAVE_COLOR_SUPERFICIE) ?: COLOR_SUPERFICIE_POR_DEFECTO
        val colorTextoSuave = prefs.entero(CLAVE_COLOR_TEXTO_SUAVE) ?: COLOR_TEXTO_SUAVE_POR_DEFECTO

        val dibujo = leerDibujo(context, pintado)
        val sinSesion = pintado.estado == EstadoWidget.SIN_SESION
        val textoSinSesion = context.getString(R.string.widget_nori_sin_sesion)
        val textoPrincipal = if (sinSesion) textoSinSesion else pintado.textoProgreso
        // Lo que lee TalkBack de todo el widget.
        val descripcion = when {
            sinSesion -> textoSinSesion
            else -> pintado.textoAccesible ?: pintado.frase
        }

        val tamano = LocalSize.current
        val diseno = Diseno.de(tamano)
        val margen = if (diseno == Diseno.DOS_DOS) MARGEN_GRANDE else MARGEN_FINO
        val anchoDisponible = tamano.width - margen * 2
        val lado = tamano.height - margen * 2

        // El fondo va debajo de todo; el contenido, encima. Todo el conjunto es
        // tocable y abre la app.
        Box(
            modifier = GlanceModifier
                .fillMaxSize()
                .background(Color(colorFondo))
                .cornerRadius(android.R.dimen.system_app_widget_background_radius)
                .clickable(onClick = actionStartActivity<MainActivity>(context))
                .semantics { contentDescription = descripcion ?: "" },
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
            Box(modifier = GlanceModifier.fillMaxSize().padding(margen)) {
                when (diseno) {
                    Diseno.DOS_UNO -> DisenoDosUno(
                        dibujo = dibujo,
                        lado = lado,
                        anchoTexto = anchoDisponible - lado - ESPACIO,
                        texto = if (sinSesion) textoSinSesion else pintado.textoProgresoCorto,
                        colorTexto = colorTexto,
                    )
                    Diseno.DOS_DOS -> DisenoDosDos(
                        dibujo = dibujo,
                        lado = lado,
                        texto = textoPrincipal,
                        ancho = anchoDisponible,
                        mostrarBarra = pintado.hayCifras,
                        avance = pintado.avance,
                        colorTexto = colorTexto,
                        colorAcento = colorAcento,
                        colorSuperficie = colorSuperficie,
                    )
                    Diseno.CUATRO_DOS -> DisenoCuatroDos(
                        dibujo = dibujo,
                        lado = lado,
                        anchoColumna = anchoDisponible - lado - ESPACIO,
                        nombre = if (sinSesion) null else pintado.nombre,
                        frase = if (sinSesion) null else pintado.frase,
                        texto = textoPrincipal,
                        mostrarBarra = pintado.hayCifras,
                        avance = pintado.avance,
                        colorTexto = colorTexto,
                        colorTextoSuave = colorTextoSuave,
                        colorAcento = colorAcento,
                        colorSuperficie = colorSuperficie,
                    )
                }
            }
        }
    }

    /** 2×1: Nori a la izquierda, el progreso corto a la derecha. La letra no crece con el widget. */
    @Composable
    private fun DisenoDosUno(dibujo: Bitmap?, lado: Dp, anchoTexto: Dp, texto: String?, colorTexto: Int) {
        Row(
            modifier = GlanceModifier.fillMaxSize(),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Nori(dibujo, GlanceModifier.size(lado))
            Spacer(modifier = GlanceModifier.width(ESPACIO))
            texto?.let {
                Text(
                    text = it,
                    modifier = GlanceModifier.width(anchoTexto),
                    style = TextStyle(
                        color = ColorProvider(Color(colorTexto)),
                        fontSize = 14.sp,
                        fontWeight = FontWeight.Medium,
                        textAlign = TextAlign.Start,
                    ),
                    maxLines = 2,
                )
            }
        }
    }

    /**
     * 2×2 (por defecto): Nori grande en el centro, que ocupa lo que dejan la barra
     * y el progreso (al menos el 60 % del alto del widget); debajo, la barra.
     */
    @Composable
    private fun DisenoDosDos(
        dibujo: Bitmap?,
        lado: Dp,
        texto: String?,
        ancho: Dp,
        mostrarBarra: Boolean,
        avance: Float,
        colorTexto: Int,
        colorAcento: Int,
        colorSuperficie: Int,
    ) {
        // Nori se lleva el alto que dejan el texto y la barra: el 60 % o más del widget.
        val altoNori = lado - (if (texto != null) ALTO_LINEA else 0.dp) -
            (if (mostrarBarra) ALTO_BARRA + ESPACIO_BARRA else 0.dp)
        Column(
            modifier = GlanceModifier.fillMaxSize(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Box(modifier = GlanceModifier.fillMaxWidth().height(altoNori.coerceAtLeast(0.dp))) {
                Nori(dibujo, GlanceModifier.fillMaxSize())
            }
            texto?.let {
                Text(
                    text = it,
                    style = TextStyle(
                        color = ColorProvider(Color(colorTexto)),
                        fontSize = 12.sp,
                        textAlign = TextAlign.Center,
                    ),
                    maxLines = 2,
                )
            }
            if (mostrarBarra) {
                Spacer(modifier = GlanceModifier.height(4.dp))
                Barra(ancho, avance, colorAcento, colorSuperficie)
            }
        }
    }

    /**
     * 4×2: Nori a la izquierda, a su altura; a la derecha, el nombre, la frase de
     * su ánimo y la barra con el texto de progreso.
     */
    @Composable
    private fun DisenoCuatroDos(
        dibujo: Bitmap?,
        lado: Dp,
        anchoColumna: Dp,
        nombre: String?,
        frase: String?,
        texto: String?,
        mostrarBarra: Boolean,
        avance: Float,
        colorTexto: Int,
        colorTextoSuave: Int,
        colorAcento: Int,
        colorSuperficie: Int,
    ) {
        Row(
            modifier = GlanceModifier.fillMaxSize(),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Nori(dibujo, GlanceModifier.size(lado))
            Spacer(modifier = GlanceModifier.width(ESPACIO))
            Column(
                modifier = GlanceModifier.width(anchoColumna).fillMaxHeight(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.Start,
            ) {
                nombre?.let {
                    Text(
                        text = it,
                        style = TextStyle(
                            color = ColorProvider(Color(colorTexto)),
                            fontSize = 15.sp,
                            fontWeight = FontWeight.Bold,
                        ),
                        maxLines = 1,
                    )
                }
                frase?.let {
                    Text(
                        text = it,
                        style = TextStyle(
                            color = ColorProvider(Color(colorTextoSuave)),
                            fontSize = 12.sp,
                        ),
                        maxLines = 2,
                    )
                }
                texto?.let {
                    Spacer(modifier = GlanceModifier.height(4.dp))
                    Text(
                        text = it,
                        style = TextStyle(
                            color = ColorProvider(Color(colorTexto)),
                            fontSize = 13.sp,
                        ),
                        maxLines = 2,
                    )
                }
                if (mostrarBarra) {
                    Spacer(modifier = GlanceModifier.height(4.dp))
                    Barra(anchoColumna, avance, colorAcento, colorSuperficie)
                }
            }
        }
    }

    /** Nori, la protagonista: ocupa el hueco que le den y se ajusta sin deformarse. */
    @Composable
    private fun Nori(dibujo: Bitmap?, modifier: GlanceModifier) {
        dibujo?.let {
            Image(
                provider = ImageProvider(it),
                contentDescription = null,
                modifier = modifier,
                contentScale = ContentScale.Fit,
            )
        }
    }

    /** La barra de progreso: el fondo vacío en `superficie` y lo hecho en `acento`. */
    @Composable
    private fun Barra(ancho: Dp, avance: Float, colorAcento: Int, colorSuperficie: Int) {
        Box(modifier = GlanceModifier.width(ancho).height(ALTO_BARRA).background(Color(colorSuperficie))) {
            if (avance > 0f) {
                Box(
                    modifier = GlanceModifier
                        .width(ancho * avance)
                        .height(ALTO_BARRA)
                        .background(Color(colorAcento)),
                ) {}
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
     * Los textos, las rutas de asset y las de Nori vestida se toman por prefijo de clave.
     */
    private fun leerDatos(prefs: android.content.SharedPreferences): DatosWidget {
        val todas = prefs.all
        fun textosPorPrefijo(prefijo: String): Map<String, String> =
            todas.filterKeys { it.startsWith(prefijo) }
                .mapNotNull { (k, v) -> (v as? String)?.let { k to it } }
                .toMap()

        val textos = textosPorPrefijo("nori_frase_") + textosPorPrefijo("nori_texto_")
        val rutas = textosPorPrefijo("nori_asset_")
        val rutasImagen = textosPorPrefijo("nori_imagen_")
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
            nombre = prefs.getString("nori_nombre", null),
            rutasImagen = rutasImagen,
            imagenFase = prefs.getString("nori_imagen_fase", null),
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
     * El dibujo de Nori. Primero el PNG vestido (fichero absoluto, ya recortado
     * por el core); si no se abre, el asset sin prendas, recortado para que se
     * vea tan grande como el vestido; si tampoco, el huevo; si tampoco, null.
     */
    private fun leerDibujo(context: Context, pintado: Pintado): Bitmap? {
        pintado.rutaFichero?.let { ruta ->
            BitmapFactory.decodeFile(ruta)?.let { return it }
        }
        return leerAsset(context, pintado.rutaDibujo)?.let { recortarTransparente(it) }
            ?: leerAsset(context, QuePintar.RUTA_HUEVO_DORMIDO)?.let { recortarTransparente(it) }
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

    /**
     * Quita el margen transparente del PNG: se corta a la caja de los píxeles con
     * alfa por encima de [UMBRAL_ALFA]. Así el asset (que trae mucho aire) se ve
     * igual de grande que el dibujo recortado del core.
     */
    private fun recortarTransparente(original: Bitmap): Bitmap {
        val ancho = original.width
        val alto = original.height
        val pixeles = IntArray(ancho * alto)
        original.getPixels(pixeles, 0, ancho, 0, 0, ancho, alto)
        var minX = ancho
        var minY = alto
        var maxX = -1
        var maxY = -1
        for (y in 0 until alto) {
            for (x in 0 until ancho) {
                val alfa = pixeles[y * ancho + x] ushr 24
                if (alfa > UMBRAL_ALFA) {
                    if (x < minX) minX = x
                    if (x > maxX) maxX = x
                    if (y < minY) minY = y
                    if (y > maxY) maxY = y
                }
            }
        }
        if (maxX < 0) return original
        return Bitmap.createBitmap(original, minX, minY, maxX - minX + 1, maxY - minY + 1)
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
        const val CLAVE_COLOR_SUPERFICIE = "nori_color_superficie"
        const val CLAVE_COLOR_ACENTO = "nori_color_acento"
        const val CLAVE_COLOR_TEXTO_SUAVE = "nori_color_texto_suave"

        // Colores de la identidad si la app aún no los ha dado: el de la marca.
        const val COLOR_FONDO_POR_DEFECTO = 0xFF0A1628.toInt()
        const val COLOR_TEXTO_POR_DEFECTO = 0xFFF5F5F5.toInt()
        const val COLOR_SUPERFICIE_POR_DEFECTO = 0xFF23395D.toInt()
        const val COLOR_ACENTO_POR_DEFECTO = 0xFF27C76F.toInt()
        const val COLOR_TEXTO_SUAVE_POR_DEFECTO = 0xFFAAB4C3.toInt()

        /** Margen de Nori y del texto en 2×1 y 4×2, y en 2×2 (donde hay barra debajo). */
        val MARGEN_FINO = 4.dp
        val MARGEN_GRANDE = 8.dp
        val ESPACIO = 12.dp
        val ALTO_BARRA = 6.dp
        val ESPACIO_BARRA = 4.dp
        /** Una línea de 12 sp con su aire. */
        val ALTO_LINEA = 16.dp

        /** Alfa por encima del cual un píxel cuenta como dibujo (no como margen). */
        const val UMBRAL_ALFA = 8

        // Las rutas de los dibujos son relativas a packages/norday_flutter_core/.
        const val PAQUETE_CORE = "norday_flutter_core"
    }
}

/** Los tres diseños de la tabla de tamaños de [NoriWidget]. */
private enum class Diseno {
    DOS_UNO,
    DOS_DOS,
    CUATRO_DOS;

    companion object {
        /** Según el tamaño real del widget: 4 de ancho, 2 de alto (o más), o el de 1 de alto. */
        fun de(tamano: DpSize): Diseno = when {
            tamano.width >= 200.dp -> CUATRO_DOS
            tamano.height >= 80.dp -> DOS_DOS
            else -> DOS_UNO
        }
    }
}
