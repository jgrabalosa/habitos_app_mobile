# Pistas de Nori «la primera vez»

Notas cortas que explican una regla cuando aparece por primera vez.
`PistasNori` (`lib/services/pistas_nori.dart`) decide y apunta; `NotaPista`
(`widgets/nota_pista.dart`, sobre `BurbujaContexto` del core) la pinta. Una
pista es un `id`: el servicio no sabe qué dice.

- **Una vez por cuenta y móvil**: `pista_vista_<usuarioId>_<id>`. Se marca al
  enseñarla, no al cerrarla.
- **Como mucho una al día** (`pista_ultima_fecha_<usuarioId>`, fecha del
  móvil): las demás esperan, sin marcarse.
- **Nunca con la pista del alta** (`RecorridoOnboarding.activo`) **ni con otra
  nota abierta**. Nada sale por abrir la app: cada una, en su momento.
- **Va en la lista, junto a lo que explica, y empuja el resto**: nunca flota
  encima. Se cierra tocándola. Con «reducir movimiento», sin fundido.
- **Se mide** con `AnalyticsCore.pistaVista(id)` (`pista_vista`, parámetro
  `pista`).

**Las de Hoy** (`DashboardScreen`, `_evaluarPistas` y `_ofrecerPista`):
`esta_semana` bajo el título «ESTA SEMANA», `semana_cerrada` bajo la tarjeta
del ritmo, `extra_semana` bajo el hábito recién completado (no se pide si el
check trae logro o cierra el día: no se gasta) y `logros` («¡Una serie nueva!
En Menú › Mis logros las tienes todas.», tras la celebración de un logro, bajo
la tarjeta del ritmo).

**Las del cuarto** las pinta el core (`PistasCuarto.cuarto` y
`PistasCuarto.primeraComida`): `home_shell.dart` le pasa
`intentarPista: (id) => PistasNori.intentar(id, usuarioId: …)` y
`cerrarPista: PistasNori.cerrar`, así que valen las mismas reglas.

**Añadir una pista:** su `static const` en `PistasNori`; su texto en los tres
ARB (`pista…`); en su momento, `await PistasNori.intentar(id, usuarioId: …)` y,
si devuelve `true`, pintar `NotaPista` hasta que se toque y llamar a
`PistasNori.cerrar(id)` al cerrarla o salir. Un test por pista: sale la
primera vez y no la segunda (`test/pistas_nori_test.dart`).
