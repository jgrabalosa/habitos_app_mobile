# Norday Habits — estado al cerrar (dic-2026)

Habits queda en pausa tras la 2.1 (Quim, 20-dic-2026). Aquí: en qué estado
queda, qué decisiones hay que respetar, qué falta y con qué condición, y cómo
retomarla.

## Estado

- App Android de hábitos (`com.norday.habitos`), en Producción en Google Play
  desde el 22-oct-2026. Qué hace: `README.md`.
- **Última versión: 2.1.0 (14)**, publicada el 20-dic-2026, con el core
  `v0.73.0` (`601436e`) y el backend `6447763` (V51). La anterior, 2.0.0 (13), el 15-dic-2026 con
  `v0.65.0`. Versión mínima en el backend: 13 (`version_app`).
- **Backend** (`habitos-app`): la 2.1 necesita `bf1f9d6` o posterior (V50 y
  V51): lo ganado en el detalle y `POST /api/como-nos-conociste`. Contra la
  V49, el detalle no enseña lo ganado y la respuesta se reintenta en cada
  apertura. Dónde está cada entorno: `despliegue.md` del backend.
- **En preparación: 2.1.1 (15)** (Quim, 30-dic-2026), con el core `v0.78.0`. No
  necesita nada nuevo del backend: producción ya tiene la V55.
- **Tests**: 100 ficheros `*_test.dart` (888 tests y 11 saltados, el 1-ene-2027, con el core `v0.78.0`);
  `flutter analyze` y `flutter test` en verde.

## Decisiones que siguen en vigor

Además de las reglas del `CLAUDE.md` (Motor vs Disparadores, marca, textos,
variantes):

- **El backend manda** en la identidad equipada y en lo que tiene el usuario
  (`identidad-equipada.md`).
- **«Monedas»**, con la palabra entera; **Nori es chico** en los tres idiomas
  (`textos.md`).
- **Un solo modal por gesto**: logro > cierre del día > lo demás
  (`estructura-de-la-app.md`, «Tras un check»).
- **Tocar un hábito abre siempre el Detalle**; «Pausar» vive solo ahí.
- **«Así fue tu semana» nunca nombra lo que faltó.**
- **La valoración de Play, una sola vez por móvil**, sin preguntas antes ni
  nada encima. **«¿Cómo nos conociste?», una vez por móvil y nunca
  el primer día.**
- **La postal del cierre nunca lleva nombres de hábitos.**
- **La invitación es una postal 4:5** con un dato que se puede quitar y el
  enlace en el texto, no dibujado (`invitar.md`).
- **Iconos de hábito**: el catálogo vive en la app; un código no se renombra
  nunca (`estructura-de-la-app.md`).
- **Pistas de Nori**: una vez por cuenta y móvil, como mucho una al día, nunca
  con la guía (`pistas-nori.md`).
- **Permiso de avisos**: nunca sin explicar por qué; la tarjeta, una vez por
  móvil.
- **El invitado** no tiene «Cerrar sesión»; se guarda con «Guarda a Nori»
  (`cuenta-invitado-habits.md`).
- **Idioma y zona**: dos preferencias independientes (`idioma-y-zona.md`).
- **Dejar algo es un hábito más**, que se marca; no hay «no hábito» ni
  objetivos de «menos de N».
- **Nada se pierde por fallar un día**: sin rachas que se rompen; lo de
  temporada vuelve el año siguiente; nunca «ahora o nunca».
- **Las versiones grandes obligan** (sube la versión mínima en `version_app`);
  las pequeñas, solo con el aviso flexible de Play y la versión recomendada.
- **En el cuarto, Nori está quieta**, y todo lo del cuarto usa `PaletaCuarto`
  (`cuarto-nori.md` del core).
- **Nada se cobra con dinero** y las monedas nunca se venden.

## Pendiente, con su condición

1. **Publicar «Empezar sesión», cuando Norday Focus esté en Producción**: en la
   rama `wip-habits-empezar-sesion`, encendido con sus docs y tests, encima de la
   2.1.1 (unida el 30-dic-2026). Antes de publicarla: unirle `main` otra vez, su
   `version:` y verla en el móvil (`habitos-de-minutos.md`).
2. **Subir los paquetes que avisan de «Kotlin Gradle Plugin»** al compilar (la
   lista sale en `flutter build apk`). Antes, «Paquetes» en `docs/lecciones.md`.
3. **Publicar la 2.1.1 (15)**, hacia el 7-ene-2027, cuando acabe la Navidad: el
   icono sin el gorro. Qué lleva, en `CHANGELOG.md`. La APK de prueba, vista por
   Quim el 30-dic (`7208a68`); después entró un texto de «Cómo funciona» en los tres
   idiomas (`c50a2c9`) y, el 1-ene, los textos que no decían lo que hace la app
   (`9c8878c`) y una errata en inglés (`bd2974b`). Antes del AAB, otra APK y probarlo todo (Quim, 30-dic). El AAB,
   el 5-ene-2027. Al publicar, el icono de la ficha de Play, que se cambia aparte
   (`store/icono_nori_legado_512.png`; `icono_app_512x512.png` es la brújula
   de antes).
4. **Tras publicar**: subir `version_recomendada` de `habitos` (y la mínima,
   solo si hay que obligar) cuando Play la ofrezca a todos
   (`04-modelo-entidad-relacion.md` del backend, «Versión mínima»).
5. **Desde abril de 2027, Google Play pide que la sesión vuelva sola al cambiar de
   móvil** (Restore Credentials), a toda app con cuenta. Diseñado el 30-dic-2026, sin
   programar: es del core y del backend, y después una versión de esta app.
6. **Los textos de estilo** (Quim, 1-ene-2027), con la versión grande: en la rama
   `wip-habits-estilo`, encima de la 2.1.1 (el lema de la entrada, los errores con «No se
   ha podido…» y nueve textos sin uso, fuera). Los del core, en su `wip-core-textos`, que
   pide versión y tag: los logros de un mismo hábito dicen días, «correo» y «Nori».

## Ideas y diseños para después

Lo pensado y sin decidir, en `docs/ideas/` (no hace falta leerlo para trabajar
con la app): `futuro.md` (la lista y lo aparcado), `nori-despues-adulto.md`,
`nori-animada.md`, `temporadas-y-prendas.md`, `rebalanceo.md` y
`sin-conexion.md`.

## Cómo retomarla

1. **Entorno** (Windows, `C:\Dev\Norday\habitos_app_mobile`): Flutter 3.44.4 y
   los ficheros fuera de Git del `README.md`.
2. **Primera compilación**: `flutter pub get --enforce-lockfile` y
   `flutter gen-l10n`. Si falla, `docs/lecciones.md`.
3. **Pruebas**: `dart format lib test`, `flutter analyze`, `flutter test`.
4. **En el móvil**: la APK `prueba` contra staging, en release (`README.md`).
5. **Cambiar el core**: `docs/procedimientos/tocar-el-paquete.md`.
6. **Publicar**: el `README.md`, «Build de release para Google Play». El
   backend que necesite, antes, con el sí de Quim.
