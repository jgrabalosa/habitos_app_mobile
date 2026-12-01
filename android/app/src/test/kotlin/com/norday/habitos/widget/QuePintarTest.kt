package com.norday.habitos.widget

import java.time.LocalDate
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Lógica del widget de Nori (T-009b). Sin Android: JVM puro. */
class QuePintarTest {

    private val hoy: LocalDate = LocalDate.of(2026, 12, 2)
    private val ayer: LocalDate = hoy.minusDays(1)

    private val textos = mapOf(
        "nori_frase_dormida" to "Estoy dormida",
        "nori_frase_feliz" to "Estoy feliz",
        "nori_frase_exultante" to "¡Estoy exultante!",
        "nori_frase_triste" to "Estoy triste",
        "nori_frase_huevo" to "Aún no he nacido",
        "nori_texto_empieza" to "Empieza cuando quieras",
        "nori_texto_todo_hecho" to "¡Todo hecho!",
        "nori_texto_progreso" to "{hechos} de {total} hoy",
        "nori_texto_progreso_corto" to "{hechos} de {total}",
        "nori_texto_accesible" to "{frase}. {hechos} de {total}.",
    )

    private val rutasVestido = mapOf(
        "nori_imagen_dormida" to "/data/user/0/app/files/widget_nori/nori_dormida.png",
        "nori_imagen_feliz" to "/data/user/0/app/files/widget_nori/nori_feliz.png",
        "nori_imagen_exultante" to "/data/user/0/app/files/widget_nori/nori_exultante.png",
        "nori_imagen_triste" to "/data/user/0/app/files/widget_nori/nori_triste.png",
    )

    private val rutas = mapOf(
        "nori_asset_dormida" to "assets/mascota/Nori_cria_dormido.png",
        "nori_asset_feliz" to "assets/mascota/Nori_cria_sonriente.png",
        "nori_asset_exultante" to "assets/mascota/Nori_cria_exultante.png",
        "nori_asset_triste" to "assets/mascota/Nori_cria_triste.png",
    )

    private fun datos(
        sesion: Boolean = true,
        fecha: String? = hoy.toString(),
        fase: String? = "CRIA",
        animo: String? = "feliz",
        siguientes: String? = null,
        hechos: Int? = 2,
        total: Int? = 4,
        avance: Double? = 0.5,
        progresoFecha: String? = hoy.toString(),
        textos: Map<String, String> = this.textos,
        identidad: String? = null,
        rutasImagen: Map<String, String> = rutasVestido,
        imagenFase: String? = "CRIA",
        nombre: String? = null,
    ) = DatosWidget(
        sesion = sesion,
        fecha = fecha,
        fase = fase,
        animo = animo,
        animosSiguientes = siguientes,
        hechos = hechos,
        total = total,
        avance = avance,
        progresoFecha = progresoFecha,
        rutasDibujo = rutas,
        textos = textos,
        identidad = identidad,
        nombre = nombre,
        rutasImagen = rutasImagen,
        imagenFase = imagenFase,
    )

    private val lista7 = """
        [
          {"fecha":"2026-12-03","animo":"triste"},
          {"fecha":"2026-12-04","animo":"exultante"},
          {"fecha":"2026-12-05","animo":"feliz"}
        ]
    """.trimIndent()

    // ── Sin sesión ──────────────────────────────────────────

    @Test
    fun sinSesion_sale_el_huevo_y_sin_cifras() {
        val p = QuePintar.calcular(datos(sesion = false), hoy)
        assertEquals(EstadoWidget.SIN_SESION, p.estado)
        assertEquals(QuePintar.RUTA_HUEVO_DORMIDO, p.rutaDibujo)
        assertFalse(p.hayCifras)
        assertNull(p.frase)
        assertNull(p.textoProgreso)
    }

    // ── Mismo día ──────────────────────────────────────────

    @Test
    fun mismoDia_usa_el_animo_guardado_y_su_frase() {
        val p = QuePintar.calcular(datos(animo = "exultante"), hoy)
        assertEquals("exultante", p.animo)
        assertEquals("¡Estoy exultante!", p.frase)
        assertEquals("assets/mascota/Nori_cria_exultante.png", p.rutaDibujo)
    }

    @Test
    fun mismoDia_con_progreso_de_hoy_da_cifras_y_barra() {
        val p = QuePintar.calcular(datos(hechos = 2, total = 4, avance = 0.5), hoy)
        assertTrue(p.hayCifras)
        assertEquals(2, p.hechos)
        assertEquals(4, p.total)
        assertEquals(0.5f, p.avance, 0f)
        assertEquals("2 de 4 hoy", p.textoProgreso)
    }

    @Test
    fun faseHuevo_siempre_usa_la_frase_de_huevo() {
        val p = QuePintar.calcular(datos(fase = "HUEVO", animo = "feliz"), hoy)
        assertEquals("Aún no he nacido", p.frase)
    }

    @Test
    fun sinCampoDeFase_se_trata_como_huevo() {
        val p = QuePintar.calcular(datos(fase = null, animo = "feliz"), hoy)
        assertEquals("Aún no he nacido", p.frase)
    }

    // ── Día nuevo sin abrir la app ─────────────────────────

    @Test
    fun diaNuevo_toma_el_animo_de_hoy_de_la_lista() {
        val p = QuePintar.calcular(
            datos(fecha = ayer.toString(), animo = "feliz", siguientes = """
                [{"fecha":"2026-12-02","animo":"exultante"},{"fecha":"2026-12-03","animo":"triste"}]
            """.trimIndent(), progresoFecha = ayer.toString()),
            hoy,
        )
        assertEquals("exultante", p.animo)
        assertEquals("¡Estoy exultante!", p.frase)
    }

    @Test
    fun diaNuevo_sin_progreso_de_hoy_da_barra_vacia_y_empieza() {
        val p = QuePintar.calcular(
            datos(fecha = ayer.toString(), siguientes = lista7, progresoFecha = ayer.toString()),
            hoy,
        )
        assertFalse(p.hayCifras)
        assertEquals(0, p.hechos)
        assertEquals(0, p.total)
        assertEquals(0f, p.avance, 0f)
        assertEquals("Empieza cuando quieras", p.textoProgreso)
    }

    @Test
    fun masAlla_de_la_lista_toma_la_ultima_entrada() {
        val tarde = hoy.plusDays(10)
        val p = QuePintar.calcular(
            datos(fecha = ayer.toString(), siguientes = lista7, progresoFecha = ayer.toString()),
            tarde,
        )
        assertEquals("feliz", p.animo)
    }

    @Test
    fun listaVacia_da_dormida() {
        val p = QuePintar.calcular(
            datos(fecha = ayer.toString(), siguientes = "[]", progresoFecha = ayer.toString()),
            hoy,
        )
        assertEquals("dormida", p.animo)
    }

    @Test
    fun jsonRoto_da_dormida_sin_romper() {
        val p = QuePintar.calcular(
            datos(fecha = ayer.toString(), siguientes = """[{"fecha":"2026-12-02","animo":""", progresoFecha = ayer.toString()),
            hoy,
        )
        assertEquals("dormida", p.animo)
        assertEquals("assets/mascota/Nori_cria_dormido.png", p.rutaDibujo)
    }

    @Test
    fun jsonQueNoEsUnaLista_da_dormida() {
        val p = QuePintar.calcular(
            datos(fecha = ayer.toString(), siguientes = """{"fecha":"2026-12-02","animo":"feliz"}""", progresoFecha = ayer.toString()),
            hoy,
        )
        assertEquals("dormida", p.animo)
    }

    @Test
    fun fechaDeHoyNoEnLista_antes_de_la_primera_da_dormida() {
        val p = QuePintar.calcular(
            datos(fecha = ayer.toString(), siguientes = """[{"fecha":"2026-12-09","animo":"feliz"}]""", progresoFecha = ayer.toString()),
            hoy,
        )
        assertEquals("dormida", p.animo)
    }

    // ── Progreso con su propia fecha ───────────────────────

    @Test
    fun progresoDeAyer_con_animoDeHoy_no_da_cifras() {
        val p = QuePintar.calcular(
            datos(fecha = hoy.toString(), animo = "feliz", hechos = 3, total = 4, progresoFecha = ayer.toString()),
            hoy,
        )
        assertEquals("feliz", p.animo)
        assertFalse(p.hayCifras)
        assertEquals(0, p.hechos)
        assertEquals(0, p.total)
        assertEquals(0f, p.avance, 0f)
        assertEquals("Empieza cuando quieras", p.textoProgreso)
    }

    // ── Total 0 y todo hecho ───────────────────────────────

    @Test
    fun total_cero_da_nori_y_frase_sin_barra_ni_cifras() {
        val p = QuePintar.calcular(datos(hechos = 0, total = 0), hoy)
        assertEquals("feliz", p.animo)
        assertEquals("Estoy feliz", p.frase)
        assertFalse(p.hayCifras)
        assertNull(p.textoProgreso)
    }

    @Test
    fun todoHecho_da_el_texto_de_todo_hecho() {
        val p = QuePintar.calcular(datos(hechos = 4, total = 4, avance = 1.0), hoy)
        assertTrue(p.hayCifras)
        assertEquals(1.0f, p.avance, 0f)
        assertEquals("¡Todo hecho!", p.textoProgreso)
    }

    @Test
    fun todoHecho_sin_texto_cae_al_progreso_con_cifras() {
        val sinTodo = textos - "nori_texto_todo_hecho"
        val p = QuePintar.calcular(datos(hechos = 4, total = 4, textos = sinTodo), hoy)
        assertEquals("4 de 4 hoy", p.textoProgreso)
    }

    // ── Marcadores ─────────────────────────────────────────

    @Test
    fun textoAccesible_sustituye_frase_hechos_y_total() {
        val p = QuePintar.calcular(datos(animo = "feliz", hechos = 1, total = 3), hoy)
        assertEquals("Estoy feliz. 1 de 3.", p.textoAccesible)
    }

    @Test
    fun avance_se_recorta_entre_0_y_1() {
        val p = QuePintar.calcular(datos(hechos = 9, total = 4, avance = 3.0), hoy)
        assertEquals(1.0f, p.avance, 0f)
    }

    @Test
    fun animoDesconocido_cae_a_dormida() {
        val p = QuePintar.calcular(datos(animo = "rara"), hoy)
        assertEquals("dormida", p.animo)
    }

    // ── Fondo de la identidad (T-009d) ─────────────────────

    @Test
    fun cada_identidad_tiene_su_fondo() {
        assertEquals(FondoWidget.PROFUNDIDAD, QuePintar.fondoPara("TEMA_PROFUNDIDAD"))
        assertEquals(FondoWidget.NEOTOKYO, QuePintar.fondoPara("TEMA_NEOTOKYO_PLUS"))
        assertEquals(FondoWidget.DULCE, QuePintar.fondoPara("TEMA_DULCE"))
    }

    @Test
    fun identidadDesconocida_o_ausente_da_fondo_liso() {
        assertEquals(FondoWidget.LISO, QuePintar.fondoPara("TEMA_ALBA"))
        assertEquals(FondoWidget.LISO, QuePintar.fondoPara(""))
        assertEquals(FondoWidget.LISO, QuePintar.fondoPara(null))
    }

    @Test
    fun conSesion_el_fondo_es_el_de_la_identidad() {
        val p = QuePintar.calcular(datos(identidad = "TEMA_DULCE"), hoy)
        assertEquals(FondoWidget.DULCE, p.fondo)
    }

    @Test
    fun sinSesion_el_fondo_es_liso_aunque_haya_identidad() {
        val p = QuePintar.calcular(datos(sesion = false, identidad = "TEMA_NEOTOKYO_PLUS"), hoy)
        assertEquals(FondoWidget.LISO, p.fondo)
    }

    // ── Nori vestida (T-009c): fichero o asset ─────────────

    @Test
    fun conImagen_y_misma_fase_usa_el_fichero_vestido() {
        val p = QuePintar.calcular(datos(animo = "feliz", fase = "CRIA", imagenFase = "CRIA"), hoy)
        assertEquals("/data/user/0/app/files/widget_nori/nori_feliz.png", p.rutaFichero)
    }

    @Test
    fun conImagen_pero_otra_fase_usa_el_asset() {
        val p = QuePintar.calcular(datos(animo = "feliz", fase = "ADULTO", imagenFase = "CRIA"), hoy)
        assertNull(p.rutaFichero)
        assertEquals("assets/mascota/Nori_cria_sonriente.png", p.rutaDibujo)
    }

    @Test
    fun sinClaveDeImagen_usa_el_asset() {
        val p = QuePintar.calcular(datos(animo = "feliz", rutasImagen = emptyMap()), hoy)
        assertNull(p.rutaFichero)
        assertEquals("assets/mascota/Nori_cria_sonriente.png", p.rutaDibujo)
    }

    @Test
    fun faseHuevo_compara_con_HUEVO_y_no_con_null() {
        val p = QuePintar.calcular(datos(fase = null, imagenFase = "HUEVO", animo = "dormida"), hoy)
        assertEquals("/data/user/0/app/files/widget_nori/nori_dormida.png", p.rutaFichero)
    }

    @Test
    fun sinSesion_no_hay_fichero_y_sale_el_huevo() {
        val p = QuePintar.calcular(datos(sesion = false), hoy)
        assertNull(p.rutaFichero)
        assertEquals(QuePintar.RUTA_HUEVO_DORMIDO, p.rutaDibujo)
    }

    // ── Nombre y progreso corto (T-009c) ───────────────────

    @Test
    fun nombre_vacio_es_null_y_con_nombre_se_pasa() {
        assertNull(QuePintar.calcular(datos(nombre = "  "), hoy).nombre)
        assertEquals("Lumi", QuePintar.calcular(datos(nombre = "Lumi"), hoy).nombre)
    }

    @Test
    fun progresoCorto_con_cifras_es_3_de_5() {
        val p = QuePintar.calcular(datos(hechos = 3, total = 5, avance = 0.6), hoy)
        assertEquals("3 de 5", p.textoProgresoCorto)
    }

    @Test
    fun progresoCorto_sin_cifras_cae_al_texto_de_empezar() {
        val p = QuePintar.calcular(datos(fecha = ayer.toString(), progresoFecha = ayer.toString()), hoy)
        assertEquals("Empieza cuando quieras", p.textoProgresoCorto)
    }
}
