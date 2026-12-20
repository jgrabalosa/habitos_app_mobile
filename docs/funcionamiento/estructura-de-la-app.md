# Qué vive en la app (carpetas de `lib/`)

Movido tal cual del `CLAUDE.md` (sección «Qué vive aquí»). Ver también
`conexion-con-el-core.md` (el punto 6 de ahí es «El progreso del día») y
`habitos-de-minutos.md`. «Ver abajo» de `widgets/` se refiere al último
párrafo de este fichero.

- **El arranque (T-170, D-99):** sin sesión, el splash abre la
  `BienvenidaScreen` del core (con un invitado guardado entra solo; con la
  sesión caducada, el login); cerrar sesión (desde el Perfil) también va a
  ella. Ver
  `cuenta-invitado-habits.md`.
- `screens/` — `HomeShell` (las pestañas Hoy, Mascota y Hábitos, y el menú),
  `DashboardScreen` (Hoy) y `dashboard_logica.dart` (sus decisiones sin
  widgets ni red, para poder probarlas), la lista de hábitos
  (`habitos_screen.dart`), el detalle (`habito_detalle_screen.dart`), el
  alta/edición (`habito_screen.dart`) y las ideas para empezar
  (`ideas_habito_screen.dart`: «Empieza con una idea», con las plantillas;
  `abrirAltaHabito` va al formulario vacío si no queda ninguna idea) e
  «Invitar a un amigo» (`invitar_screen.dart`: `TarjetaInvitacion`, una
  postal 4:5 que se comparte como PNG de 1080 × 1350 con `share_plus`: el
  fondo de la identidad sin panel, Nori grande y vestida con `NoriVestida`,
  que el core no exporta en su barrel, y, arriba, un dato de quien invita
  sacado de `getMascota`, «Pipo ya es cría · nivel 7». El dato se puede
  quitar con un interruptor, encendido por defecto; sin red, la postal sale
  sin él. El enlace no se dibuja: va en su línea del texto que acompaña.
  `invitar_compartido` lleva `con_dato`. Para ver la postal sin móvil:
  `test/postal_exportar_test.dart`, que solo corre con
  `--dart-define=EXPORTAR_POSTAL=true` y deja los PNG en `build/postal/`). El panel del menú es la función suelta
  `mostrarMenuShell`, para poder probar sus entradas sin montar las
  pestañas. Primer grupo: Apariencia, Tienda y Mis logros
  (D-93: la entrada principal a Logros será la copa del cuarto). El alta
  nueva arranca en `HomeShell`: `PresentacionNori` (T-194,
  `widgets/presentacion_nori.dart`, antes `Bienvenida`: una `TarjetaNovedad`
  del core sin «Ahora no» y bloqueante, con **tu** Nori en el huevo, «Tu Nori
  aún está en el huevo» y el interruptor del sonido; ya no presenta a Nori,
  eso lo hizo la bienvenida del core), el formulario real del primer hábito y,
  si se guarda, la pista de tres pasos (T-125a, `services/pasos_pista.dart`,
  `pasosPista`) sin cambiar de pestaña: el círculo del hábito, la pestaña de
  Nori y el botón Menú (anclas `checkHabito`, `pestanaNori` y `menu`), con
  puntitos y «Saltar» en todos y «Siguiente», «Siguiente», «Listo». Nada de esto
  sale a quien no es alta nueva.
- **Las pantallas que se abren encima del shell** (Detalle, Formulario, Ideas,
  Cómo funciona e Invitar; T-189) van con `FondoIdentidad.habitacion()` y barra
  transparente (`extendBodyBehindAppBar`, `SafeArea` con `top`), como las del
  core; el formulario es una `SuperficieIdentidad` (con un `Material`
  transparente dentro, para la tinta de los `ListTile`) y los campos usan el
  borde del tema: ningún `OutlineInputBorder` suelto en `lib/`. Seam del
  detalle: `HabitoDetalleScreen.cargarDetalle`.
- **Las hojas de abajo** (T-190): todas se abren con `mostrarHojaNorday`
  (`widgets/hoja_norday.dart`); la forma, el fondo y la barrita los pone el
  `bottomSheetTheme` de la identidad y nadie pasa `shape` ni `backgroundColor`.
  La del panel de Minutos va con `arrastrable: false` (sin barrita). La celda
  elegible de las rejillas de emojis e iconos es `formaCeldaElegible`
  (`identidad_ui.dart`).
- **«Cómo funciona»** (T-053, `screens/como_funciona_screen.dart`): entrada del
  Menú, la última, tras «Mi cuenta» (icono `circleQuestionMark`). Nori
  pequeño arriba y seis apartados (`ApartadoComoFunciona`) que se despliegan de
  uno en uno; `abierto` arranca con uno desplegado. «Ver otra vez la pista»
  sale siempre que `mostrarMenuShell` reciba `alVerPista` (`HomeShell` lo
  pasa: va a Hoy y llama a `_iniciarPista`, que repite los tres pasos sin la
  bienvenida). El callback es `ValueChanged<bool>`: «hay hábitos»
  (`getResumenHabitos` no vacío; si aún no se sabe o falla, `true`). Sin
  hábitos, el paso 1 señala la pestaña Hábitos (`pasosPista(hayHabitos:
  false)`) en vez del círculo. La pantalla se cierra y llama al callback tras
  el siguiente frame. Medición:
  `AnalyticsCore.ayudaAbierta('como_funciona_<id>')`. Seams: `cargarHayHabitos`
  y `medir`.
- **El regalo del gorro de Papá Noel** (T-057, `widgets/regalo_gorro.dart`) es
  lo otro que puede salir al entrar: una `TarjetaNovedad` del core (T-194: las
  cuatro tarjetas de novedad —presentación, gorro, permiso y semana— son esa
  sola tarjeta; antes de abrirlas, `FaseNori.asegurar(usuarioId)`,
  `services/fase_nori.dart`, deja en `faseMascotaNotifier` la fase real de
  Nori si aún era `null`; nunca lanza) con Nori con el gorro puesto, el botón y
  «Ahora no» (atrás y tocar fuera hacen lo mismo). **«Ahora no» no compra y
  deja la marca `regalo_gorro_ahora_no_<usuarioId>`**: con ella no vuelve a
  salir sola (el gorro sigue gratis en la Tienda mientras dure la oferta).
  `HomeShell` llama a `RegaloGorro.mostrarSiToca` tras
  `_cargarUsuario`, y sale solo si **no** es un alta nueva (esa la ve en la
  siguiente apertura), el recorrido guiado no está activo, el catálogo trae
  `PRENDA_GORRO_NOEL` con `precioEnTienda` gratis hoy (fecha del móvil) y el
  usuario no lo tiene en el inventario ni ha tocado «Ahora no». Si el catálogo
  o el inventario fallan, no sale. Deja de salir sola al acabar la oferta
  (7-ene-2027), en cuanto lo tiene o con la marca de «Ahora no». El botón compra
  (`ApiServiceCore.comprarProducto`; un 409 cuenta como hecho) y, si el
  inventario no tenía ninguna prenda equipada de `Cabeza`, lo equipa con
  `Equipamiento.equiparPrenda`; si la compra falla, la tarjeta **sigue abierta**
  con un aviso (`regaloGorroError`, en `tonoError`) y se puede reintentar; si
  falla equipar, se cierra igual (el gorro ya es suyo). Eventos:
  `regalo_gorro_visto` y `regalo_gorro_cogido` (`resultado`: `ok`,
  `ya_lo_tenia`, `fallo`). Seams de test: `RegaloGorro.obtenerCatalogo`,
  `obtenerInventario`, `comprar`, `equipar`, `ahora` y `preferencias` (y
  `FaseNori.leerMascota`). Importa
  `precio_tienda.dart` y `nori_vestida.dart` del core directamente, porque su
  barrel no los exporta.
- **«Así fue tu semana»** (T-056, `widgets/tarjeta_semana.dart`, modelo en
  `models/semana_pasada.dart`, llamada `ApiServiceHabitos.getSemanaPasada`):
  la tercera tarjeta que puede salir al entrar, la última en la fila. `_alEntrar`
  la llama solo si no han salido ni el gorro ni el permiso de avisos y el
  recorrido no está activo. «Primer día de la semana» = la semana ISO del móvil:
  `semana_vista_<usuarioId>` guarda el lunes de la última semana atendida y la
  tarjeta se intenta mientras no sea el de esta semana. La marca se pone al
  enseñarla y también cuando el servidor dice que no hubo actividad (esa semana
  no cambia); no se pone con error de red, con la pista del alta abierta ni
  cuando otra tarjeta ocupó la apertura, y se reintenta en la siguiente. Si la
  semana que devuelve el servidor no termina antes del lunes del móvil (la zona
  del usuario va por detrás), no sale ni se marca. Cuenta solo lo hecho (D-70):
  «Hiciste N de M», los días completos como celdas llenas (`celdaHeatmap`, sin
  huecos: el backend manda cuántos, no cuáles), los semanales con `completo`
  (con su icono), el ritmo (`palabraRitmo`, `IndicadorNivel` y una flecha
  Lucide, sin color de alarma si baja) y el hábito que más sube. Sin «Compartir»
  por ahora. Evento `semana_vista` sin parámetros. Seams de test:
  `TarjetaSemana.obtener`, `preferencias`, `ahora` y `medir`.
- **Compartir el cierre del día** (T-043): `_cerrarDia` pasa
  `textoCompartir` (`cierreCompartir`) a `mostrarCierreDelDia`; si devuelve
  `ResultadoCierreDelDia.compartir`, `PostalCierre.compartir`
  (`services/postal_cierre.dart`) monta `TarjetaCierreDia`
  (`widgets/tarjeta_cierre_dia.dart`, 360 × 450 puntos → PNG de 1080 × 1350)
  en una entrada del `Overlay` fuera de la pantalla, la captura y abre el menú
  de `share_plus` con el texto `cierreTextoCompartir` (la frase, y el enlace de
  invitar en su propia línea). La postal lleva el fondo de la identidad,
  arriba el nombre de la figura (`nombreConstelacion`, `nombreRamo` o
  `nombreLetrero`, según la identidad) y la fecha, `FiguraDelDia` del core
  grande, «N hábitos hechos» y el wordmark. **Nunca los nombres de los
  hábitos.** No pide nada al backend: se comparte igual sin red. Evento
  `cierre_compartido` (`identidad` y `total_habitos`), salvo que se cancele el
  menú. Seams de test: `PostalCierre.menu` y `PostalCierre.medir`. Ese día no
  se pide la valoración de Play (ver abajo).
- **Compartir mi Nori** (T-063b): `home_shell.dart` pasa
  `alCompartir: (datos) => PostalNori.compartir(context, datos)` a
  `MascotaScreen`. `PostalNori` (`services/postal_nori.dart`) sigue el modelo
  de `PostalCierre` con `TarjetaNori.de` del core (marca «Norday Habits»,
  nieve de `manifiestoArteNotifier.value.nieveActiva`), PNG
  `norday-nori.png` de 1080 × 1350 y texto `noriTextoCompartir`. **Espera a
  las imágenes**: antes de montar, pide el manifiesto y baja los ficheros de
  las prendas puestas (mismas reglas que `NoriVestida`); ya montada, repite
  fotograma a fotograma hasta que están sus capas `prenda_*` y ninguna
  `RenderImage` tiene `image == null`, con plazo de 6 s (pasado, captura con
  lo que haya). Evento `nori_compartido` (`identidad` y `fase`), salvo menú
  cancelado. Seams: `PostalNori.menu` y `PostalNori.medir`.
- **La valoración de Play (In-App Review, D-132)**, **una sola vez por
  móvil**: la marca (`valoracion_play_pedida`) y la llamada a Google son del
  core (`ValoracionPlay.pedirSiToca`, core 0.71.0); el momento, de
  `DashboardScreen`. Dos momentos, el que llegue antes:
  1. **Tras la ceremonia del cierre del día** (`_cerrarDia` →
     `_pedirValoracion('cierre')`): el primer día completado. Si ese día sale
     «Guarda a Nori» del invitado o se comparte el cierre (T-043), no se pide:
     espera al siguiente cierre o check.
  2. **Desde el tercer día de uso, tras su primer check del día.** Los días de
     uso son días distintos con algún hábito completado (`resena_dias_uso` y
     `resena_ultima_fecha`, que cuenta el primer check de cada día en
     `_registrarDiaDeUso`). Desde el tercero, ese check pone
     `resena_pendiente`, y se pide al final de la secuencia del check
     (`_trasCompletar` → `_pedirValoracionPendiente`) **si no ha salido otro
     modal** (un logro, el cierre) ni nada aplazado; si no, en el siguiente
     check sin modal o en el cierre. Si ese día no marca nada, el siguiente que
     marque. Una `resena_pendiente` que dejaran puesta los hitos de antes (3,
     15 y 30, hasta la 2.0) también vale.
  Quien ya usaba Habits (más de 3 días) la verá una vez con la regla nueva
  (pregunta 3 de D-132, «sí»): la marca del core es nueva. Sin preguntas
  previas, sin botón y sin nada encima de la tarjeta (normas de Google). Si el
  core la pide en ese momento, se registra `resena_pedida`
  (`AnalyticsHabitos.resenaPedida`) con `momento` (`cierre` o `check`; hasta
  la 2.0, `hito`). Solo dice que se pidió: Google no cuenta si enseñó la
  tarjeta ni si el usuario puntuó. Seams de test: `ValoracionPlay.solicitar`
  (del core; `test/flutter_test_config.dart` la deja sin hacer nada en todos
  los tests) y `DashboardScreen.registrarResenaPedida`. Tests:
  `test/valoracion_play_test.dart`.
- **«¿Cómo nos conociste?» (D-132)**: la pantalla del core («¿Cómo me has
  encontrado?», nueve opciones de un toque y «Saltar»), una vez por móvil (la
  marca, `como_nos_conociste_hecho`, es del core). En el alta nueva,
  `_empezarAltaNueva` (`home_shell.dart`) la enseña tras `PresentacionNori` y
  antes del formulario del primer hábito. A quien ya usaba la app, al abrirla
  (`_alEntrar`, sin el recorrido activo): esa apertura va sola, sin el gorro,
  el permiso ni «Así fue tu semana» (sí el aviso de versión nueva, que no es
  una tarjeta). La respuesta, también «Saltar» (`SALTADO`), va suelta al
  backend (`POST /api/como-nos-conociste`, V51), sin la cuenta; si no llega,
  se reintenta en cada apertura. Seam: `HomeShell.preguntarComoNosConociste`
  (apagada en todos los tests por `test/flutter_test_config.dart`; la de
  verdad, `HomeShell.preguntarDelCore`). Tests:
  `test/home_shell_como_nos_conociste_test.dart`.
- **Los avisos «Guarda a Nori» del invitado** (T-107h, en `DashboardScreen`):
  dos avisos suaves con la hoja del core (`GuardaANori.mostrar`; siempre se
  cierra con «Más tarde» y no se insiste). Solo si la sesión es de un invitado
  (`DashboardScreen.esInvitado`); una cuenta normal no ve nada y no se le
  escribe ninguna marca.
  1. **Primer día completo** (`origen: 'primer_dia'`): en `_cerrarDia`, tras la
     ceremonia y solo si no se compartió el cierre. Va **en lugar de** la
     valoración de Play, que espera al siguiente cierre o check (como el día
     que se comparte). Marcas: `muro_primer_dia_visto` y `muro_primer_dia_fecha`
     (hoy, `AAAA-MM-DD`), puestas antes de abrir la hoja.
  2. **Nori sale del huevo o 3 días de uso** (`origen: 'huevo'` o
     `'tres_dias'`): una sola vez (`muro_huevo_visto`, puesta antes de abrir).
     Se mira en momentos tranquilos: al acabar `_cargarDatos` y al acabar la
     ceremonia de `_cerrarDia` (si en ese cierre no salió otra hoja). Sale si
     `faseMascotaNotifier` es `CRIA` o `ADULTO`, o `_diasUsoResena >= 3`.
  **Por qué no se pisan:** el del huevo no sale con el recorrido activo ni el
  mismo día que salió el del primer día (`muro_primer_dia_fecha` es hoy), y
  nunca hay dos hojas en un mismo cierre. Si la hoja devuelve `otraCuenta`, la
  pantalla no hace nada más (la hoja ya ha navegado). Seams de test:
  `DashboardScreen.esInvitado` y `DashboardScreen.mostrarGuardaANori`.
- **El permiso de notificaciones** (`NotificacionesService` del core) se pide
  en tres sitios; en ninguno sin que el usuario sepa por qué:
  1. Al elegir la hora del recordatorio, en `habito_screen.dart`
     (`_asegurarPermisoNotificaciones`). Desde el formulario también sale la
     tarjeta de Nori (`PermisoAvisos.desdeFormulario`, T-190), con su título y
     cuerpo propios; devuelve `true`/`false` si se tocó «Activar» y `null` con
     «Ahora no». Al crear desde
     una plantilla, que trae la hora puesta, se pide al guardar si no se ha
     preguntado ya en ese formulario.
  2. **Tras el alta nueva** (T-060, `widgets/permiso_avisos.dart`): una tarjeta
     de Nori («¿Te aviso para no olvidarlo?», «Activar» / «Ahora no»; atrás
     cuenta como «Ahora no») que `HomeShell` ofrece cuando la pista del primer
     hábito deja de estar activa (`_alCambiarPaso` vigila `RecorridoOnboarding`).
  3. **En una apertura normal** de quien ya usaba la app: la misma tarjeta, una
     sola vez por móvil, desde `HomeShell._alEntrar` y solo si no ha salido la
     del gorro (`RegaloGorro.mostrarSiToca` devuelve si la enseñó): como mucho
     una tarjeta por apertura. El aviso de versión nueva espera a que se cierre.

  La tarjeta no sale con permiso (`concedido()`), con el permiso bloqueado en
  los ajustes (`bloqueadoEnAjustes()`) ni si el móvil ya tiene la marca
  `permiso_avisos_ofrecido` (`SharedPreferences`). La marca se pone al
  enseñarla —«Ahora no» no vuelve— y también cuando el diálogo del formulario
  (1) llega a enseñarse: ya se le ha preguntado. Es por móvil, no por cuenta.
  Eventos: `permiso_avisos_ofrecido` (`origen`: `alta` o `apertura`) y, si pulsa
  «Activar», `permiso_avisos` con la respuesta del sistema. Seams de test:
  `PermisoAvisos.concedido`, `bloqueadoEnAjustes`, `pedirYRegistrar` y
  `preferencias`.
- **Las pistas de Nori «la primera vez»** (T-054, `services/pistas_nori.dart` y
  `widgets/nota_pista.dart`): notas cortas que explican una regla cuando
  aparece por primera vez. `PistasNori.intentar(id, usuarioId:)` decide si sale
  y la deja apuntada; `NotaPista` es un `BurbujaContexto` que se cierra
  tocándolo y entra con fundido (sin él con «reducir movimiento»). Van **en la
  lista de Hoy, empujando lo de debajo, nunca encima**: `esta_semana` bajo el
  título «ESTA SEMANA», `semana_cerrada` bajo la tarjeta del ritmo y
  `extra_semana` bajo la tarjeta del hábito que acaba de completarse. Reglas, en
  el `CLAUDE.md`. Evento `pista_vista` (parámetro `pista`) con
  `AnalyticsCore.pistaVista`, del core. Seams de test:
  `PistasNori.preferencias`, `ahora` y `registrarVista`.
- **El icono pequeño de las notificaciones** es `ic_stat_norday`: desde el
  8-dic-2026, **Nori** (la cabeza con el brote y la pantalla hueca, sin cara;
  PNG de marketing, D-175, tal cual, con el nombre de siempre), blanco sobre
  transparente; antes era la brújula. Está declarado en el
  `AndroidManifest.xml` como `default_notification_icon` de FCM, con
  `notificacion_acento` (Verde Esmeralda) de color. Android lo pinta solo con
  su transparencia: sin él salía un cuadrado. **No se genera:** se cambia
  pidiéndole a marketing los cinco PNG (el original de 1024 está en su zip). Lo
  vigila `test/android_manifest_test.dart`.
- **Categorías propias** (T-031b): se crean, renombran (nombre y emoji) y
  borran desde la app. La hoja de crear y cambiar es una sola
  (`widgets/hoja_categoria.dart`, `mostrarHojaCategoria`): nombre de 2 a 30
  caracteres, recortado, y una rejilla de 16 emojis (`emojisCategoria`) más «sin
  emoji», con la forma de la identidad como la rejilla de iconos. Recibe la
  llamada a la red como parámetro y, si lanza, se queda abierta con el error
  debajo del campo. Se abre desde dos sitios: la última opción del desplegable de
  `habito_screen.dart` («+ Nueva categoría»; al crearla se recargan las
  categorías y queda elegida, y si se cancela sigue la que había) y, en
  `habitos_screen.dart`, el chip «+» al final de la fila de filtros. Mantener
  pulsada una categoría propia (`esGlobal` falso; las globales no responden)
  abre «Cambiar nombre o emoji» / «Borrar»; borrar confirma, recarga categorías
  y hábitos y devuelve el filtro a «Todas» si estaba en ella. Los hábitos de
  una categoría borrada pasan a «sin categoría» (lo hace el backend). El chip
  propio anuncia su pista de mantener pulsado (`MergeSemantics`: sin él, el
  `ChoiceChip` hace su propio nodo y la acción quedaba aparte). Seams de test:
  `HabitoScreen.crearCategoria` y, en `HabitosScreen`, `cargarResumen`,
  `cargarCategorias`, `crearCategoria`, `actualizarCategoria` y
  `borrarCategoria`. Las categorías llevan emoji, no icono de Lucide (esos son
  de los hábitos), y la app no enseña su color.
  La fila de filtros pone «Todas» primero, luego las categorías de más a menos
  hábitos (con empate, por nombre sin mayúsculas ni tildes; las de 0 al final,
  también por nombre) y el «+» al final (`ordenarCategorias`). La etiqueta lleva
  ` · N` con los hábitos de esa categoría, pausados incluidos; con 0, sin número.
- **Tocar un hábito abre siempre el Detalle** (D-107, T-191), en Hoy y en
  Hábitos; la edición, desde el lápiz del Detalle. **«Pausar» vive solo en el
  Detalle** (icono de la barra, `_abrirPausa`); la fila de Hábitos solo tiene
  «Reanudar» en los pausados, y el Detalle de un pausado (`activo: false`) no
  ofrece pausar.
- **El check de Hoy se pinta al momento** y se deshace con un aviso si la red
  falla, como deshacer (T-192a): `_completar` pinta, publica el progreso y
  suena antes del `await`; `_checksEnVuelo` deja un solo envío por hábito.
- **Estados vacíos** con el `EstadoVacio` del core (Nori, texto y una acción):
  Hoy sin hábitos (`EstadoVacioHoy(alCrear:)`, «Crear mi primer hábito» →
  `abrirAltaHabito(esPrimerHabito: true)`) y Hábitos sin ningún hábito (ni
  pausado: sin filtros ni orden; el «+» hace lo mismo, `_crearHabito`).
  Con hábitos pero ninguno en el filtro, `habitosSinFiltro`.
- **El Detalle** carga con esqueleto (`esqueleto_detalle`) y, si falla sin
  datos, con `EstadoError` y «Reintentar» (sin `SnackBar`; el `SnackBar` solo
  sale si ya había datos). Al cambiar de mes se dejan los datos viejos.
- **Lo ganado en «Últimos registros» del Detalle** (D-126): cada registro
  enseña lo que dio (`monedas`, `xp` y `logros` de `ultimosRegistros`, que el
  backend saca de `ReversionRegistro`; `_ganadoDe` y `_lineasGanado` de
  `habito_detalle_screen.dart`): los logros con su nombre en su propia línea
  («Logros: A la tercera, …», `detRegistroLogros`, nombrados con
  `CatalogosCore.logro`; un código sin nombre no sale) y `LineaGanado` del
  core («+20 [moneda] · +10 XP») a la derecha de las estrellas. Sin datos
  (un backend sin el cambio, registros viejos) o con todo a 0, nada. Las
  monedas son todas las del paso, también las de sus logros (en el historial
  de Focus, del hábito no cuentan las de los logros). Tests:
  `test/detalle_ganado_test.dart`.
- El icono del hábito: `habito_screen.dart` manda el `codigoIcono` de la
  plantilla al crear desde ella y el que ya tenía el hábito al editar; desde
  cero, `sparkles`. La fila «Icono» abre la rejilla
  (`widgets/selector_icono_habito.dart`, con la forma de la identidad). El
  icono se ve en Hoy (20), en la lista de hábitos y en el detalle (24), en
  `textMuted`, y no cambia al completarse. El porqué, en
  `docs/decisiones/0001-catalogo-iconos-habito.md`.
- `services/` — `ApiServiceHabitos`, `AnalyticsHabitos`,
  `CrashlyticsService`, `rutas_externas.dart` (un observer que `main()`
  registra antes de `runApp`, para que gane al del `MaterialApp`: ignora los
  intents con datos que Android manda con la app abierta, sin navegar, y los
  apunta en Crashlytics como no fatal `RutaExternaIgnorada` con la URI),
  la pista de Hoy tras el primer hábito
  (`recorrido_onboarding.dart`, y `anclas_recorrido.dart`, que hoy tiene una
  sola ancla: el check del hábito),
  `descubrimiento_detalle.dart` (si el usuario ya entró alguna vez en un
  detalle), `habitos_refresh.dart` (aviso de que la lista ha cambiado),
  `app_refresh.dart` (la señal para que las pantallas vivas se recarguen al
  volver a primer plano), `al_volver.dart` (lo que pasa al volver a primer
  plano, en un solo punto: esa señal, la mascota, la identidad y el registro
  del aviso del móvil), `identidad_al_volver.dart` (vuelve a pedir la
  identidad equipada al backend, sin solapar peticiones), `clave_envio.dart`
  (el UUID v4 de la `clave` de cada envío de minutos, con `Random.secure()`),
  `pausa.dart` (el código del producto `PAUSA_HABITO` y cuántas pausas hay
  en el inventario) y `abrir_enfoque.dart` («Empezar sesión» del panel de
  minutos: abre Norday Focus con el hábito, o su ficha de Play (nunca desde
  la de prueba), por un canal
  de `MainActivity.kt`; los dos paquetes de Enfoque van en `<queries>` del
  AndroidManifest).
  **Norday Habits con «Empezar sesión» no sale a Producción hasta que Norday
  Focus sea visible en Producción** (o salen a la vez): sin ella, el botón
  lleva a una ficha que no existe. En prueba cerrada solo vale si los testers
  de Habits también lo son de Focus. La guía del despliegue conjunto está en
  `docs/despliegue.md` del backend (`habitos-app`). **Hoy está apagado**:
  `PanelMinutos.enfoqueDisponible = false` (salida A, 15-nov). Se enciende
  cuando Focus sea visible en Producción; los tests de «Empezar sesión» lo
  encienden en `setUp`.
- `HomeShell.pantallaNoriZona` (`screens/home_shell.dart`, T-065b) — el
  interruptor de la pantalla de Nori nueva: la casa de Nori a pantalla
  completa, la tarjeta del momento y las hojas Comer, Vestir y Decorar (T-065,
  en el core). Encendido, la pestaña de Nori monta `MascotaScreen` con
  `disenoZona: true` (sin `alVerHabitos`, que salió en T-142), y no monta la
  constelación de identidad; en Hoy y en Hábitos, todo igual. **Hoy está
  apagado** (`false`): la pestaña de Nori es la de antes. Se enciende con la
  versión grande, cuando exista el tag `v0.65.0` del core. Para probarlo antes,
  cambiar `false` por `true` en una rama `wip-prueba-`; los tests de
  `test/home_shell_nori_zona_test.dart` lo encienden en `setUp`.
  Con Comer, Vestir o Decorar abiertas (T-161; `alCambiarHojaAbierta` del
  core), las pestañas de abajo se esconden (200 ms, sin animación con «reducir
  movimiento»; no ocupan alto ni se leen con TalkBack) y el `PageView` no se
  desliza; no pasa con el recorrido de la pista en marcha. Al cerrar, vuelven.
  Con una hoja abierta, el atrás lo atiende la hoja (su `PopScope`, en el
  core) y el shell no hace nada más (H29, T-188): el core avisa del cierre al
  acabar el fotograma, así que `_hojaNoriAbierta` aún es `true` al llegar el atrás.
  El panel del Menú es `PanelMenuNorday` del core (T-266; el mismo que Norday
  Focus, hecho copiando el de Habits de T-188): `mostrarMenuShell` solo dice
  los grupos y las entradas (`EntradaMenuNorday`) y el hueco con el alto real
  de la barra (`altoBarra`). «Cerrar sesión» ya no está en el Menú: está en el
  Perfil (`PerfilScreen.alCerrarSesion`, que `mostrarMenuShell` recibe de
  `HomeShell._logout`), con la confirmación del core (`confirmarCerrarSesion`,
  sin el texto de debajo que tenía el de Habits); al invitado no le sale.
  `_logout` va a la bienvenida con `pushAndRemoveUntil`, porque lo llama el
  Perfil, que está encima del `HomeShell`.
  El mismo interruptor decide la tienda del Menú de la barra: encendido, abre
  el escaparate (`TiendaScreen` con `escaparate: true`) y «Probar» vuelve a la
  pestaña de Nori (`alIrANori`: vuelve a la raíz y cambia a esa pestaña);
  apagado, la tienda de hoy, sin cambios (T-069b). La misma vuelta llega,
  por parámetro, a Hoy, al detalle del hábito y a Hábitos, y de ahí a
  `pausarHabito`: con ella, «Ir a la tienda» sin pausas abre el escaparate en
  «Comida y pausas» (`pestanaInicial: PestanaTienda.comida`); sin ella, la
  tienda de hoy (T-147).
  El Menú enseña siempre «Apariencia» (la pantalla del core para cambiar de
  identidad; T-070b), con el interruptor encendido o apagado, y abre
  `AparienciaScreen`. Colección se retiró con T-260 y ya no existe en el core.
- `models/` — `iconos_habito.dart` (el catálogo de 27 iconos de hábito, código
  → `LucideIcons`; `iconoDeHabito(codigo)` da `sparkles` si el código es nulo
  o desconocido, y `nombreIconoHabito` el nombre traducido para el lector de
  pantalla, claves `iconoHabito…` de los ARB), `habito.dart` (con
  `UnidadHabito`: veces o minutos, y `codigoIcono` / getter `icono`), `hoy.dart`
  (lo que manda `/hoy`: filas, secciones, tira y tendencia del ritmo),
  `minutos.dart` (las reglas de los hábitos de minutos, sin widgets ni red:
  límites 1–600, metas y sumas rápidas, lo que envía «Completar»),
  `registro.dart` (un registro de `/registros/habito/{id}`, con minutos,
  origen `MANUAL`/`ENFOQUE` y `creadoEn`), `objetivo_programado.dart` (un
  cambio de objetivo que aún no vale), `plantilla_habito.dart` (ver «Hábitos
  de minutos») y `ritmo_reciente.dart` (si un hábito o la lista acaban de
  empezar: menos de siete días desde el alta).
- `l10n/` — `AppLocalizations` y `Catalogos` (los logros de hábito; las
  categorías, `CatalogosCore.categoria`).
- `widgets/` — ver abajo.
- **El widget de Android** (`android/…/widget/NoriWidget.kt`, T-196): casilla
  redonda de 20 (T-249) con el check dibujado en la tinta de lo hecho (clave
  `nori_color_tinta_exito`, `tintaExito` del core: blanco, y `#00141A` en
  Neotokyo+ para leerse sobre el cian; T-252), lo hecho en `success` (clave
  `nori_color_exito`; si falta, el acento),
  dos tamaños de letra (`EstiloWidget`, en `QuePintar.kt`) y una
  previsualización por tamaño.
- `assets/branding/` — lo único de assets que **no** se comparte.
- `store/` — los gráficos de la ficha de Play: icono, icono adaptativo,
  banner, gráfico de funciones, logo horizontal y símbolos. El icono de la
  app y el splash salen de aquí (`flutter_launcher_icons` y
  `flutter_native_splash`, en el `pubspec.yaml`). **El icono de la app es
  Nori desde el 4-dic-2026** (marketing, versión A): tres capas de 1024 =
  108 dp tal cual y sin margen (`icono_nori_frente.png`, `_fondo.png` y
  `_monocromo.png`, para los iconos con tema); para Android 7, el cuadrado
  (`icono_nori_legado_512.png`, los 72 dp centrales) y el redondo
  (`mipmap-*/ic_launcher_round.png` y `mipmap-anydpi-v26/ic_launcher_round.xml`,
  a mano: `flutter_launcher_icons` no los genera). Para pasar a la versión
  B: sustituir los tres PNG, rehacer el cuadrado y el redondo y
  `dart run flutter_launcher_icons`. **El arranque (T-145, marketing
  8-dic-2026)**: Nori en el centro y la brújula con «Norday» abajo, sobre
  `#0A1628`, igual en claro y oscuro: `store/arranque_android12.png` (Android
  12+, 1152 px), `assets/branding/arranque_centro.png` (Android 7-11 y
  `SplashGenerico`, a 288 dp) y `assets/branding/arranque_marca.png` (200 × 80
  dp, a 60 dp del borde: `branding_bottom_padding` y `margenInferiorMarca`).
  Si se toca uno, el otro: la del sistema y la de carga deben verse igual.
  Se regenera con `dart run flutter_native_splash:create`.
  **Del 8-dic-2026 al 7-ene-2027 llevó el gorro de Papá Noel** (marketing,
  D-180): `icono_noel_frente.png` e `icono_noel_legado_512.png` en el
  `pubspec.yaml`; el fondo y el monocromo, los de la A. **Se volvió a la A**
  devolviendo los 15 ficheros de `android/app/src/main/res` (frente, cuadrado
  y redondo) a los del commit `c960199` (los de la A, sin cambios desde el
  gorro) y las dos líneas del `pubspec.yaml` a `icono_nori_*`. **Para otra
  Navidad:** las dos líneas a `icono_noel_*`, `dart run flutter_launcher_icons`
  y el redondo desde el legado de 512 reducido con Lanczos y una máscara
  circular dibujada a 4× y reducida igual.

También `lib/widgets/identidad_ui.dart` (tarjeta de hábito, chip de frecuencia,
celda del heatmap y tema de la barra inferior) y `lib/widgets/estados_hoy.dart`
(carga, vacío y error; la tarjeta «¡Todo hecho!», que solo queda, invisible,
en Profundidad como hueco de la constelación; y `FiguraDelDiaHoy` y
`FinalDelDiaHoy`, ver el punto 6), junto con
`tira_semana.dart` (los siete días de Hoy, con sus flechas de semana a los
extremos, sin recargar red) y `cabecera_otro_dia.dart` (el mes y el botón
«Hoy», encima de la tira, solo cuando el día que se mira no es hoy),
`chevron_detalle.dart` (el que anuncia que una tarjeta abre su detalle) y
`transito_fila.dart` (el paso de una fila de pendiente a hecha sin que la
lista dé tirones). Son UI genérica de aspecto pero de dominio
en lo que dicen, así que se quedan aquí. Despachan por `FormaIdentidad` con un
`switch` exhaustivo y sacan los radios de `IdentidadPaleta` — el mismo patrón
que el paquete usa en el halo, el terrario, el aro y el check. En Neotokyo+
las tarjetas de Hoy usan `FiloNeon` (core v0.40.0): latiendo si el hábito está
pendiente, encendido si está hecho y fijo si el día no se puede marcar. En
Dulce (core v0.43.0) el chip, las celdas, la barra de avance y la pestaña de la
barra van a lápiz de color: borde con `BordeLapiz` y lo hecho a rayas. Al
añadir una pieza nueva a Hoy, seguirlo en vez de escribir números sueltos.
`IconoHabito` (20, `textMuted`, el mismo en Hoy, Hábitos, Detalle y la
semana) y `Antetitulo` son las piezas comunes; el acento como texto va en
`pointsText`/`successText`, nunca en `points`/`primary` (T-195a).

**Medidas de Hoy (T-120b):** la tarjeta de hábito mide ~84 dp (antes ~92): los
huecos bajo el nombre y sobre el mini mapa, de 4; el chip de frecuencia con
relleno vertical de 2,5; y la separación entre tarjetas, de 8 **solo en Hoy**
(`margen` de `TarjetaIdentidad`; las demás pantallas conservan 12). El check
no cambia (44, área 56). `FiguraDelDiaHoy` (letrero y ramo) mide
`altoPara(alto de la pantalla)`: el 16 % del alto, entre 112 y 144 (T-193b).
La mini Nori de Hoy vive en una franja de 136 dp abajo
(`DashboardScreen.altoFranjaNori`) y no tapa filas (T-193b, deja atrás T-071,
que la dejaba ir por toda la altura); la lista deja ese mismo hueco abajo.
La tarjeta del ritmo (`_tarjetaRitmo`) lleva relleno vertical 12 (antes 14), y
el número del día de la tira de la semana va en un
`FittedBox(fit: BoxFit.scaleDown)`: con letra muy grande se encoge para caber
en su cuadro de 32; con letra normal no cambia.

## «Cómo funciona»

`screens/como_funciona_screen.dart`, abierta desde el Menú
(`mostrarMenuShell`). **Las cifras de sus textos (`comoFunciona…` en los
`app_*.arb`) salen del backend** (`ParametrosPremio`, `MascotaService`): si
cambian allí, se cambian aquí, en los tres idiomas. Los apartados son el enum
`ApartadoComoFunciona` (su `id` se mide como `como_funciona_<id>` con
`AnalyticsCore.ayudaAbierta`); se abre con uno desplegado pasando `abierto`
(es lo que hace `abrirComoFunciona(context, apartado)`, el «Saber más» de los
«?»: frecuencia, meta, «esta semana» → `diarios`; ritmo → `ritmo`; ánimo y XP →
`nori`). Al final, «Escríbenos»: `escribirANorday` del core con
`hola@norday.app` y el asunto «Norday Habits»; si devuelve `false`, un aviso con
la dirección. El `AndroidManifest.xml` declara el `mailto` en `<queries>`.
**Todo `AyudaCampo` de `lib/` lleva `id`** (lo comprueba
`test/ayudas_id_test.dart`); las variantes de la meta comparten `id`.

## Tras un check (T-192b)

Regla «un solo modal por gesto» (D-107). Prioridad: **celebración de logro >
cierre del día > lo demás**. `_trasCompletar` (`dashboard_screen.dart`) corre
con `_secuenciaEnCurso` a `true`.

- **No cuentan como modal**: la animación de puntos y el `SnackBar` del extra
  de la semana.
- **El cierre del día** cuenta como uno solo con su hoja de después (la
  ceremonia y, como mucho, una hoja: compartir, primer día, valoración de
  Play, huevo o widget).
- **La valoración de Play tras un check** (D-132) solo se pide si el check no
  trae logro ni cierra el día y no había nada aplazado.
- **La pista `extra_semana`** solo se pide si el check no trae logro ni cierra
  el día.
- **Si hay logro y el check cierra el día**: solo sale el logro;
  `_cierreAplazado = true` y `_cierrePendiente` sigue en `true` (el día no se
  marca cerrado sin su ceremonia).
- **Los logros de ritmo** que llegan con la recarga de Hoy durante la
  secuencia van a `_logrosAplazados`; fuera de ella se celebran al momento.
- **Cuándo sale lo aplazado**: `_mostrarAplazados()` (como mucho una cosa por
  llamada: primero los logros, luego el cierre) al volver a la pestaña
  (`didUpdateWidget`, `activa` de `false` a `true`), al final de
  `_cargarDatos` (antes de `_avisoHuevo`, que si no se salta esta vez) y al
  final de un check que no ha enseñado ningún modal. Nunca con el recorrido
  activo ni con una secuencia en curso.
- **Seams**: `DashboardScreen.celebrarLogros` y `DashboardScreen.mostrarCierre`.
- **La valoración** ya no sale tras marcar: el Detalle del hábito pinta, tras
  la valoración media, la fila «¿Cómo te ha ido?»
  (`ValueKey('detalle_como_te_ha_ido')`) si el último registro (el de mayor
  `registroId`) está completado y sin valorar; abre la `ValoracionSheet` y
  guarda con `_editarValoracion`.

## Tarjeta «Así fue tu semana» (T-056)

`widgets/tarjeta_semana.dart` (`TarjetaSemana.mostrarSiToca`), desde
`HomeShell._alEntrar`, **después del gorro y del permiso y solo si no ha salido
ninguna de las dos** (una tarjeta por apertura; el aviso de versión sigue al
final). Sale el primer día de la semana que se abre la app: si
`semana_vista_<usuarioId>` (`SharedPreferences`, con el lunes de la semana del
móvil) no es el lunes de hoy y `/semana-pasada` trae `hayActividad`. Se marca al
enseñarla, o al saber que no hubo actividad; **no** se marca con error de red,
con la pista del alta abierta ni si otra tarjeta ocupó la apertura. Si el
servidor manda una semana que para el móvil no está cerrada (zona distinta), no
sale. **Nunca nombra lo que faltó** (D-70): solo hechos, días completos
(pintados solo llenos), semanales logrados y ritmo; lo vigila
`test/tarjeta_semana_test.dart`. Evento `semana_vista`. Detalle en
`docs/funcionamiento/estructura-de-la-app.md`.

## Los tres widgets de Nori (T-166)

El widget nativo (Kotlin + Glance, `android/app/src/main/kotlin/com/norday/habitos/widget/`)
son **tres widgets, uno por tamaño** (en los Xiaomi no se deja estirar los de
otras apps). Una sola clase, `NoriWidget(diseno)`, con `SizeMode.Exact`; cada
receptor le da su `Diseno`, su `xml/…_info.xml` y su `<receiver>` del manifiesto:

| En la lista | Receptor | `Diseno` | `xml/` | Tamaño |
|---|---|---|---|---|
| «Nori» | `NoriWidgetReceiver` (**no cambiarle el nombre**: los ya puestos dependen de él) | `DOS_DOS` | `nori_widget_info.xml` | 2×2, 110 × 110 dp |
| «Nori pequeño» | `NoriWidgetPequenoReceiver` | `DOS_UNO` | `nori_widget_pequeno_info.xml` | 2×1, 110 × 40 dp |
| «Nori y tus hábitos» | `NoriWidgetAnchoReceiver` | `CUATRO_DOS` | `nori_widget_ancho_info.xml` | 4×2, 250 × 110 dp |

**El 4×2, apagado en la 2.0** (Quim, 12-dic: marcar desde él fallaba en release,
la zona de toque es pequeña y en Dulce corta los hábitos). Su `<receiver>` lleva
`android:enabled="false"` (no sale en el selector; uno ya puesto deja de
funcionar) y `widgetGrandeDisponible = false` (`services/widget_habits.dart`) lo
saca de `receptoresWidgetNori` y de `receptoresPorTamano`, así que la hoja del
Menú ofrece Pequeño y Mediano (el Mediano elegido). **Para encenderlo, las dos
cosas a la vez.** El código del 4×2 (Kotlin, marcar desde el widget, T-249 y
T-250) se queda, con el arreglo de R8 de abajo, para después de la 2.0.

**Vistas previas (T-257).** Cada `*_info.xml` tiene tres cosas distintas:
`previewLayout` (Android 12+, lo que enseña el selector de widgets) apunta a
`layout/widget_nori_muestra.xml` (2×2, con el anillo `drawable/widget_muestra_anillo`),
`…_muestra_pequeno.xml` (2×1) y `…_muestra_ancho.xml` (4×2): copian la disposición
del widget de verdad con vistas de `RemoteViews` y datos de ejemplo («1 de 3»,
Caminar / Leer / Beber agua, de `strings.xml`). `initialLayout` (lo que se ve en
el escritorio hasta el primer pintado) **sigue en `widget_nori_preview*`, neutro y
sin cifras**: unos datos de ejemplo allí parecerían del usuario. `previewImage`
(Android 11 o menos) sigue siendo Nori sola (`widget_nori_muestra`); mostrar el
widget de verdad ahí pide tres PNG renderizados. Las vistas previas generadas por
Glance (Android 15+) no están hechas. Si cambia el diseño del widget, ponerlas al
día a mano.

El 2×1 y el 2×2 no se redimensionan; el 4×2 se estira **hacia abajo** (de 110 a
400 dp; el ancho, fijo: `resizeMode="vertical"`). Los tres nombres completos están en
`lib/services/widget_habits.dart` (`receptoresWidgetNori`) y se pasan a
`WidgetNori.iniciar(nombresAndroid: …)`; `anclar` usa el primero (el 2×2).

**Diseño.** Fondo: si existe `nori_imagen_cuarto` y se abre, el PNG del cuarto
recortado (`ContentScale.Crop`) a todo el widget (en 4×2, solo el rincón de la
izquierda, el 42 % del ancho); solo el 2×1 lleva encima un velo del color de
fondo de la identidad al 55 % (el 2×2 y el 4×2, el cuarto limpio); si no hay
cuarto, el fondo de siempre (color de la identidad con estrellas, neón o lápiz).
Sin sesión no hay cuarto.
- **2×2:** Nori grande abajo a la izquierda (el 80 % del alto con anillo); arriba
  a la derecha, el anillo (56 dp, grosor 5: el arco en `nori_color_acento` y el
  resto en `nori_color_texto_suave` al 30 %) sobre un disco del color de fondo
  al 65 %, con «1/3» (15 sp, negrita) y «hoy» (10,5 sp) dentro, en dos líneas.
  El anillo es un `Bitmap` pintado con `Canvas` (`Anillo.kt`): Glance no dibuja
  arcos. Sin cifras, el texto que toque va también arriba a la derecha.
- **2×1:** Nori a la izquierda y «1 / 3» grande a la derecha, con «hoy» debajo.
- **4×2 (H44, T-249):** una sola pieza. El rincón del cuarto (42 % del ancho)
  con Nori es un `Bitmap` con el borde derecho **fundido** al fondo (`Rincon.kt`:
  degradado de alfa en los últimos 36 dp, `DST_IN`), sin esquina propia por la
  derecha; debajo, el color de la identidad en todo el widget. A la derecha, la
  cabecera (4 dp tras el fundido, 16 arriba): «1 de 5» (17 sp, negrita) y «hábitos
  hoy» (12 sp); con todo hecho, «¡Todo hecho!» en el color de lo hecho, «3 de 3
  hábitos hoy» y Nori `exultante` si hay imagen. Debajo (8 dp), un `LazyColumn`
  con hasta 20 hábitos de `nori_habitos_hoy` que se desplaza (los no hechos
  primero, conservando el orden del JSON). Fila de 31 dp: casilla de 20 dp
  dibujada como `Bitmap` (`Casilla.kt`: aro vacío, aro con sector `c/m` o círculo
  con check), nombre en 14 sp (hecho: suave y tachado) y «c/m» a la derecha.
  Sin hábitos, la frase de hoy.
- Sin sesión: el huevo dormido e «Inicia sesión para ver tu día». Un día nuevo:
  «Empieza cuando quieras», sin cifras ni anillo. TalkBack lee
  `nori_texto_accesible` y, en 4×2, los hábitos con «hecho»/«pendiente».
- **Toques:** la fila entera es la zona tocable. Una fila `tocable` y con id
  lanza `MarcarHabitoAction`, que manda
  `HomeWidgetBackgroundIntent.getBroadcast(nordayhabitos://marcar?id=<id>)` al
  receptor de `home_widget` (declarado en el manifiesto); **no marca nada** en
  Kotlin ni llama al backend: marcar es del callback de Dart (T-250, abajo). Lo demás
  (hecho, de minutos, semanal ya marcado, sin id) y todo lo que no es una fila
  abren la app. El 2×1 y el 2×2 solo abren la app.

**Claves que usa** (contrato del core, `docs/funcionamiento/widget-nori.md`):
las de siempre más `nori_imagen_cuarto` y `nori_habitos_hoy`. Qué se pinta lo
decide `QuePintar.kt` (función pura, con tests JVM en `QuePintarTest.kt`).

**Los hábitos de hoy** los publica `DashboardScreen._publicarProgreso` con
`publicarProgresoDia(habitos: …)`: `habitosParaElWidget` (`dashboard_logica.dart`)
da nombre y si está hecho, con los pendientes primero y luego los hechos, como en
la pantalla de Hoy, y desde T-249 también `id` (`i`), `tocable` (`t`: no hecho, no
de minutos y no un semanal ya marcado hoy) y, solo en un diario de veces con meta
mayor que 1, `completados` y `meta` (`c`, `m`). El core se queda con 20 y solo
escribe los del día de hoy. `QuePintar.parsearHabitos` acepta también el JSON
viejo (sin `i`/`t`/`c`/`m`).

**Marcar desde el widget (H44, T-250; apagado con el 4×2).** Cambia lo de T-009: desde el 4×2 sí se
marca. **R8:** Glance crea `MarcarHabitoAction` por reflexión y, en release, R8
borraba su constructor (`NoSuchMethodException` en `adb logcat`; el toque no
hacía nada). `android/app/proguard-rules.pro` conserva el constructor de toda
`ActionCallback` (`wip-widget-r8`), y `build.gradle.kts` lo usa en release; sin
probar aún en el móvil. `main()` registra `marcarDesdeWidget` (`services/marcar_desde_widget.dart`)
con `HomeWidget.registerInteractivityCallback` (Android; sin esperar, un fallo
solo se anota). Corre en un isolate propio, sin `main()` ni pantalla, y no abre
la app ni lanza ninguna `Activity`. Con `nordayhabitos://marcar?id=<id>`:

1. Lee `nori_habitos_hoy` y `nori_progreso_fecha`. Si la fecha no es hoy (local),
   el hábito no está o no es `t: true`, solo repinta los tres receptores.
2. **Al momento:** en el JSON, `c += 1` si lleva `c`/`m`; `h = true` y `t = false`
   si no lleva `c`/`m` o `c` llega a `m`. Si queda hecho, `nori_hechos += 1` y
   `nori_avance = hechos / total`. Guarda y repinta.
3. **Al servidor:** `ApiServiceHabitos.completarHabito(id)` (de veces: sin
   `minutos`, `clave` ni fecha; el servidor resuelve hoy en la zona del usuario).
   Sin token, no se llama y se deshace el paso 2.
4. **Si falla**, deshace el paso 2 sobre lo que haya entonces en el almacén,
   guarda `nori_aviso_widget` (hora local, ISO) y repinta. Si va bien no hace
   más: Hoy lo recarga y vuelve a publicar la próxima vez que se abra la app.

Un segundo toque al mismo hábito con el primero en vuelo se ignora (un `Set` de
ids en memoria). **No hace** ni sonido, ni celebración, ni Analytics; las monedas
y los logros los da el servidor igual. No marca hábitos de minutos ni con fecha.

**El aviso:** si `nori_aviso_widget` es de hace menos de 2 minutos, el subtítulo
de la cabecera del 4×2 dice «No se pudo marcar» (`widget_nori_no_se_pudo`) en el
color suave, en lugar de «hábitos hoy». Más viejo, nada; no se borra.
Tests: `test/marcar_desde_widget_test.dart` (con el almacén y el servidor
sustituibles, `@visibleForTesting`).

## Dónde se ofrece el widget de Nori (T-009g)

La hoja «Nori en tu pantalla de inicio» (`HojaWidgetNori`; su entrada del Menú
dice «Widget de Nori», `menuWidgetNori`) y la comprobación de
anclaje son del core. Lo que decide esta app es **dónde y cuándo** sale, en
`lib/services/oferta_widget_nori.dart` (`OfertaWidgetNori`):

- **Menú**: una entrada, siempre visible, que abre la hoja con origen `menu` y
  sin «Ahora no». Va antes de «Invitar». Es la persona quien la pide.
- **Primer cierre del día**: una vez, con origen `cierre_dia` y «Ahora no».
  Sale al final de `_cerrarDia` (`dashboard_screen.dart`), y solo si en ese
  cierre no ha salido ya otra hoja (`hojaAbierta`): la del primer día del
  invitado, la de Huevo o la valoración de Play. Si ya salió alguna, espera
  al siguiente cierre.
- **Tarjeta «Así fue tu semana»**: un enlace discreto que abre la hoja con
  origen `semana` y «Ahora no». Sale una vez.

Las dos marcas, en SharedPreferences:

| Clave | Cuándo se guarda |
|---|---|
| `widget_ofrecido_cierre` | justo antes de abrir la hoja del cierre (ya sabemos que no hay widget y que la pantalla sigue montada) |
| `widget_ofrecido_semana` | al tocar el enlace de la tarjeta |

A quien ya tiene el widget (`WidgetNori.tieneWidget()`) no se le ofrece ni en el
cierre ni en la semana. El Menú, sí.

**Por qué no pisa a los otros avisos.** Un cierre puede traer varias hojas
(el primer día del invitado, la valoración de Play, la de Huevo). Solo se
abre una: las
demás tienen prioridad y, si una sale, la del widget no se pide en ese cierre ni
se marca. Así no se apilan tres hojas seguidas, y la del widget no se pierde: se
ofrece en el cierre siguiente, porque su marca no se ha puesto.

Los eventos `widget_ofrecido`, `widget_anadir_pulsado` y `widget_ahora_no` los
manda la hoja del core, con el `origen` que le pasa esta app.

## Qué se mide del widget de Nori (T-009h)

`lib/services/medir_widget_nori.dart` (`MedirWidgetNori`), con tres eventos que
solo puede saber la app y una propiedad de usuario. Sin datos de hábitos.

| Qué | Cuándo |
|---|---|
| `widget_abre_app {arranque: frio}` | la app arranca en frío tocando el widget (`HomeWidget.initiallyLaunchedFromHomeWidget`) |
| `widget_abre_app {arranque: caliente}` | se toca el widget con la app ya abierta (`HomeWidget.widgetClicked`) |
| `widget_anadido` | `comprobar()` ve el widget y la marca `widget_nori_tenia` no era `true`: una vez por cada paso de no tenerlo a tenerlo. Lleva `tamanos` (`grande,mediano`, de `WidgetNori.tamanosPuestos()`); si no se saben, va sin él. `iniciarWidgetHabits` pasa `receptoresPorTamano` (mediano = 2×2, pequeño = 2×1, grande = 4×2) y la línea del grande sale de `widgetGrandeLinea` (`TextosApp.widgetGrande`) |
| propiedad `tiene_widget` = `si`/`no` | cada `comprobar()`, para comparar en Firebase a quien lo tiene con quien no |

`alArrancar()` (una vez por proceso) va en `main()`, tras iniciar el widget y
Firebase. `comprobar()` va también al volver a primer plano
(`didChangeAppLifecycleState` de `HomeShell`), con o sin sesión. Nada lanza.
El widget abre la app sin URI, por eso en frío y en caliente solo se distingue
por la vía de entrada.

Los de la hoja los manda el core: `widget_ofrecido`, `widget_anadir_pulsado` y
`widget_ahora_no`.