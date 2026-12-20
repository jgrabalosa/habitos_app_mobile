# habitos_app_mobile — Norday Habits

App Android de **Norday Habits**, la app de hábitos del ecosistema **Norday**.
En Producción en Google Play (`com.norday.habitos`) desde el 22-oct-2026; la
última publicada, **2.0.0 (13), el 15-dic-2026**, con el core v0.65.0 (el
cuarto de Nori, la tienda nueva, el widget, el invitado). Sale sin «Empezar
sesión», que llegará cuando Norday Focus esté en Producción.

## Qué hace

- **Hoy**: los hábitos del día, con un toque en el círculo para completarlos
  (y en el hábito para ver su detalle), la semana en una tira, «Esta semana»
  para los semanales sin días fijos y el progreso del día dibujado en el fondo
  de la identidad. Al empezar la semana, «Así fue tu semana».
- **Hábitos** diarios o semanales, con meta de veces, días concretos,
  categoría (también propias), descripción y recordatorio a una hora. Catorce
  ideas para empezar.
- **Hábitos de minutos**: un objetivo de minutos por día (de 1 a 600), al
  que se llega con varias sesiones que se suman (+5, +15, +30, una cifra libre
  y «Completar»). Desde 60 minutos, en horas («1 h 30 min»).
- **«Empezar sesión»** (apagado hasta que Norday Focus esté en Producción,
  `PanelMinutos.enfoqueDisponible`): abrirá Norday Focus con ese hábito.
- **Detalle** de cada hábito con su historial, ritmo y notas.
- **Ritmo, monedas, logros y pausas**: cada hábito tiene un ritmo que sube
  deprisa al cumplirlo y baja despacio al fallar. Cada día cumplido da monedas
  (y la semana completa de un semanal, un 20 % más); los hitos y los logros,
  más. Los logros van en series con medalla de cuatro metales (Menú › Mis
  logros). Una pausa deja un hábito de lado sin perder su ritmo.
- **Nori y su cuarto** (la pestaña de Nori, con su apodo): Nori crece de huevo
  a cría y a adulto con los hábitos cumplidos y vive en un cuarto de frente,
  con cinco botones: **Comer** (seis comidas, hasta tres al día, con su libro
  de comidas), **Vestir** (la ropa y la fase de Nori), **Decorar** (las piezas
  del cuarto, por casilla), **Tienda** y **Compartir** (una postal de Nori).
  Las nueve piezas básicas llegan solas la primera vez.
- **La tienda**: cuatro pestañas (Nori, Casa, Identidades, Comida y pausas),
  la casa por colecciones (Básica y Brote) con filtro por casilla, una ficha
  que enseña tu cuarto con la pieza puesta y «Ponérmelo ahora» al comprar.
  Nada se cobra con dinero: todo se compra con las monedas de la app.
- **Tres identidades visuales** — Profundidad, Neotokyo+ y Dulce — que
  cambian colores, tipografía, formas y fondo de toda la app (el cuarto de
  Nori, no: es el mismo en las tres). La primera se elige gratis al empezar;
  las demás, en la tienda; se cambian en Menú › Apariencia.
- **Cierre del día**: al completar lo último del día, en Profundidad se
  ilumina la constelación, en Neotokyo+ se enciende el letrero de neón y en
  Dulce el ramo se colorea y se ata.
- **El widget de Nori** en la pantalla de inicio, en dos tamaños (2×1 y 2×2),
  con Nori en su cuarto y el progreso del día; se ofrece desde Menú › Widget
  de Nori. El 4×2 (la lista de hoy, marcable desde el widget) está apagado
  desde la 2.0.
- **Empezar sin cuenta**: la primera pantalla ofrece Google, correo o «Empezar
  sin cuenta» (una cuenta de invitado en el servidor). Desde Menú › Guarda a
  Nori se convierte en cuenta de verdad sin perder nada.
- **La guía de la primera vez** (tres pasos tras el primer hábito, que se
  puede repetir), las pistas sueltas y **Cómo funciona** en el Menú, con
  «Escríbenos».
- **Invitar a un amigo**, desde el menú: una postal 4:5 con tu Nori y, si
  quieres, su nombre y nivel; se comparte como imagen y el enlace
  `norday.app/invitar` va en el texto.
- En **español, inglés y portugués** (de Portugal), con zona horaria propia.

Pestañas: Hoy, Nori y Hábitos, más un Menú con Guarda a Nori (solo el
invitado), Apariencia, Tienda, Mis logros, Widget de Nori, Invitar a un amigo,
Mi cuenta y Cómo funciona. «Cerrar sesión» está en Mi cuenta.

## Stack

Flutter 3.44.4 (Dart 3.12) · Android · Firebase (Crashlytics, Analytics y
notificaciones) · Lucide Icons. El backend es
[`habitos-app`](https://github.com/jgrabalosa/habitos-app).

Todo lo genérico (sesión, tienda, mascota, logros, identidades, perfil) vive
en el paquete [`norday_flutter_core`](https://github.com/jgrabalosa/norday_flutter_core),
que esta app consume por tag. Aquí sólo vive lo que sabe de hábitos.

## Compilar

Hace falta, fuera de Git:

- `android/app/google-services.json` (Firebase), con las dos apps del
  proyecto `habitos-app-5a054`: `com.norday.habitos` y
  `com.norday.habitos.prueba`.
- `android/key.properties` y el keystore, sólo para builds de release.

Hay dos variantes (flavors), y **siempre se indica una** con `--flavor`:

| Flavor | Paquete | Nombre | Backend |
|---|---|---|---|
| `produccion` | `com.norday.habitos` | Norday Habits | Producción (por defecto) |
| `prueba` | `com.norday.habitos.prueba` | Habits PRUEBA | Staging, con `--dart-define` |

Al arrancar, la app comprueba que el flavor y la URL del backend van juntos
(`lib/entorno.dart`). Si no cuadran, se para en «Entorno incorrecto» sin hacer
ninguna petición.

La de prueba lleva una **cinta «PRUEBA»** arriba a la derecha en todas las
pantallas, también al iniciar sesión: sin cinta, estás en producción. Y nunca
abre Google Play: si falta Focus PRUEBA, «Empezar sesión» lo dice en vez
de llevar a la ficha, que abre la Focus de producción.

App de prueba contra staging. Se instala junto a la de Play, sin sustituirla:

```powershell
flutter pub get
flutter run --flavor prueba --dart-define=NORDAY_API_URL=https://staging-api.norday.app/api
```

Para dejarla instalada y usarla sin cable (en release, firmada con la clave de
subida: lo que solo falla con R8 se ve aquí; si `pub get` falla a la primera con
`package_graph.json`, `git checkout -- pubspec.lock`, `flutter clean` y otra vez):

```powershell
flutter build apk --release --flavor prueba --dart-define=NORDAY_API_URL=https://staging-api.norday.app/api
adb install -r build\app\outputs\flutter-apk\app-prueba-release.apk
```

**Nunca se instala `--flavor produccion` en un móvil que tenga la app de
Play.** Es el mismo paquete con otra firma: la instalación falla, y la única
salida sería desinstalar la de Play.

Los `app_localizations*.dart` se generan al compilar y no se versionan.

## Build de release para Google Play

Se compila siempre desde un `main` limpio e igual al remoto. En PowerShell,
desde la raíz del repo:

```powershell
git status --short                      # vacío
Test-Path pubspec_overrides.yaml        # False: está en .gitignore y git status no lo enseña
git fetch origin
git log -1 --format="%h %s"             # el mismo commit que origin/main
Select-String -Path pubspec.yaml -Pattern "^version:","ref: v0"
Select-String -Path pubspec.lock -Pattern "resolved-ref"
Select-String -Path android/app/build.gradle.kts -Pattern "appLabel"
```

Antes de seguir, comprobar:

- **`version:`** lleva un versionCode (el número tras el `+`) que no se haya
  subido nunca a Play. Un versionCode no se reutiliza jamás, ni aunque la
  versión anterior se descartara.
- **`ref:`** del core apunta a un tag, y `resolved-ref` es el commit de ese
  tag. Se busca sólo el hash, sin prefijo.
- **`appLabel`** del flavor `produccion` es «Norday Habits».

Después:

```powershell
flutter clean
flutter pub get
flutter build appbundle --release --flavor produccion
Get-Item build\app\outputs\bundle\produccionRelease\app-produccion-release.aab | Select-Object Name, Length, LastWriteTime
keytool -printcert -jarfile build\app\outputs\bundle\produccionRelease\app-produccion-release.aab | Select-String "SHA1"
```

La huella tiene que ser la de la **clave de subida**, la del keystore que
indica `android/key.properties`. Sin ese fichero la build de release falla.

En Play Console: Probar y publicar → Pruebas → canal → Crear nueva versión →
subir el `.aab` → comprobar el número de versión → notas con las etiquetas
`<es-ES>`, `<en-US>` y `<pt-PT>` → Siguiente → **Guardar, no enviar**. Los
cambios de ficha se hacen entonces, y todo se manda junto desde Resumen de
publicación. Mientras hay una revisión en curso no se toca nada.

## Documentación

- [`CLAUDE.md`](CLAUDE.md) — arquitectura, reglas obligatorias y lecciones aprendidas.
- [`docs/`](docs/) — cómo funciona cada parte (`funcionamiento/`), procedimientos,
  lecciones y decisiones; `CLAUDE.md` dice cuál leer antes de tocar qué.
- [`CHANGELOG.md`](CHANGELOG.md) — lo que trae cada versión y lo que está sin publicar.
- `store/` — icono, icono adaptativo, banner, gráfico de funciones, logo
  horizontal y símbolos de la ficha de Play.
