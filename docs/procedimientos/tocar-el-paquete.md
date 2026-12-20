# Tocar el paquete (`norday_flutter_core`)

Movido tal cual del `CLAUDE.md` (sección «Tocar el paquete»).

Un cambio en `norday_flutter_core` no llega solo: se mergea y se tagea
allí, se cambia aquí el `ref:` al tag nuevo y se hace
`flutter pub upgrade norday_flutter_core`, porque pub cachea el commit
resuelto. Antes de probar, comprobar el `resolved-ref` del `pubspec.lock`.
Para probar una rama del core sin tag, `pubspec_overrides.yaml` con
`path: ../norday_flutter_core`, que no se commitea (está en `.gitignore`).

**Core fijado por `v0.72.0`** (20-dic-2026: `LineaGanado`, lo ganado en el detalle, D-126): `resolved-ref` `a5da994ce3a8729c4ba3b5512a789e3c75ccdc19`; del lock, solo las tres líneas del core. Antes, `v0.71.0` (20-dic-2026: «¿Cómo nos conociste?» y la valoración de Play, D-132): `resolved-ref` `98c041a04ab36d2e03f94026cbed474893a4199f`. Del lock cambiaron solo las tres líneas del core (`in_app_review` ya estaba). **Al pasar de la 0.65 a la 0.71 se quitó `lib/orientacion.dart` y su test**: `fijarOrientacionVertical()` está en el core desde la 0.68 y, con las dos, el nombre era ambiguo en `main.dart`. Lo demás que trae el salto, según el `CHANGELOG` del core: los efectos de sonido van a la mitad y los calla el modo silencio (0.70); en Dulce, el velo de las hojas con el color de la identidad (0.66); «Guarda a Nori» junta al invitado con la cuenta que ya existe (0.66 y 0.70; el backend de producción ya tiene `/juntar`); `X-Norday-App` en todas las peticiones (0.66); y piezas que Habits aún no usa (`PanelMenuNorday` nuevo y «Cerrar sesión» en el Perfil, que son de T-266; `CatalogosCore.categoria`; `ApartadoDesplegable`). Antes, `v0.65.0` (la 2.0, publicada el 15-dic-2026: el cuarto de Nori, la tienda nueva, Logros con series, la bienvenida de tres opciones, el invitado y el widget): `resolved-ref` `25ec6445f7cb35904b1036c581c5559d70e6c08c`. Antes, `v0.63.0` (25-nov-2026: compartir a Nori con `TarjetaNori` y `alCompartir`, la mini Nori por toda la altura y el check vivo más rápido): `resolved-ref` `f5f0e97e13bd6bd7f116ba40cfc75c164f4066ae`. Antes, `v0.62.0` (23-nov-2026, para la primera mini: la versión recomendada, «Alimentar» arriba y Nori reacciona al comer, «Saber más», `escribirANorday`, la pista de la tienda y `AnalyticsCore.pistaVista`): `resolved-ref` `e8f8994774c91ae8e28dde574d37b4c04e7c0670`. Antes, `v0.61.0` (`6aba27e`): el aviso de versión nueva de Play, el interruptor «Avisos de Norday», los datos del widget de Nori, las ayudas con rastro y el fundido del ramo. Trae `home_widget` (transitiva). La 1.3.0+11 de Play salió con `v0.59.1` (`c9cd3a5`). El `pubspec.lock` se versiona;
al cambiar de tag, comprobar que dice `source: git`, el `ref:` nuevo y el
`resolved-ref` que da `git rev-parse <tag>^{commit}` en el core.
