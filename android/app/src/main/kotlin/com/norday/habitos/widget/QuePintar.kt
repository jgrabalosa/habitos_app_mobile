package com.norday.habitos.widget

import java.time.LocalDate
import java.time.format.DateTimeParseException

/**
 * Qué pinta el widget de Nori (T-009b). Función pura: recibe lo que dejó la
 * app en el almacén del widget y el día de hoy, y devuelve lo que se pinta.
 * No sabe nada de Android: se prueba con tests JVM.
 *
 * Contrato de claves: docs/funcionamiento/widget-nori.md, en el paquete del core.
 */

enum class EstadoWidget { SIN_SESION, CON_SESION }

/**
 * El fondo propio de cada identidad (T-009d). LISO: el color de fondo de
 * siempre. Los demás llevan un rasgo de su mundo encima del color.
 */
enum class FondoWidget { LISO, PROFUNDIDAD, NEOTOKYO, DULCE }

/** Lo que el widget pinta. El texto sin sesión lo pone Android (R.string). */
data class Pintado(
    val estado: EstadoWidget,
    /** El fondo que toca: LISO sin sesión o con una identidad desconocida. */
    val fondo: FondoWidget,
    val animo: String,
    /**
     * Ruta de Nori vestida (PNG absoluto, nori_imagen_<ánimo>). Null si no toca:
     * sin clave o con otra fase que la del dibujo. Quien pinta la prueba primero.
     */
    val rutaFichero: String?,
    /** Ruta del dibujo sin prendas (asset), relativa a packages/norday_flutter_core/. */
    val rutaDibujo: String,
    /** Hay cifras de hoy: total > 0 y el progreso es de hoy. */
    val hayCifras: Boolean,
    val hechos: Int,
    val total: Int,
    /** De 0 a 1. */
    val avance: Float,
    val frase: String?,
    /** Nombre de Nori, o null si no tiene. */
    val nombre: String?,
    val textoProgreso: String?,
    /** El progreso corto del tamaño 2×1 («3 de 5»). Cae al progreso normal si falta. */
    val textoProgresoCorto: String?,
    val textoAccesible: String?,
    /**
     * Ruta absoluta del PNG del cuarto (nori_imagen_cuarto, T-166), o null si no
     * hay: entonces el fondo es el de la identidad. Quien pinta la prueba primero.
     */
    val rutaCuarto: String? = null,
    /** Hasta [MAX_HABITOS] hábitos de hoy (nori_habitos_hoy). Vacío sin ellos o si no son de hoy. */
    val habitos: List<HabitoWidget> = emptyList(),
    /** Ruta absoluta de Nori vestida con el ánimo `exultante`, si vale para la fase (T-249). */
    val rutaFicheroExultante: String? = null,
    /** Ruta del asset de `exultante`, relativa a packages/norday_flutter_core/ (T-249). */
    val rutaDibujoExultante: String? = null,
) {
    /** Todo hecho hoy: hay cifras y se han hecho todos. */
    val todoHecho: Boolean
        get() = hayCifras && hechos >= total

    /** El arco del anillo, en grados (0 a 360): lo hecho de hoy. 0 sin cifras (0/0). */
    val barridoAnillo: Float
        get() = if (hayCifras) avance.coerceIn(0f, 1f) * 360f else 0f

    /** «1/3», dentro del anillo del 2×2. Sin idioma: son solo cifras. Null sin cifras de hoy. */
    val cifras: String?
        get() = if (hayCifras) "$hechos/$total" else null

    /** «1 / 3», grande, en el 2×1. Null sin cifras de hoy. */
    val cifrasEspaciadas: String?
        get() = if (hayCifras) "$hechos / $total" else null

    /** TalkBack, en 4×2: el texto accesible y, a continuación, los hábitos con su estado. */
    fun descripcionConHabitos(hecho: String, pendiente: String): String? {
        val base = textoAccesible ?: frase
        if (habitos.isEmpty()) return base
        val lista = habitos.joinToString(". ") { "${it.nombre}: ${if (it.hecho) hecho else pendiente}" }
        return if (base.isNullOrBlank()) lista else "${base.trimEnd('.', ' ')}. $lista"
    }
}

/**
 * Un hábito de hoy en el widget: el nombre que se ve y si está hecho. Desde T-249
 * también el [id] (clave `i`), si un toque lo marca ([tocable], `t`) y, en un
 * diario de veces, [completados] y [meta] (`c` y `m`) para el aro a medias. Un
 * JSON anterior no los trae: quedan null / `false`.
 */
data class HabitoWidget(
    val nombre: String,
    val hecho: Boolean,
    val id: Long? = null,
    val tocable: Boolean = false,
    val completados: Int? = null,
    val meta: Int? = null,
) {
    /** Cómo se dibuja su casilla: hecho, a medias (`0 < c < m`) o pendiente. */
    val estadoCasilla: EstadoCasilla
        get() = when {
            hecho -> EstadoCasilla.HECHO
            completados != null && meta != null && completados > 0 && completados < meta ->
                EstadoCasilla.A_MEDIAS
            else -> EstadoCasilla.PENDIENTE
        }

    /** «1/3» a la derecha de la fila, si lleva `completados` y `meta`. */
    val textoCifras: String?
        get() = if (completados != null && meta != null) "$completados/$meta" else null
}

/** Los tres aspectos de la casilla de un hábito del 4×2 (T-249). */
enum class EstadoCasilla { PENDIENTE, A_MEDIAS, HECHO }

/** Lo que hay en el almacén del widget, ya leído. Las claves, sin el prefijo de Android. */
data class DatosWidget(
    val sesion: Boolean,
    /** nori_fecha: el día al que se refiere nori_animo. */
    val fecha: String?,
    /** nori_fase: HUEVO, CRIA o ADULTO. Sin campo, se trata como HUEVO. */
    val fase: String?,
    /** nori_animo. */
    val animo: String?,
    /** nori_animos_siguientes: JSON tal cual. */
    val animosSiguientes: String?,
    val hechos: Int?,
    val total: Int?,
    val avance: Double?,
    /** nori_progreso_fecha: el día al que pertenecen hechos y total. */
    val progresoFecha: String?,
    /** nori_asset_dormida, nori_asset_feliz…: ruta del dibujo por ánimo. */
    val rutasDibujo: Map<String, String>,
    /** nori_frase_* y nori_texto_*, ya en el idioma de la app. */
    val textos: Map<String, String>,
    /** nori_identidad: el código de la identidad equipada (TEMA_PROFUNDIDAD…). */
    val identidad: String? = null,
    /** nori_nombre: el nombre de Nori, o vacío. */
    val nombre: String? = null,
    /** nori_imagen_dormida, nori_imagen_feliz…: ruta absoluta de Nori vestida, por ánimo. */
    val rutasImagen: Map<String, String> = emptyMap(),
    /** nori_imagen_fase: la fase con la que se dibujaron los PNG vestidos. */
    val imagenFase: String? = null,
    /** nori_imagen_cuarto: ruta absoluta del PNG del cuarto, o null. */
    val rutaCuarto: String? = null,
    /** nori_habitos_hoy: JSON `[{"n":"Leer","h":true}, …]` tal cual. */
    val habitosHoy: String? = null,
)

/** Las medidas y el color de «hecho» del widget (T-196), aquí para poder probarlas sin Android. */
object EstiloWidget {
    /// El tamaño de letra grande: cifras, progreso del 4×2 y anillo.
    const val LETRA_GRANDE_SP = 16f

    /// El titular de la cabecera del 4×2 («1 de 5», «¡Todo hecho!»): un paso más.
    const val LETRA_CABECERA_SP = LETRA_GRANDE_SP + 1f

    /// El nombre de cada hábito del 4×2.
    const val LETRA_HABITO_SP = 14f

    /// El tamaño de letra pequeño: frases, nombres, «hoy» y textos sin cifras.
    const val LETRA_PEQUENA_SP = 12f

    /// Dentro del anillo del 2×2 (T-247): las cifras y, debajo, «hoy».
    const val LETRA_ANILLO_SP = 15f
    const val LETRA_ANILLO_HOY_SP = 10.5f

    /// El lado de la casilla redonda de cada hábito del 4×2 (T-249: 20) y su aro.
    const val CASILLA_DP = 20f
    const val CASILLA_ARO_DP = 2f

    /// El alto mínimo de una fila de hábito del 4×2.
    const val FILA_HABITO_DP = 31f

    /// El grosor del filo de Neotokyo+.
    const val FILO_NEON_DP = 1f

    /// La opacidad del filo de Neotokyo+ (más suave que el color pleno).
    const val ALFA_FILO_NEON = 0.7f

    /// El color de lo hecho: `success` si el core lo manda (`nori_color_exito`); si no, el acento.
    fun colorHecho(colorExito: Int?, colorAcento: Int): Int = colorExito ?: colorAcento
}

object QuePintar {

    /** El ánimo que se usa cuando no hay otro. Nunca dar por hecho que Nori está contenta. */
    const val ANIMO_POR_DEFECTO = "dormida"

    /** El huevo dormido: lo que sale sin sesión y cuando no hay dibujo. */
    const val RUTA_HUEVO_DORMIDO = "assets/mascota/Nori_huevo_dormido.png"

    /** Los hábitos que lleva el widget 4×2 (T-249: una lista que se desplaza). */
    const val MAX_HABITOS = 20

    private val ANIMOS =setOf("dormida", "feliz", "exultante", "triste")

    /** Un elemento de nori_animos_siguientes: el ánimo que el backend dejó para un día. */
    internal data class DiaSiguiente(val fecha: LocalDate, val animo: String)

    fun calcular(datos: DatosWidget, hoy: LocalDate): Pintado {
        if (!datos.sesion) {
            return Pintado(
                estado = EstadoWidget.SIN_SESION,
                fondo = FondoWidget.LISO,
                animo = ANIMO_POR_DEFECTO,
                rutaFichero = null,
                rutaDibujo = RUTA_HUEVO_DORMIDO,
                hayCifras = false,
                hechos = 0,
                total = 0,
                avance = 0f,
                frase = null,
                nombre = null,
                textoProgreso = null,
                textoProgresoCorto = null,
                textoAccesible = null,
            )
        }

        val animo = animoDeHoy(datos, hoy)
        val esHuevo = datos.fase.isNullOrBlank() || datos.fase == "HUEVO"
        val frase = datos.textos[if (esHuevo) CLAVE_FRASE_HUEVO else "nori_frase_$animo"]
        val rutaDibujo = datos.rutasDibujo["nori_asset_$animo"] ?: RUTA_HUEVO_DORMIDO
        // El PNG vestido solo vale si se dibujó con la fase de la última lectura.
        val faseActual = if (esHuevo) "HUEVO" else datos.fase
        val rutaFichero = if (datos.imagenFase == faseActual) {
            datos.rutasImagen["nori_imagen_$animo"]
        } else {
            null
        }

        val progresoDeHoy = parseFecha(datos.progresoFecha) == hoy
        val total = if (progresoDeHoy) datos.total ?: 0 else 0
        val hechos = if (progresoDeHoy) datos.hechos ?: 0 else 0
        val hayCifras = progresoDeHoy && total > 0
        val avance = if (hayCifras) {
            (datos.avance ?: hechos.toDouble() / total).coerceIn(0.0, 1.0).toFloat()
        } else {
            0f
        }

        val textoProgreso = when {
            !progresoDeHoy -> datos.textos[CLAVE_TEXTO_EMPIEZA]
            total <= 0 -> null
            hechos >= total -> datos.textos[CLAVE_TEXTO_TODO_HECHO]
                ?: textoConCifras(datos, CLAVE_TEXTO_PROGRESO, hechos, total)
            else -> textoConCifras(datos, CLAVE_TEXTO_PROGRESO, hechos, total)
        }

        val textoAccesible = datos.textos[CLAVE_TEXTO_ACCESIBLE]?.let {
            it.replace("{frase}", frase ?: "")
                .replace("{hechos}", hechos.toString())
                .replace("{total}", total.toString())
        }

        val textoProgresoCorto = if (hayCifras) {
            textoConCifras(datos, CLAVE_TEXTO_PROGRESO_CORTO, hechos, total) ?: textoProgreso
        } else {
            textoProgreso
        }

        return Pintado(
            estado = EstadoWidget.CON_SESION,
            fondo = fondoPara(datos.identidad),
            animo = animo,
            rutaFichero = rutaFichero,
            rutaDibujo = rutaDibujo,
            hayCifras = hayCifras,
            hechos = hechos,
            total = total,
            avance = avance,
            frase = frase,
            nombre = datos.nombre?.takeIf { it.isNotBlank() },
            textoProgreso = textoProgreso,
            textoProgresoCorto = textoProgresoCorto,
            textoAccesible = textoAccesible,
            rutaCuarto = datos.rutaCuarto?.takeIf { it.isNotBlank() },
            // Los hábitos son del día de nori_progreso_fecha: de otro día, no se enseñan.
            habitos = if (progresoDeHoy) parsearHabitos(datos.habitosHoy) else emptyList(),
            rutaFicheroExultante = if (datos.imagenFase == faseActual) {
                datos.rutasImagen["nori_imagen_exultante"]
            } else {
                null
            },
            rutaDibujoExultante = datos.rutasDibujo["nori_asset_exultante"],
        )
    }

    /**
     * Lee nori_habitos_hoy. Vacío si falta o está roto; las entradas que no
     * encajan (sin `n` o sin `h`) se saltan. Los no hechos van primero y luego los
     * hechos, **conservando el orden relativo** del JSON; como mucho [MAX_HABITOS].
     * Los campos `i`, `t`, `c` y `m` son opcionales (un JSON anterior no los trae).
     */
    internal fun parsearHabitos(json: String?): List<HabitoWidget> {
        if (json.isNullOrBlank()) return emptyList()
        val todos = OBJETO_HABITO.findAll(json).mapNotNull { objeto ->
            val cuerpo = objeto.groupValues[1]
            val n = NOMBRE.find(cuerpo) ?: return@mapNotNull null
            val nombre = desescapar(n.groupValues[1]).trim()
            // Sin el nombre delante, para que un texto con forma de campo no se lea como tal.
            val resto = cuerpo.removeRange(n.range)
            val hecho = HECHO.find(resto)?.groupValues?.get(1) ?: return@mapNotNull null
            if (nombre.isEmpty()) return@mapNotNull null
            HabitoWidget(
                nombre = nombre,
                hecho = hecho == "true",
                id = ID.find(resto)?.groupValues?.get(1)?.toLongOrNull(),
                tocable = TOCABLE.find(resto)?.groupValues?.get(1) == "true",
                completados = COMPLETADOS.find(resto)?.groupValues?.get(1)?.toIntOrNull(),
                meta = META.find(resto)?.groupValues?.get(1)?.toIntOrNull(),
            )
        }.toList()
        return (todos.filter { !it.hecho } + todos.filter { it.hecho }).take(MAX_HABITOS)
    }

    /** Deshace los escapes de una cadena JSON (`\"`, `\\`, `\n`, `\uXXXX`…). */
    private fun desescapar(texto: String): String {
        if ('\\' !in texto) return texto
        val salida = StringBuilder()
        var i = 0
        while (i < texto.length) {
            val c = texto[i]
            if (c != '\\' || i + 1 >= texto.length) {
                salida.append(c)
                i++
                continue
            }
            when (val e = texto[i + 1]) {
                'n', 'r', 't' -> { salida.append(' '); i += 2 }
                'b', 'f' -> i += 2
                'u' -> {
                    val cod = if (i + 6 <= texto.length) texto.substring(i + 2, i + 6).toIntOrNull(16) else null
                    if (cod != null) {
                        salida.append(cod.toChar())
                        i += 6
                    } else {
                        salida.append(e)
                        i += 2
                    }
                }
                else -> { salida.append(e); i += 2 }
            }
        }
        return salida.toString()
    }

    /**
     * El fondo de una identidad. Un código desconocido, o ninguno, es LISO.
     * La identidad se mira solo con sesión (lo decide [calcular]).
     */
    internal fun fondoPara(identidad: String?): FondoWidget = when (identidad) {
        "TEMA_PROFUNDIDAD" -> FondoWidget.PROFUNDIDAD
        "TEMA_NEOTOKYO_PLUS" -> FondoWidget.NEOTOKYO
        "TEMA_DULCE" -> FondoWidget.DULCE
        else -> FondoWidget.LISO
    }

    /**
     * El ánimo de hoy. Si nori_fecha es hoy (o posterior), el guardado. Si es
     * anterior o ilegible (la app no se ha abierto desde el cambio de día), el
     * de hoy en nori_animos_siguientes: la entrada con la fecha de hoy, la
     * última si hoy ya pasó de la lista, y dormida si no hay nada que valga.
     */
    internal fun animoDeHoy(datos: DatosWidget, hoy: LocalDate): String {
        val fecha = parseFecha(datos.fecha)
        if (fecha != null && !fecha.isBefore(hoy)) {
            return animoValido(datos.animo)
        }
        val lista = parsearSiguientes(datos.animosSiguientes) ?: return ANIMO_POR_DEFECTO
        if (lista.isEmpty()) return ANIMO_POR_DEFECTO
        lista.firstOrNull { it.fecha == hoy }?.let { return it.animo }
        if (hoy.isAfter(lista.last().fecha)) return lista.last().animo
        return ANIMO_POR_DEFECTO
    }

    /** Un texto de progreso con {hechos} y {total} sustituidos. Null si no hay plantilla. */
    private fun textoConCifras(datos: DatosWidget, clave: String, hechos: Int, total: Int): String? =
        datos.textos[clave]
            ?.replace("{hechos}", hechos.toString())
            ?.replace("{total}", total.toString())

    private fun animoValido(animo: String?): String =
        if (animo != null && animo in ANIMOS) animo else ANIMO_POR_DEFECTO

    private fun parseFecha(texto: String?): LocalDate? {
        if (texto == null) return null
        return try {
            LocalDate.parse(texto)
        } catch (e: DateTimeParseException) {
            null
        }
    }

    /**
     * Lee nori_animos_siguientes. Null si el JSON está roto (la forma no es
     * `[{"fecha":"…","animo":"…"}, …]`). Las entradas sin fecha legible se
     * saltan; un ánimo desconocido cae a dormida.
     */
    internal fun parsearSiguientes(json: String?): List<DiaSiguiente>? {
        if (json == null) return emptyList()
        if (!ESTRUCTURA.matches(json)) return null
        return OBJETO.findAll(json).mapNotNull { objeto ->
            val pares = PAR.findAll(objeto.groupValues[1])
                .associate { it.groupValues[1] to it.groupValues[2] }
            val fecha = parseFecha(pares["fecha"]) ?: return@mapNotNull null
            val animo = pares["animo"] ?: return@mapNotNull null
            DiaSiguiente(fecha, animoValido(animo))
        }.toList()
    }

    private const val CLAVE_FRASE_HUEVO = "nori_frase_huevo"
    private const val CLAVE_TEXTO_EMPIEZA = "nori_texto_empieza"
    private const val CLAVE_TEXTO_TODO_HECHO = "nori_texto_todo_hecho"
    private const val CLAVE_TEXTO_PROGRESO = "nori_texto_progreso"
    private const val CLAVE_TEXTO_PROGRESO_CORTO = "nori_texto_progreso_corto"
    private const val CLAVE_TEXTO_ACCESIBLE = "nori_texto_accesible"

    /** Una lista de objetos planos, sin anidar: lo que manda el backend. */
    private val ESTRUCTURA = Regex(
        "\\s*\\[\\s*(\\{[^{}]*\\}(\\s*,\\s*\\{[^{}]*\\})*)?\\s*\\]\\s*"
    )
    private val OBJETO = Regex("\\{([^{}]*)\\}")

    /**
     * Un objeto de nori_habitos_hoy, `{"n": "Leer", "h": true, "i": 7, …}`: el cuerpo
     * admite cadenas con comillas escapadas y llaves dentro.
     */
    private val OBJETO_HABITO = Regex("\\{((?:[^{}\"]|\"(?:[^\"\\\\]|\\\\.)*\")*)\\}")
    private val NOMBRE = Regex("\"n\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)*)\"")
    private val HECHO = Regex("\"h\"\\s*:\\s*(true|false)")
    private val ID = Regex("\"i\"\\s*:\\s*(\\d+)")
    private val TOCABLE = Regex("\"t\"\\s*:\\s*(true|false)")
    private val COMPLETADOS = Regex("\"c\"\\s*:\\s*(\\d+)")
    private val META = Regex("\"m\"\\s*:\\s*(\\d+)")
    private val PAR = Regex("\"(\\w+)\"\\s*:\\s*\"([^\"]*)\"")
}
