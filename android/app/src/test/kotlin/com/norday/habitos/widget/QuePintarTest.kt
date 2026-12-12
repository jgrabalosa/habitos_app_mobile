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
        rutaCuarto: String? = null,
        habitosHoy: String? = null,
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
        rutaCuarto = rutaCuarto,
        habitosHoy = habitosHoy,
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

    // ---- T-166: el cuarto, los hábitos de hoy y el anillo ----

    private val habitosJson =
        """[{"n": "Leer 10 min", "h": true}, {"n": "Beber agua", "h": false}]"""

    @Test
    fun con_nori_imagen_cuarto_se_pinta_el_cuarto() {
        val p = QuePintar.calcular(datos(rutaCuarto = "/data/files/widget_nori/cuarto.png"), hoy)
        assertEquals("/data/files/widget_nori/cuarto.png", p.rutaCuarto)
    }

    @Test
    fun sin_nori_imagen_cuarto_el_fondo_es_el_de_la_identidad() {
        val p = QuePintar.calcular(datos(identidad = "TEMA_PROFUNDIDAD"), hoy)
        assertNull(p.rutaCuarto)
        assertEquals(FondoWidget.PROFUNDIDAD, p.fondo)
    }

    @Test
    fun con_la_ruta_del_cuarto_en_blanco_no_hay_cuarto() {
        assertNull(QuePintar.calcular(datos(rutaCuarto = "  "), hoy).rutaCuarto)
    }

    @Test
    fun sin_sesion_no_se_pinta_el_cuarto_ni_los_habitos() {
        val p = QuePintar.calcular(
            datos(sesion = false, rutaCuarto = "/x/cuarto.png", habitosHoy = habitosJson),
            hoy,
        )
        assertNull(p.rutaCuarto)
        assertTrue(p.habitos.isEmpty())
    }

    @Test
    fun con_nori_habitos_hoy_salen_los_habitos_en_orden_con_su_marca() {
        val p = QuePintar.calcular(datos(habitosHoy = habitosJson), hoy)
        assertEquals(
            listOf(HabitoWidget("Leer 10 min", true), HabitoWidget("Beber agua", false)),
            p.habitos,
        )
    }

    @Test
    fun sin_nori_habitos_hoy_o_con_lista_vacia_no_hay_habitos() {
        assertTrue(QuePintar.calcular(datos(habitosHoy = null), hoy).habitos.isEmpty())
        assertTrue(QuePintar.calcular(datos(habitosHoy = "[]"), hoy).habitos.isEmpty())
    }

    @Test
    fun los_habitos_de_otro_dia_no_se_enseñan() {
        val p = QuePintar.calcular(
            datos(fecha = ayer.toString(), progresoFecha = ayer.toString(), habitosHoy = habitosJson),
            hoy,
        )
        assertTrue(p.habitos.isEmpty())
    }

    @Test
    fun como_mucho_veinte_habitos() {
        val treinta = (1..30).joinToString(",", "[", "]") { """{"n":"H$it","h":false}""" }
        val p = QuePintar.calcular(datos(habitosHoy = treinta), hoy)
        assertEquals(20, QuePintar.MAX_HABITOS)
        assertEquals((1..20).map { "H$it" }, p.habitos.map { it.nombre })
    }

    // ---- T-249: id, tocable, completados/meta y el orden ----

    @Test
    fun el_json_nuevo_trae_id_tocable_completados_y_meta() {
        val json = """[{"n":"Agua","h":false,"i":8,"t":true,"c":1,"m":3},""" +
            """{"n":"Leer","h":true,"i":11,"t":false}]"""
        assertEquals(
            listOf(
                HabitoWidget("Agua", false, id = 8L, tocable = true, completados = 1, meta = 3),
                HabitoWidget("Leer", true, id = 11L, tocable = false),
            ),
            QuePintar.calcular(datos(habitosHoy = json), hoy).habitos,
        )
    }

    @Test
    fun el_json_viejo_sin_campos_nuevos_sigue_valiendo() {
        val h = QuePintar.calcular(datos(habitosHoy = """[{"n":"Leer","h":false}]"""), hoy).habitos.single()
        assertNull(h.id)
        assertFalse(h.tocable)
        assertNull(h.completados)
        assertNull(h.meta)
    }

    @Test
    fun los_no_hechos_van_primero_y_los_hechos_despues_con_su_orden_relativo() {
        val json = """[{"n":"A","h":true},{"n":"B","h":false},{"n":"C","h":true},{"n":"D","h":false}]"""
        val p = QuePintar.calcular(datos(habitosHoy = json), hoy)
        assertEquals(listOf("B", "D", "A", "C"), p.habitos.map { it.nombre })
    }

    @Test
    fun un_nombre_con_forma_de_campo_o_llaves_no_confunde_el_parseo() {
        val json = """[{"n":"x \"i\":5 {y}","h":false,"i":2}]"""
        val h = QuePintar.calcular(datos(habitosHoy = json), hoy).habitos.single()
        assertEquals("x \"i\":5 {y}", h.nombre)
        assertEquals(2L, h.id)
    }

    @Test
    fun la_casilla_es_pendiente_a_medias_o_hecha() {
        assertEquals(EstadoCasilla.PENDIENTE, HabitoWidget("A", false).estadoCasilla)
        assertEquals(EstadoCasilla.PENDIENTE, HabitoWidget("A", false, completados = 0, meta = 3).estadoCasilla)
        assertEquals(EstadoCasilla.A_MEDIAS, HabitoWidget("A", false, completados = 1, meta = 3).estadoCasilla)
        assertEquals(EstadoCasilla.HECHO, HabitoWidget("A", true, completados = 3, meta = 3).estadoCasilla)
        assertEquals("1/3", HabitoWidget("A", false, completados = 1, meta = 3).textoCifras)
        assertNull(HabitoWidget("A", false).textoCifras)
    }

    @Test
    fun todo_hecho_solo_con_cifras_y_todos_hechos() {
        assertTrue(QuePintar.calcular(datos(hechos = 4, total = 4, avance = 1.0), hoy).todoHecho)
        assertFalse(QuePintar.calcular(datos(hechos = 2, total = 4, avance = 0.5), hoy).todoHecho)
        assertFalse(QuePintar.calcular(datos(hechos = 0, total = 0, avance = 0.0), hoy).todoHecho)
    }

    @Test
    fun el_nombre_con_comillas_y_unicode_se_lee_bien() {
        val json = """[{"n":"Leer \"Dune\" á","h":true}]"""
        assertEquals("Leer \"Dune\" á", QuePintar.calcular(datos(habitosHoy = json), hoy).habitos.single().nombre)
    }

    @Test
    fun un_json_roto_no_da_habitos_ni_falla() {
        assertTrue(QuePintar.calcular(datos(habitosHoy = "[{\"n\":"), hoy).habitos.isEmpty())
    }

    @Test
    fun talkback_en_4x2_lee_la_frase_y_los_habitos() {
        val p = QuePintar.calcular(datos(habitosHoy = habitosJson), hoy)
        assertEquals(
            "Estoy feliz. 2 de 4. Leer 10 min: hecho. Beber agua: pendiente",
            p.descripcionConHabitos("hecho", "pendiente"),
        )
    }

    @Test
    fun talkback_sin_habitos_es_solo_el_texto_accesible() {
        val p = QuePintar.calcular(datos(), hoy)
        assertEquals("Estoy feliz. 2 de 4.", p.descripcionConHabitos("hecho", "pendiente"))
    }

    @Test
    fun anillo_a_un_tercio_barre_120_grados() {
        val p = QuePintar.calcular(datos(hechos = 1, total = 3, avance = 1.0 / 3), hoy)
        assertEquals(120f, p.barridoAnillo, 0.01f)
        assertEquals("1/3", p.cifras)
        assertEquals("1 / 3", p.cifrasEspaciadas)
    }

    @Test
    fun anillo_a_tres_de_tres_es_el_circulo_entero() {
        val p = QuePintar.calcular(datos(hechos = 3, total = 3, avance = 1.0), hoy)
        assertEquals(360f, p.barridoAnillo, 0.01f)
        assertEquals("3/3", p.cifras)
    }

    @Test
    fun anillo_a_0_de_0_no_barre_nada_y_no_hay_cifras() {
        val p = QuePintar.calcular(datos(hechos = 0, total = 0, avance = 0.0), hoy)
        assertEquals(0f, p.barridoAnillo, 0f)
        assertNull(p.cifras)
        assertNull(p.cifrasEspaciadas)
    }

    @Test
    fun anillo_en_un_dia_nuevo_no_barre_nada() {
        val p = QuePintar.calcular(datos(fecha = ayer.toString(), progresoFecha = ayer.toString()), hoy)
        assertEquals(0f, p.barridoAnillo, 0f)
        assertNull(p.cifras)
    }

    @Test
    fun el_resto_del_anillo_es_el_texto_suave_al_30_por_ciento() {
        assertEquals(0x4D, Anillo.conOpacidad(0xFFAAB4C3.toInt(), Anillo.ALFA_RESTO) ushr 24)
        assertEquals(0xAAB4C3, Anillo.conOpacidad(0xFFAAB4C3.toInt(), Anillo.ALFA_RESTO) and 0xFFFFFF)
    }

    @Test
    fun el_widget_tiene_dos_tamanos_de_letra_16_y_12() {
        assertEquals(16f, EstiloWidget.LETRA_GRANDE_SP, 0f)
        assertEquals(12f, EstiloWidget.LETRA_PEQUENA_SP, 0f)
    }

    @Test
    fun el_anillo_mide_56_con_grosor_5_y_su_disco_es_el_65_por_ciento() {
        assertEquals(56, Anillo.DIAMETRO_DP)
        assertEquals(5, Anillo.GROSOR_DP)
        assertEquals(0.65f, Anillo.ALFA_DISCO, 0f)
        assertEquals(15f, EstiloWidget.LETRA_ANILLO_SP, 0f)
        assertEquals(10.5f, EstiloWidget.LETRA_ANILLO_HOY_SP, 0f)
    }

    @Test
    fun la_casilla_mide_16_y_el_filo_neon_1_dp_al_70_por_ciento() {
        assertEquals(16f, EstiloWidget.CASILLA_DP, 0f)
        assertEquals(1f, EstiloWidget.FILO_NEON_DP, 0f)
        assertEquals(0.7f, EstiloWidget.ALFA_FILO_NEON, 0f)
    }

    @Test
    fun lo_hecho_va_en_el_color_de_exito_si_lo_hay() {
        assertEquals(0xFF27C76F.toInt(), EstiloWidget.colorHecho(0xFF27C76F.toInt(), 0xFFF8BBD0.toInt()))
    }

    @Test
    fun lo_hecho_cae_al_acento_si_no_hay_color_de_exito() {
        assertEquals(0xFFF8BBD0.toInt(), EstiloWidget.colorHecho(null, 0xFFF8BBD0.toInt()))
    }
}
