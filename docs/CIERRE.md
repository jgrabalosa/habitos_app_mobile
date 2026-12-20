# Norday Habits — estado al cerrar (dic-2026)

Habits queda en pausa tras la 2.1 (Quim, 20-dic-2026). Este documento dice en
qué estado queda, qué hay que respetar si se retoma y qué falta, con su
condición. Al retomar, lo primero: `CLAUDE.md`, este fichero y el
`CHANGELOG.md`.

## Qué es y en qué estado queda

- App Android de hábitos del ecosistema Norday (`com.norday.habitos`), en
  Producción en Google Play desde el 22-oct-2026. Qué hace: `README.md`.
- **Última versión: 2.1.0 (14)**, con el core `v0.73.0` (`601436e`). Estado y
  fecha de publicación: el `CHANGELOG.md`. La anterior, 2.0.0 (13), el
  15-dic-2026 con `v0.65.0`. Versión mínima en el backend: 13 (`version_app`).
- **Backend** (`habitos-app`): la 2.1 necesita `bf1f9d6` o posterior (V50 y
  V51): lo ganado en el detalle (D-126) y `POST /api/como-nos-conociste`
  (D-132). Contra la V49, el detalle no enseña lo ganado y la respuesta se
  reintenta en cada apertura. Dónde está cada entorno: `docs/despliegue.md`
  del backend.
- **Tests**: 98 ficheros en `test/` (894 tests, 11 saltados, el 20-dic);
  `flutter analyze` y `flutter test` en verde.

## Decisiones que siguen en vigor (respetarlas si se retoma)

- **Motor vs Disparadores**: lo genérico, en `norday_flutter_core`; aquí solo
  lo que sabe de hábitos (`CLAUDE.md`).
- **El backend manda** en la identidad equipada y en lo que tiene el usuario;
  ningún `productoId` cableado (`identidad-equipada.md`).
- **Textos**: ninguna pantalla con literales; caída obligatoria al nombre del
  backend; «monedas» con la palabra entera; Nori es chico (`textos.md`).
- **Un solo modal por gesto**: logro > cierre del día > lo demás
  (`estructura-de-la-app.md`, «Tras un check»).
- **Tocar un hábito abre siempre el Detalle**; «Pausar» vive solo ahí.
- **«Así fue tu semana» nunca nombra lo que faltó.**
- **La valoración de Play, una sola vez por móvil**, sin preguntas antes ni
  nada encima: tras el primer día completado o, desde el tercer día con algún
  check, tras el primer check del día. **«¿Cómo nos conociste?», una vez por
  móvil**, al final de la presentación de Nori o al abrir la app (D-132).
- **La postal del cierre nunca lleva nombres de hábitos**; la de invitar es
  4:5 (`docs/decisiones/`).
- **Iconos de hábito**: el catálogo vive en la app; un código no se renombra
  nunca (`docs/decisiones/`).
- **Pistas de Nori**: una vez por cuenta y móvil, como mucho una al día, nunca
  con la guía (`pistas-nori.md`).
- **Permiso de avisos**: nunca sin explicar por qué; la tarjeta, una vez por
  móvil.
- **El invitado** no tiene «Cerrar sesión»; se guarda con «Guarda a Nori»
  (`cuenta-invitado-habits.md`).
- **Idioma y zona**: dos preferencias independientes (`idioma-y-zona.md`).
- **Variantes**: `--flavor` siempre; `lib/entorno.dart` no se quita; la de
  prueba nunca abre Play; nunca se instala `produccion` sobre la de Play.
- **Marca**: tres identidades (Profundidad, Neotokyo+, Dulce). **La cara de
  Norday es Nori** (Quim, 20-dic-2026): el icono de la app y el de los avisos;
  la brújula queda como marca abajo en el arranque.

## Pendiente, con su condición

1. **La versión sin el gorro de Papá Noel, hacia el 7-ene-2027**: la rama
   `wip-habits-sin-gorro` (sobre la 2.1) devuelve el icono a Nori sin gorro
   (los PNG de antes del gorro). Le falta su `version:` (2.1.1+15) y rehacer su
   línea del `CHANGELOG` sobre el de `main`. La tarjeta del gorro deja de salir
   sola al acabar la oferta.
2. **«Empezar sesión», cuando Norday Focus esté en Producción**: la rama
   `wip-habits-empezar-sesion` (sobre la sin gorro) pone
   `PanelMinutos.enfoqueDisponible = true` y sus docs y tests. Le falta su
   `version:` y rehacer su `CHANGELOG` (`habitos-de-minutos.md`).
3. **El widget 4×2** («Nori y tus hábitos»), apagado desde la 2.0: el
   `<receiver>` con `android:enabled="false"` y `widgetGrandeDisponible =
   false` (`services/widget_habits.dart`). Se encienden **las dos cosas a la
   vez** y se prueba en la APK release (marcar desde el widget depende de la
   regla de R8 de `android/app/proguard-rules.pro`).
4. **Subir los paquetes que avisan de «Kotlin Gradle Plugin»** al compilar
   (la lista sale en `flutter build apk`). Antes, leer
   `docs/lecciones/paquetes-y-dispositivo.md`.
5. **Tras publicar**: subir `version_recomendada` de `habitos` (y la mínima,
   solo si hay que obligar) cuando Play la ofrezca a todos
   (`04-modelo-entidad-relacion.md` del backend, «Versión mínima»).

## Cómo retomarla

1. **Entorno** (Windows, `C:\Dev\Norday\habitos_app_mobile`): Flutter 3.44.4.
   Fuera de Git: `android/app/google-services.json` y, para release,
   `android/key.properties` con el keystore.
2. **Core por tag**: el `ref:` del `pubspec.yaml` y el `resolved-ref` del
   `pubspec.lock` son el tag y su commit (`git rev-parse "<tag>^{commit}"` en
   el core; en PowerShell, entre comillas). Para cambiarlo:
   `docs/procedimientos/tocar-el-paquete.md`.
3. **Primera compilación**: `flutter pub get --enforce-lockfile` (usa el lock
   tal cual). Si falla con `package_graph.json`: `git checkout --
   pubspec.lock`, `flutter clean` y otra vez. Después, `flutter gen-l10n`.
4. **Pruebas**: `dart format lib test`, `flutter analyze`, `flutter test`. Un
   test nuevo, en rojo antes del arreglo.
5. **En el móvil**: la APK `prueba` contra staging, en release. Los comandos,
   en el `README.md`.
6. **Publicar**: el `README.md`, «Build de release para Google Play». El
   backend que necesite, antes, con el sí de Quim (`docs/despliegue.md` del
   backend).
