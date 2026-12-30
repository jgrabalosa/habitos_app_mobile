# Textos (catálogos ARB y catálogos del backend)

Las reglas de cada sesión (sin literales, dos catálogos, caída obligatoria,
`gen-l10n`) están en el `CLAUDE.md`. Aquí, el detalle.

- **Siete claves duplicadas a propósito** en los dos catálogos: `comunContinuar`
  (solo la usa el core), `dashCompletados` (solo la app), `logrosTitulo` («Mis
  logros» en el Menú, «Logros» en la pantalla del core), `navHoy`, `cancelar`,
  `perfilTitulo` y `plantillaBeberAgua`. Las demás, al cambiar una se cambia en
  los dos sitios.
- **Antetítulos**: en texto normal en el `.arb`; las mayúsculas las pone
  `Antetitulo` (`identidad_ui.dart`).
- **Catálogos del backend**: llegan con `codigo` y se traducen con
  `CatalogosCore` (categorías, productos, niveles y logros). Las 10 categorías
  de serie las traduce el core: aquí no hay claves `cat*` para ellas. Las
  categorías propias no tienen traducción: sale el nombre del backend.
- **Una excepción al texto crudo del backend**: el 409 de crear o renombrar una
  categoría (nombre repetido o tope de 20) se enseña con el texto del servidor
  bajo el campo (`ApiServiceHabitos.mensajeDelServidor`), porque la app no sabe
  cuál de los dos es. Cualquier otro fallo usa los textos de la app
  (`catErrorGuardar`, `catErrorBorrar`).
- **«Monedas»** (coins, moedas), siempre con la palabra entera; las claves del
  `.arb` conservan su nombre.
- **Nori es chico en los tres idiomas**: «contento» y «adulto», «o Nori», y
  «he/him» en inglés, nunca «it». También en la ficha de Play
  (`store/ficha-play/`).
