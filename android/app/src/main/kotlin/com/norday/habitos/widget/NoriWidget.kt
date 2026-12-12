package com.norday.habitos.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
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
import androidx.glance.text.TextDecoration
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
 * El widget de Nori (T-009a). No calcula nada: lee las claves que deja
 * `WidgetNori` del core (docs/funcionamiento/widget-nori.md, en el paquete). Qué
 * se pinta lo decide [QuePintar]; aquí solo se dibuja.
 *
 * Desde T-166 hay **tres widgets, uno por tamaño**, cada uno con su receptor y
 * su disposición ([Diseno]); esta clase es la misma y se instancia con el
 * diseño que le toca:
 *  - 2×1 («Nori pequeño»): Nori a la izquierda y «1 / 3» grande a la derecha.
 *  - 2×2 («Nori», el de siempre): Nori de pie abajo a la izquierda y, arriba a la
 *    derecha, el anillo con «1/3» y «hoy» dentro.
 *  - 4×2 («Nori y tus hábitos»): a la izquierda, el rincón del cuarto con Nori;
 *    a la derecha, «1 de 3» y hasta 4 hábitos de hoy con su marca.
 *
 * Fondo: el PNG del cuarto (`nori_imagen_cuarto`) recortado, limpio (solo el 2×1
 * lleva un velo del color de la identidad al 55 %); sin él, el de siempre (color y estrellas).
 * Sin sesión, el huevo dormido y un texto propio. Tocar en cualquier parte abre
 * la app; desde el widget no se marca nada.
 */
class NoriWidget(private val diseno: Diseno = Diseno.DOS_DOS) : GlanceAppWidget() {

    /** Hace falta para leer el estado que escribe Dart con home_widget. */
    override val stateDefinition = HomeWidgetGlanceStateDefinition()

    /** Cada widget tiene un solo diseño: lo que mida es lo que se le da. */
    override val sizeMode = SizeMode.Exact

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
        // Lo hecho va en `success`; si el core aún no lo manda, en el acento.
        val colorExito = prefs.entero(CLAVE_COLOR_EXITO)
        val colorHecho = EstiloWidget.colorHecho(colorExito, colorAcento)

        val dibujo = leerDibujo(context, pintado)
        val cuarto = pintado.rutaCuarto?.let { BitmapFactory.decodeFile(it) }
        val sinSesion = pintado.estado == EstadoWidget.SIN_SESION
        val textoSinSesion = context.getString(R.string.widget_nori_sin_sesion)
        // Lo que lee TalkBack de todo el widget: en 4×2, también los hábitos.
        val descripcion = when {
            sinSesion -> textoSinSesion
            diseno == Diseno.CUATRO_DOS -> pintado.descripcionConHabitos(
                hecho = context.getString(R.string.widget_nori_habito_hecho),
                pendiente = context.getString(R.string.widget_nori_habito_pendiente),
            )
            else -> pintado.textoAccesible ?: pintado.frase
        }

        val tamano = LocalSize.current
        val margen = if (diseno == Diseno.DOS_DOS) MARGEN_GRANDE else MARGEN_FINO
        val alto = tamano.height - margen * 2
        // Un texto en lugar de las cifras: sin sesión, o un día nuevo («Empieza cuando quieras»).
        val textoSinCifras = if (sinSesion) textoSinSesion else pintado.textoProgreso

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
            // En 4×2 el cuarto es solo el rincón de la izquierda; en los otros, todo el fondo.
            if (cuarto != null && !sinSesion && diseno != Diseno.CUATRO_DOS) {
                FondoCuarto(cuarto, colorFondo, todoElAlto = diseno == Diseno.DOS_UNO)
            } else {
                FondoIdentidad(pintado.fondo, colorTexto, colorAcento, colorTextoSuave)
            }
            when (diseno) {
                Diseno.DOS_UNO -> DisenoDosUno(
                    dibujo = dibujo,
                    lado = alto,
                    margen = margen,
                    cifras = if (sinSesion) null else pintado.cifrasEspaciadas,
                    textoHoy = context.getString(R.string.widget_nori_habitos_hoy),
                    textoSinCifras = textoSinCifras,
                    colorTexto = colorTexto,
                    colorTextoSuave = colorTextoSuave,
                )
                Diseno.DOS_DOS -> DisenoDosDos(
                    context = context,
                    dibujo = dibujo,
                    lado = alto,
                    margen = margen,
                    pintado = pintado,
                    textoSinCifras = textoSinCifras,
                    sinSesion = sinSesion,
                    colorFondo = colorFondo,
                    colorTexto = colorTexto,
                    colorHecho = colorHecho,
                    colorTextoSuave = colorTextoSuave,
                )
                Diseno.CUATRO_DOS -> DisenoCuatroDos(
                    dibujo = dibujo,
                    cuarto = if (sinSesion) null else cuarto,
                    ancho = tamano.width,
                    colorFondo = colorFondo,
                    pintado = pintado,
                    sinSesion = sinSesion,
                    textoSinSesion = textoSinSesion,
                    margen = margen,
                    colorTexto = colorTexto,
                    colorTextoSuave = colorTextoSuave,
                    colorHecho = colorHecho,
                )
            }
        }
    }

    /**
     * El cuarto como fondo, recortado (`Crop`) a todo el widget y con las
     * esquinas de siempre. Solo en 2×1 ([todoElAlto]) lleva encima un velo del
     * color de fondo de la identidad al 55 %, para que se lea el texto de la
     * derecha; en 2×2 el cuarto va limpio (el anillo lleva su propio disco).
     */
    @Composable
    private fun FondoCuarto(cuarto: Bitmap, colorFondo: Int, todoElAlto: Boolean) {
        Image(
            provider = ImageProvider(cuarto),
            contentDescription = null,
            modifier = GlanceModifier
                .fillMaxSize()
                .cornerRadius(android.R.dimen.system_app_widget_background_radius),
            contentScale = ContentScale.Crop,
        )
        if (todoElAlto) {
            Box(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .background(Color(colorFondo).copy(alpha = ALFA_VELO)),
            ) {}
        }
    }

    /** El fondo de siempre: el color de la identidad con lo suyo (estrellas, neón, lápiz). */
    @Composable
    private fun FondoIdentidad(fondo: FondoWidget, colorTexto: Int, colorAcento: Int, colorTextoSuave: Int) {
        when (fondo) {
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
    }

    /** 2×1: Nori a la izquierda; «1 / 3» grande a la derecha, con «hoy» debajo. Sin barra. */
    @Composable
    private fun DisenoDosUno(
        dibujo: Bitmap?,
        lado: Dp,
        margen: Dp,
        cifras: String?,
        textoHoy: String,
        textoSinCifras: String?,
        colorTexto: Int,
        colorTextoSuave: Int,
    ) {
        Row(
            modifier = GlanceModifier.fillMaxSize().padding(margen),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Nori(dibujo, GlanceModifier.size(lado))
            Spacer(modifier = GlanceModifier.width(ESPACIO))
            if (cifras != null) {
                Column(verticalAlignment = Alignment.CenterVertically) {
                    Text(
                        text = cifras,
                        style = TextStyle(
                            color = ColorProvider(Color(colorTexto)),
                            fontSize = EstiloWidget.LETRA_GRANDE_SP.sp,
                            fontWeight = FontWeight.Bold,
                        ),
                        maxLines = 1,
                    )
                    Text(
                        text = textoHoy,
                        style = TextStyle(
                            color = ColorProvider(Color(colorTextoSuave)),
                            fontSize = EstiloWidget.LETRA_PEQUENA_SP.sp,
                        ),
                        maxLines = 1,
                    )
                }
            } else {
                textoSinCifras?.let {
                    Text(
                        text = it,
                        modifier = GlanceModifier.fillMaxWidth(),
                        style = TextStyle(
                            color = ColorProvider(Color(colorTexto)),
                            fontSize = EstiloWidget.LETRA_PEQUENA_SP.sp,
                            fontWeight = FontWeight.Medium,
                            textAlign = TextAlign.Start,
                        ),
                        maxLines = 2,
                    )
                }
            }
        }
    }

    /**
     * 2×2: Nori grande abajo a la izquierda, de pie en el suelo del cuarto; arriba
     * a la derecha, el anillo con «1/3» y «hoy» dentro, sobre un disco del color
     * de fondo. Sin cifras (sin sesión o día nuevo), en lugar del anillo, el
     * texto que toque, también arriba a la derecha.
     */
    @Composable
    private fun DisenoDosDos(
        context: Context,
        dibujo: Bitmap?,
        lado: Dp,
        margen: Dp,
        pintado: Pintado,
        textoSinCifras: String?,
        sinSesion: Boolean,
        colorFondo: Int,
        colorTexto: Int,
        colorHecho: Int,
        colorTextoSuave: Int,
    ) {
        val cifras = if (sinSesion) null else pintado.cifras
        Box(modifier = GlanceModifier.fillMaxSize().padding(margen)) {
            Box(modifier = GlanceModifier.fillMaxSize(), contentAlignment = Alignment.BottomStart) {
                Nori(dibujo, GlanceModifier.size(if (cifras != null) lado * FRACCION_NORI_CON_ANILLO else lado))
            }
            Box(modifier = GlanceModifier.fillMaxSize(), contentAlignment = Alignment.TopEnd) {
                if (cifras != null) {
                    Box(
                        modifier = GlanceModifier.size(Anillo.DIAMETRO_DP.dp),
                        contentAlignment = Alignment.Center,
                    ) {
                        Image(
                            provider = ImageProvider(
                                Anillo.dibujar(
                                    context,
                                    pintado.barridoAnillo,
                                    colorHecho,
                                    colorTextoSuave,
                                    Anillo.conOpacidad(colorFondo, Anillo.ALFA_DISCO),
                                ),
                            ),
                            contentDescription = null,
                            modifier = GlanceModifier.size(Anillo.DIAMETRO_DP.dp),
                        )
                        Column(horizontalAlignment = Alignment.CenterHorizontally) {
                            Text(
                                text = cifras,
                                style = TextStyle(
                                    color = ColorProvider(Color(colorTexto)),
                                    fontSize = EstiloWidget.LETRA_ANILLO_SP.sp,
                                    fontWeight = FontWeight.Bold,
                                    textAlign = TextAlign.Center,
                                ),
                                maxLines = 1,
                            )
                            Text(
                                text = context.getString(R.string.widget_nori_hoy),
                                style = TextStyle(
                                    color = ColorProvider(Color(colorTexto)),
                                    fontSize = EstiloWidget.LETRA_ANILLO_HOY_SP.sp,
                                    textAlign = TextAlign.Center,
                                ),
                                maxLines = 1,
                            )
                        }
                    }
                } else {
                    textoSinCifras?.let {
                        Text(
                            text = it,
                            modifier = GlanceModifier.width(ANCHO_TEXTO_SIN_CIFRAS),
                            style = TextStyle(
                                color = ColorProvider(Color(colorTexto)),
                                fontSize = EstiloWidget.LETRA_PEQUENA_SP.sp,
                                textAlign = TextAlign.End,
                            ),
                            maxLines = 3,
                        )
                    }
                }
            }
        }
    }

    /**
     * 4×2: a la izquierda, el rincón del cuarto (el 42 % del ancho) con Nori; a
     * la derecha, «1 de 3» y hasta 4 hábitos de hoy, cada uno con su casilla (✓ si
     * está hecho) y su nombre en una línea. Sin hábitos, la frase de hoy.
     */
    @Composable
    private fun DisenoCuatroDos(
        dibujo: Bitmap?,
        cuarto: Bitmap?,
        ancho: Dp,
        colorFondo: Int,
        pintado: Pintado,
        sinSesion: Boolean,
        textoSinSesion: String,
        margen: Dp,
        colorTexto: Int,
        colorTextoSuave: Int,
        colorHecho: Int,
    ) {
        val anchoRincon = ancho * FRACCION_RINCON
        Row(modifier = GlanceModifier.fillMaxSize()) {
            Box(
                modifier = GlanceModifier.width(anchoRincon).fillMaxHeight(),
                contentAlignment = Alignment.BottomCenter,
            ) {
                cuarto?.let {
                    Image(
                        provider = ImageProvider(it),
                        contentDescription = null,
                        modifier = GlanceModifier
                            .fillMaxSize()
                            .cornerRadius(android.R.dimen.system_app_widget_background_radius),
                        contentScale = ContentScale.Crop,
                    )
                }
                Box(
                    modifier = GlanceModifier.fillMaxSize().padding(margen),
                    contentAlignment = Alignment.BottomCenter,
                ) {
                    Nori(dibujo, GlanceModifier.fillMaxHeight().width(anchoRincon - margen * 2))
                }
            }
            Column(
                modifier = GlanceModifier.defaultWeight().fillMaxHeight().padding(
                    start = ESPACIO,
                    end = ESPACIO,
                    top = margen * 2,
                    bottom = margen * 2,
                ),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.Start,
            ) {
                if (sinSesion) {
                    Text(
                        text = textoSinSesion,
                        style = TextStyle(
                            color = ColorProvider(Color(colorTexto)),
                            fontSize = EstiloWidget.LETRA_PEQUENA_SP.sp,
                        ),
                        maxLines = 3,
                    )
                    return@Column
                }
                pintado.textoProgresoCorto?.let {
                    Text(
                        text = it,
                        style = TextStyle(
                            color = ColorProvider(Color(colorTexto)),
                            fontSize = EstiloWidget.LETRA_GRANDE_SP.sp,
                            fontWeight = FontWeight.Bold,
                        ),
                        maxLines = 1,
                    )
                }
                if (pintado.habitos.isEmpty()) {
                    pintado.frase?.let {
                        Spacer(modifier = GlanceModifier.height(4.dp))
                        Text(
                            text = it,
                            style = TextStyle(
                                color = ColorProvider(Color(colorTextoSuave)),
                                fontSize = EstiloWidget.LETRA_PEQUENA_SP.sp,
                            ),
                            maxLines = 3,
                        )
                    }
                } else {
                    Spacer(modifier = GlanceModifier.height(4.dp))
                    pintado.habitos.forEach { h ->
                        FilaHabito(h, colorFondo, colorTexto, colorTextoSuave, colorHecho)
                    }
                }
            }
        }
    }

    /**
     * Un hábito: la casilla redonda (llena en el color de lo hecho y con el check
     * dibujado si está hecho; un aro si no) y su nombre en una línea, con puntos
     * suspensivos. Hecho, el nombre va tachado y más suave, como en la app.
     */
    @Composable
    private fun FilaHabito(h: HabitoWidget, colorFondo: Int, colorTexto: Int, colorTextoSuave: Int, colorHecho: Int) {
        Row(
            modifier = GlanceModifier.fillMaxWidth().padding(vertical = 2.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Box(
                modifier = GlanceModifier.size(EstiloWidget.CASILLA_DP.dp),
                contentAlignment = Alignment.Center,
            ) {
                if (h.hecho) {
                    Image(
                        provider = ImageProvider(R.drawable.widget_casilla_llena),
                        contentDescription = null,
                        modifier = GlanceModifier.fillMaxSize(),
                        colorFilter = ColorFilter.tint(ColorProvider(Color(colorHecho))),
                    )
                    Image(
                        provider = ImageProvider(R.drawable.widget_check),
                        contentDescription = null,
                        modifier = GlanceModifier.fillMaxSize(),
                        colorFilter = ColorFilter.tint(ColorProvider(Color(colorFondo))),
                    )
                } else {
                    Image(
                        provider = ImageProvider(R.drawable.widget_casilla_aro),
                        contentDescription = null,
                        modifier = GlanceModifier.fillMaxSize(),
                        colorFilter = ColorFilter.tint(ColorProvider(Color(colorTextoSuave))),
                    )
                }
            }
            Spacer(modifier = GlanceModifier.width(8.dp))
            Text(
                text = h.nombre,
                modifier = GlanceModifier.fillMaxWidth(),
                style = TextStyle(
                    color = ColorProvider(Color(if (h.hecho) colorTextoSuave else colorTexto)),
                    fontSize = EstiloWidget.LETRA_PEQUENA_SP.sp,
                    textDecoration = if (h.hecho) TextDecoration.LineThrough else TextDecoration.None,
                ),
                maxLines = 1,
            )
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
     * Neotokyo+: un filo de neón fino ([EstiloWidget.FILO_NEON_DP]) en el color de
     * acento al [EstiloWidget.ALFA_FILO_NEON], con las esquinas cortadas en
     * diagonal. Los lados son franjas (no se estiran de grosor) y las esquinas son
     * diagonales de tamaño fijo, así que el corte no crece con el widget.
     */
    @Composable
    private fun MarcoNeon(color: Int) {
        val acento = Color(Anillo.conOpacidad(color, EstiloWidget.ALFA_FILO_NEON))
        val tinte = ColorFilter.tint(ColorProvider(acento))
        val filo = EstiloWidget.FILO_NEON_DP.dp
        Franja(Alignment.TopStart, GlanceModifier.fillMaxWidth().height(filo).padding(horizontal = 10.dp), acento)
        Franja(Alignment.BottomStart, GlanceModifier.fillMaxWidth().height(filo).padding(horizontal = 10.dp), acento)
        Franja(Alignment.TopStart, GlanceModifier.fillMaxHeight().width(filo).padding(vertical = 10.dp), acento)
        Franja(Alignment.TopEnd, GlanceModifier.fillMaxHeight().width(filo).padding(vertical = 10.dp), acento)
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
            rutaCuarto = prefs.getString(CLAVE_IMAGEN_CUARTO, null),
            habitosHoy = prefs.getString(CLAVE_HABITOS_HOY, null),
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
        const val CLAVE_IMAGEN_CUARTO = "nori_imagen_cuarto"
        const val CLAVE_HABITOS_HOY = "nori_habitos_hoy"
        const val CLAVE_COLOR_FONDO = "nori_color_fondo"
        const val CLAVE_COLOR_TEXTO = "nori_color_texto"
        const val CLAVE_COLOR_ACENTO = "nori_color_acento"
        const val CLAVE_COLOR_TEXTO_SUAVE = "nori_color_texto_suave"
        const val CLAVE_COLOR_EXITO = "nori_color_exito"

        // Colores de la identidad si la app aún no los ha dado: el de la marca.
        const val COLOR_FONDO_POR_DEFECTO = 0xFF0A1628.toInt()
        const val COLOR_TEXTO_POR_DEFECTO = 0xFFF5F5F5.toInt()
        const val COLOR_ACENTO_POR_DEFECTO = 0xFF27C76F.toInt()
        const val COLOR_TEXTO_SUAVE_POR_DEFECTO = 0xFFAAB4C3.toInt()

        /** Margen de Nori y del texto en 2×1 y 4×2, y en 2×2. */
        val MARGEN_FINO = 4.dp
        val MARGEN_GRANDE = 8.dp
        val ESPACIO = 12.dp
        val ANCHO_TEXTO_SIN_CIFRAS = 60.dp

        /** El velo del color de fondo sobre el cuarto del 2×1: el 55 %. */
        const val ALFA_VELO = 0.55f

        /** El rincón del cuarto en 4×2: el 42 % del ancho. */
        const val FRACCION_RINCON = 0.42f

        /** Con el anillo al lado, Nori ocupa esta parte del alto disponible. */
        const val FRACCION_NORI_CON_ANILLO = 0.80f

        /** Alfa por encima del cual un píxel cuenta como dibujo (no como margen). */
        const val UMBRAL_ALFA = 8

        // Las rutas de los dibujos son relativas a packages/norday_flutter_core/.
        const val PAQUETE_CORE = "norday_flutter_core"
    }
}

/** Los tres diseños: un widget y un receptor por cada uno (T-166). */
enum class Diseno {
    /** 2×1 («Nori pequeño»). */
    DOS_UNO,

    /** 2×2 («Nori»). */
    DOS_DOS,

    /** 4×2 («Nori y tus hábitos»). */
    CUATRO_DOS,
}
