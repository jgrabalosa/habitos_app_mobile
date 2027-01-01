# Los widgets de Nori (Android)

Kotlin + Glance, en `android/app/src/main/kotlin/com/norday/habitos/widget/`.
El contrato de claves y la parte común son del core (`widget-nori.md` del
paquete). Lo de Dart de esta app, en `lib/services/widget_habits.dart`,
`marcar_desde_widget.dart`, `oferta_widget_nori.dart` y
`medir_widget_nori.dart`.

## Tres widgets, uno por tamaño

Uno por tamaño porque en los Xiaomi no se estiran los de otras apps. Una sola
clase, `NoriWidget(diseno)`, con `SizeMode.Exact`; cada receptor le da su
`Diseno`, su `xml/…_info.xml` y su `<receiver>`:

| En la lista | Receptor | `Diseno` | `xml/` | Tamaño |
|---|---|---|---|---|
| «Nori» | `NoriWidgetReceiver` (**no cambiarle el nombre**: los ya puestos dependen de él) | `DOS_DOS` | `nori_widget_info.xml` | 2×2, 110 × 110 dp |
| «Nori pequeño» | `NoriWidgetPequenoReceiver` | `DOS_UNO` | `nori_widget_pequeno_info.xml` | 2×1, 110 × 40 dp |
| «Nori y tus hábitos» | `NoriWidgetAnchoReceiver` | `CUATRO_DOS` | `nori_widget_ancho_info.xml` | 4×2, 250 × 110 dp |

**El 4×2 está apagado**: su `<receiver>` lleva `android:enabled="false"` (no
sale en el selector; uno ya puesto deja de funcionar) y
`widgetGrandeDisponible = false` (`widget_habits.dart`) lo saca de
`receptoresWidgetNori` y `receptoresPorTamano`. **Para encenderlo, las dos
cosas a la vez**, y probarlo en la APK release. Su código se queda.

El 2×1 y el 2×2 no se redimensionan; el 4×2 se estira hacia abajo (110 a
400 dp, `resizeMode="vertical"`). `WidgetNori.iniciar(nombresAndroid: …)`
recibe `receptoresWidgetNori`; `anclar` usa el primero (el 2×2).

**Vistas previas.** `previewLayout` (Android 12+, el selector) apunta a
`layout/widget_nori_muestra*.xml`, que copian el widget con datos de ejemplo
de `strings.xml`. `initialLayout` (el escritorio hasta el primer pintado) va a
`widget_nori_preview*`, **neutro y sin cifras**: unos datos de ejemplo ahí
parecerían del usuario. `previewImage` (Android 11 o menos) es Nori sola. Las
vistas generadas por Glance (Android 15+) no están hechas. Si cambia el
diseño, las muestras se ponen al día a mano.

## Diseño

Fondo: el PNG del cuarto (`nori_imagen_cuarto`) recortado a todo el widget (en
4×2, el rincón izquierdo, el 42 % del ancho); solo el 2×1 lleva encima un velo
del fondo de la identidad al 55 %. Sin cuarto (o sin sesión), el fondo de la
identidad. Qué se pinta lo decide `QuePintar.kt` (función pura, tests JVM en
`QuePintarTest.kt`), con dos tamaños de letra (`EstiloWidget`).

- **2×2:** Nori grande abajo a la izquierda; arriba a la derecha, el anillo
  (56 dp, `Anillo.kt`: Glance no dibuja arcos) sobre un disco del fondo al
  65 %, con «1/3» y «hoy» dentro.
- **2×1:** Nori a la izquierda y «1 / 3» grande, con «hoy» debajo.
- **4×2:** el rincón con Nori (`Rincon.kt`, borde derecho fundido al fondo) y,
  a la derecha, «1 de 5 hábitos hoy» (con todo hecho, «¡Todo hecho!» y Nori
  `exultante`) y una lista desplazable de hasta 20 hábitos, pendientes
  primero. Casilla de 20 dp (`Casilla.kt`: aro, aro con sector `c/m` o
  círculo en `nori_color_exito` con el check en `nori_color_tinta_exito`); el
  nombre hecho, suave y tachado.
- Sin sesión: el huevo dormido e «Inicia sesión para ver tu día». Día nuevo:
  «Empieza cuando quieras», sin cifras. TalkBack lee `nori_texto_accesible`.
- **Toques:** el 2×1 y el 2×2 abren la app. En el 4×2, una fila `tocable`
  lanza `MarcarHabitoAction`, que manda `nordayhabitos://marcar?id=<id>` al
  receptor de `home_widget`; lo demás abre la app. Kotlin no marca nada.

## Los hábitos de hoy

`DashboardScreen._publicarProgreso` → `publicarProgresoDia(habitos: …)` con
`habitosParaElWidget` (`dashboard_logica.dart`): nombre, hecho, `id` (`i`),
`tocable` (`t`: no hecho, no de minutos, no semanal ya marcado) y, en un
diario de veces con meta > 1, `c` y `m`. El core guarda 20 y solo los de hoy.
`QuePintar.parsearHabitos` acepta también el JSON sin `i`, `t`, `c` ni `m`.

## Marcar desde el widget (solo con el 4×2)

`main()` llama a `registrarMarcarDesdeWidget()`
(`HomeWidget.registerInteractivityCallback`). `marcarDesdeWidget` corre en su
isolate, sin pantalla:

1. Lee `nori_habitos_hoy` y `nori_progreso_fecha`. Si no es hoy o el hábito no
   es `t: true`, solo repinta.
2. Al momento: suma `c` o marca hecho; si queda hecho, sube `nori_hechos` y
   `nori_avance`. Guarda y repinta.
3. Llama a `ApiServiceHabitos.completarHabito(id)`. Sin token, deshace.
4. Si falla, deshace, guarda `nori_aviso_widget` y repinta: durante 2 minutos
   la cabecera dice «No se ha podido marcar».

Un segundo toque con el primero en vuelo se ignora. Sin sonido, celebración ni
Analytics. **R8:** Glance crea `MarcarHabitoAction` por reflexión; la regla de
`android/app/proguard-rules.pro` conserva el constructor de toda
`ActionCallback`. Tests: `test/marcar_desde_widget_test.dart`.

## Dónde se ofrece

La hoja «Nori en tu pantalla de inicio» es del core; esta app decide dónde
(`OfertaWidgetNori`):

- **Menú** («Widget de Nori»), siempre, sin «Ahora no» (`origen: menu`).
- **Primer cierre del día**, una vez (`cierre_dia`), solo si en ese cierre no
  salió otra hoja; si salió, espera al siguiente. Marca
  `widget_ofrecido_cierre`, justo antes de abrir.
- **«Así fue tu semana»**, un enlace, una vez (`semana`). Marca
  `widget_ofrecido_semana`, al tocarlo.

A quien ya lo tiene (`WidgetNori.tieneWidget()`) solo se le ofrece en el Menú.
Los eventos de la hoja (`widget_ofrecido`, `widget_anadir_pulsado`,
`widget_ahora_no`) los manda el core con el `origen` de la app.

## Qué se mide

`MedirWidgetNori`, sin datos de hábitos. Nada lanza.

| Qué | Cuándo |
|---|---|
| `widget_abre_app {arranque: frio}` | la app arranca tocando el widget |
| `widget_abre_app {arranque: caliente}` | se toca con la app abierta |
| `widget_anadido` | `comprobar()` lo ve y `widget_nori_tenia` no era `true`; lleva `tamanos` si se saben |
| propiedad `tiene_widget` (`si`/`no`) | cada `comprobar()` |

`alArrancar()` va en `main()`; `comprobar()`, también al volver a primer plano.
