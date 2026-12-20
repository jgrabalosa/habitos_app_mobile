# Estructura de la app

Ver también `conexion-con-el-core.md`, `habitos-de-minutos.md` y
`widget-nori.md`.

## Carpetas de `lib/`

- `screens/` — `HomeShell` (pestañas Hoy, Nori y Hábitos, y el Menú), Hoy
  (`dashboard_screen.dart` y `dashboard_logica.dart`, sus decisiones sin
  widgets ni red), la lista, el Detalle, el formulario, las ideas
  (`abrirAltaHabito` va al formulario vacío si no queda ninguna), Invitar y
  Cómo funciona.
- `services/` — la API y Analytics de hábitos, Crashlytics y lo demás de la
  app. `rutas_externas.dart` ignora los intents con datos que llegan con la
  app abierta y los apunta en Crashlytics (`RutaExternaIgnorada`).
  `al_volver.dart` reúne todo lo de volver a primer plano. `clave_envio.dart`
  da el UUID v4 de cada envío de minutos (`Random.secure()`).
- `models/` — `Habito` (`UnidadHabito`: veces o minutos), lo que manda `/hoy`,
  las reglas de minutos, `Registro` (origen `MANUAL`/`ENFOQUE`), plantillas,
  iconos y la semana pasada.
- `l10n/` — los ARB, `Catalogos` (logros de hábito y la pausa) y los textos
  que se calculan (`textos_minutos.dart`, `textos_objetivo.dart`,
  `textos_habits.dart`).

## El alta nueva y las tarjetas al entrar

- **Alta nueva** (en `HomeShell`): `PresentacionNori` (una `TarjetaNovedad` del
  core, bloqueante, con tu Nori en el huevo y el interruptor del sonido),
  el formulario real del primer hábito y, si se guarda, la pista de tres pasos sin cambiar de pestaña: el círculo del hábito,
  la pestaña de Nori y el botón Menú (anclas `checkHabito`, `pestanaNori`,
  `menu`; sin hábitos, `pestanaHabitos`). Nada de esto sale a quien no es alta.
- **Al abrir, quien ya usaba la app** (`_alEntrar`, nunca con el recorrido
  activo): como mucho una tarjeta por apertura. «¿Cómo nos conociste?», si
  toca, va sola. Si no: el gorro; si no salió, el permiso de avisos; si
  ninguno, «Así fue tu semana». El aviso de versión nueva va después.
- Las cuatro tarjetas de novedad (presentación, gorro, permiso y semana) son
  la `TarjetaNovedad` del core. Antes, `FaseNori.asegurar(usuarioId)` deja en
  `faseMascotaNotifier` la fase real de Nori; nunca lanza.
- **«¿Cómo nos conociste?»**: pantalla del core, una vez por móvil (la marca es
  del core) y nunca el primer día (D-157, `preguntarDesdeElSegundoDia`). La respuesta, también «Saltar» (`SALTADO`), va al backend sin la
  cuenta (`POST /api/como-nos-conociste`); si no llega, se reintenta en cada
  apertura. Seam `HomeShell.preguntarComoNosConociste`, apagado en todos los
  tests por `test/flutter_test_config.dart`.
- **El regalo del gorro** (`widgets/regalo_gorro.dart`): sale si no es alta
  nueva, el catálogo trae `PRENDA_GORRO_NOEL` gratis hoy (fecha del móvil), no
  lo tiene y no tocó «Ahora no». Si fallan catálogo o inventario, no sale.
  «Ahora no» (o atrás) no compra y deja `regalo_gorro_ahora_no_<usuarioId>`.
  El botón compra (un 409 cuenta como hecho) y, si no lleva nada en `Cabeza`,
  lo equipa. Si la compra falla, la tarjeta sigue abierta con el error; si
  falla equipar, se cierra. Deja de salir sola al acabar la oferta. Eventos
  `regalo_gorro_visto` y `regalo_gorro_cogido` (`ok`, `ya_lo_tenia`, `fallo`).
- **El permiso de avisos**, nunca sin explicar por qué. Tres sitios: al elegir
  la hora del recordatorio en el formulario (`PermisoAvisos.desdeFormulario`;
  con plantilla, que trae hora, al guardar); tras la pista del alta; y una vez
  en una apertura normal. La tarjeta no sale con permiso, con el permiso
  bloqueado en ajustes ni con la marca `permiso_avisos_ofrecido` (por móvil, no
  por cuenta), que se pone al enseñarla o al enseñarse el diálogo del
  formulario. Eventos `permiso_avisos_ofrecido` (`origen`: `alta`/`apertura`) y
  `permiso_avisos`.
- **«Así fue tu semana»** (`widgets/tarjeta_semana.dart`,
  `ApiServiceHabitos.getSemanaPasada`): una vez por semana ISO del móvil
  (`semana_vista_<usuarioId>` guarda el lunes atendido). La marca se pone al
  enseñarla o si no hubo actividad; no con error de red, con la pista del alta
  ni si otra tarjeta ocupó la apertura. Si la semana del servidor no acaba
  antes del lunes del móvil, ni sale ni se marca. **Solo lo hecho, nunca lo
  que faltó**: «Hiciste N de M», días completos como celdas llenas, los
  semanales completos, el ritmo (sin color de alarma si baja) y el hábito que
  más sube. Evento `semana_vista`.

## Hoy, Hábitos y el Detalle

- **Tocar un hábito abre siempre el Detalle**, en Hoy y en Hábitos; editar,
  desde el lápiz del Detalle. **«Pausar» vive solo en el Detalle**; la fila de
  Hábitos solo tiene «Reanudar» en los pausados.
- **El check se pinta al momento** (pinta, publica el progreso y suena antes
  del `await`) y vuelve a pendiente con un aviso si la red falla.
  `_checksEnVuelo`: un solo envío por hábito.
- **Estados vacíos** con `EstadoVacio` del core: Hoy sin hábitos («Crear mi
  primer hábito») y Hábitos sin ninguno. Con hábitos y ninguno en el filtro,
  `habitosSinFiltro`.
- **Hábitos** que no ha llegado a cargar nunca enseña `EstadoError`, no el vacío;
  con la lista ya cargada, la deja y avisa.
- **El Detalle** carga con esqueleto y, si falla sin datos, `EstadoError` con
  «Reintentar» (el `SnackBar` solo si ya había datos). Cada registro de
  «Últimos registros» enseña lo ganado (`monedas`, `xp`, `logros`, que el
  backend saca de `ReversionRegistro`): los logros en su línea, nombrados con
  `CatalogosCore.logro`, y `LineaGanado` del core. Las monedas incluyen las de
  sus logros. Sin datos o todo a 0, nada. Si el último registro está completado
  y sin valorar, la fila «¿Cómo te ha ido?» abre la `ValoracionSheet`.
- **El icono del hábito**: el catálogo vive en la app (`iconos_habito.dart`,
  código = nombre en `LucideIcons`). `Habito` y `PlantillaHabito` guardan el
  código y su getter `icono` lo busca: una sola fuente. Un código nulo o
  desconocido da `sparkles`, nunca falla; desde cero, también `sparkles`. **Un
  código no se renombra nunca** (está en el backend): si Lucide renombra un
  icono, se cambia el `LucideIcons.*`, no la clave. Añadir uno: su línea, su
  nombre en los tres ARB y su caso en `nombreIconoHabito`. Sin color propio:
  `IconoHabito` (20, `textMuted`), igual al completarse. Al editar sin tocarlo
  se manda nulo y el backend conserva el que hubiera.
- **Categorías propias**: una hoja para crear y cambiar
  (`widgets/hoja_categoria.dart`): nombre de 2 a 30, recortado, y 16 emojis o
  ninguno. Se abre desde «+ Nueva categoría» del formulario y el chip «+» de
  Hábitos. Mantener pulsada una propia (las globales no responden) ofrece
  cambiar o borrar; los hábitos de una borrada pasan a «sin categoría» (lo hace
  el backend). Llevan emoji, no icono, y la app no enseña su color. Orden de
  la fila: «Todas», de más a menos hábitos (empate por nombre sin tildes), y
  el «+» (`ordenarCategorias`); la etiqueta lleva ` · N`, pausados incluidos.
- **Las pantallas encima del shell** (Detalle, Formulario, Ideas, Cómo funciona
  e Invitar) van con `FondoIdentidad.habitacion()` y barra transparente. El
  formulario es una `SuperficieIdentidad`; ningún `OutlineInputBorder` suelto.
- **Las hojas de abajo** se abren con `mostrarHojaNorday`
  (`widgets/hoja_norday.dart`): forma, fondo y barrita los pone el tema;
  nadie pasa `shape` ni `backgroundColor`.

## Compartir

- **El cierre del día**: si la ceremonia devuelve `compartir`,
  `PostalCierre` captura `TarjetaCierreDia` (PNG de 1080 × 1350) con la figura
  del día, la fecha y «N hábitos hechos». **Nunca los nombres de los
  hábitos.** Sin red, igual. Evento `cierre_compartido`. Ese día no se pide la
  valoración.
- **Mi Nori**: `PostalNori` con `TarjetaNori.de` del core (`norday-nori.png`).
  Espera a las imágenes de las prendas, con plazo de 6 s. Evento
  `nori_compartido`.

## La valoración de Play

**Una sola vez por móvil.** La marca y la llamada son del core
(`ValoracionPlay.pedirSiToca`); el momento, de `DashboardScreen`, el que llegue
antes: tras la ceremonia del primer día completado, o desde el tercer día de
uso (días con algún check: `resena_dias_uso`), tras el primer check del día
si no sale otro modal ni hay nada aplazado (`resena_pendiente`, que también
vale si ya estaba puesta). Si ese cierre sale «Guarda a Nori» o se comparte,
espera. Sin preguntas antes, sin botón y nada encima (normas de Google).
Evento `resena_pedida` (`momento`: `cierre`/`check`); Google no dice si enseñó
la tarjeta. `ValoracionPlay.solicitar` está apagada en todos los tests.

## «Guarda a Nori» para el invitado

Solo si la sesión es de invitado; siempre con «Más tarde», sin insistir.

1. **Primer día completo**: tras la ceremonia, si no se compartió, en lugar
   de la valoración. Marcas `muro_primer_dia_visto` y `muro_primer_dia_fecha`.
2. **Nori sale del huevo o 3 días de uso**: una vez (`muro_huevo_visto`), en
   momentos tranquilos; nunca con el recorrido ni el día del aviso 1.

## La pestaña de Nori y el Menú

- La pestaña de Nori se rotula con `nombreMascotaNotifier` o «Nori».
  `HomeShell.pantallaNoriZona` (encendido) monta `MascotaScreen` en modo zona:
  la casa, la tarjeta del momento y las hojas Comer, Vestir y Decorar. Con una
  hoja abierta se esconden las pestañas, el `PageView` no se desliza y el atrás
  lo atiende la hoja. Con el interruptor, la tienda del Menú abre el
  escaparate y «Probar» vuelve a Nori; sin pausas, «Ir a la tienda» abre
  «Comida y pausas».
- El Menú es `PanelMenuNorday` del core (`mostrarMenuShell` dice las entradas):
  «Guarda a Nori» (solo invitado), Apariencia, Tienda, Mis logros, Widget de
  Nori, Invitar a un amigo, Mi cuenta y Cómo funciona. «Cerrar sesión» está en
  el Perfil, con la confirmación del core; `_logout` va a la bienvenida con
  `pushAndRemoveUntil`.
- **El icono de los avisos** es `ic_stat_norday` (Nori, blanco sobre
  transparente, de marketing), `default_notification_icon` de FCM con
  `notificacion_acento`. No se genera: se piden a marketing los cinco PNG. Lo
  vigila `test/android_manifest_test.dart`.

## Las piezas de `widgets/`

`identidad_ui.dart` (tarjeta de hábito, chip de frecuencia, celda del heatmap,
`formaCeldaElegible`, `Antetitulo`, `IconoHabito`),
`estados_hoy.dart` (carga, vacío, error y `FiguraDelDiaHoy`),
`tira_semana.dart`, `cabecera_otro_dia.dart`, `chevron_detalle.dart`,
`transito_fila.dart` y el resto (paneles, hojas, tarjetas). Son de dominio en
lo que dicen, así que se quedan aquí. Despachan por `FormaIdentidad` con un
`switch` exhaustivo y sacan los radios de `IdentidadPaleta`: una pieza nueva de
Hoy lo sigue. En Neotokyo+ las tarjetas usan `FiloNeon` (latiendo pendiente,
encendido hecho, fijo si no se puede marcar); en Dulce, lápiz (`BordeLapiz`, lo
hecho a rayas). El acento como texto va en `pointsText`/`successText`, nunca en
`points`/`primary`.

**Medidas de Hoy:** tarjeta de ~84 dp, separación de 8 solo en Hoy (12 en el
resto), check de 44 con área de 56. `FiguraDelDiaHoy` mide el 16 % del alto,
entre 112 y 144, y solo ocupa sitio desde el primer hábito hecho (D-158). La
mini Nori (`MiniMascota`, 56) va en la fila del título de la primera sección
(`TituloSeccion.acompanante`): «Hoy» o, si hoy no toca nada, «Esta semana». La
barra de abajo es la del core (`barraNavegacionIdentidad`).

## «Cómo funciona»

Ocho apartados (`ApartadoComoFunciona`, en el orden de la app), uno abierto
cada vez; `abrirComoFunciona(context, apartado)` es el «Saber más» de los «?».
**Las cifras de sus textos salen del backend** (`ParametrosPremio`,
`MascotaService`): si cambian allí, se cambian en los tres ARB. «Ver otra vez
la guía» repite los tres pasos. «Escríbenos»: `escribirANorday` a
`hola@norday.app`, asunto «Norday Habits» (el `mailto` va en `<queries>`).
Medición `como_funciona_<id>`. **Todo `AyudaCampo` de `lib/` lleva `id`**
(`test/ayudas_id_test.dart`).

## Tras un check

**Un solo modal por gesto.** Prioridad: logro > cierre del día > lo demás.
`_trasCompletar` corre con `_secuenciaEnCurso`.

- No cuentan como modal la animación de puntos ni el `SnackBar` del extra
  semanal. El cierre cuenta como uno con, como mucho, una hoja detrás
  (compartir, primer día, valoración, huevo o widget).
- La valoración y la pista `extra_semana` solo si el check no trae logro ni
  cierra el día.
- Logro y cierre a la vez: solo el logro; el cierre queda aplazado y el día no
  se marca cerrado sin su ceremonia. Los logros de ritmo que llegan durante la
  secuencia, a `_logrosAplazados`.
- Lo aplazado sale con `_mostrarAplazados()` (una cosa cada vez, logros
  primero): al volver a la pestaña, al final de `_cargarDatos` y tras un check
  sin modal. Nunca con el recorrido ni con una secuencia en curso.

## El icono de la app y el arranque (`store/`)

El icono es Nori, de marketing: tres capas de 1024 sin margen
(`icono_nori_frente.png`, `_fondo.png`, `_monocromo.png`), el cuadrado para
Android 7 (`icono_nori_legado_512.png`) y el redondo (`ic_launcher_round`, a
mano: `flutter_launcher_icons` no lo genera). **La 2.0 y la 2.1.0 llevaron el
gorro de Papá Noel** (`icono_noel_frente.png` e `icono_noel_legado_512.png`, que
se quedan en `store/`; fondo y monocromo, los de siempre); la 2.1.1 ya no. Para
otra Navidad: esas dos líneas del `pubspec.yaml` a `icono_noel_*`, `dart run
flutter_launcher_icons` y rehacer el redondo desde el legado de 512 (reducido con
Lanczos, con una máscara circular dibujada a 4× y reducida igual). Cambiar de
diseño es lo mismo con los tres PNG nuevos y el cuadrado rehecho.

El arranque: Nori en el centro y la brújula con «Norday» abajo, sobre
`#0A1628`: `store/arranque_android12.png`, `assets/branding/arranque_centro.png`
(Android 7-11 y `SplashGenerico`, a 288 dp) y `arranque_marca.png` (200 × 80
dp, a 60 dp del borde). La del sistema y `SplashGenerico` se ven igual: si se
toca una, la otra. Se regenera con `dart run flutter_native_splash:create`.
