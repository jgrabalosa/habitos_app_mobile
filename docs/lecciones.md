# Lecciones aprendidas

Errores que ya se cometieron una vez. No se vuelven a cometer. Las generales
están en el core y no se repiten: `metodo-de-trabajo.md` (cifras, prompts,
filtros vacíos, PowerShell) y `flutter-y-tests.md` (Firebase en los tests,
`AnimatedTheme`, tickers, semántica, `gen-l10n`, promoción a no nulo).

## Flutter y tests

- **`setCrashlyticsCollectionEnabled` vale para todas las builds**: combinar con
  `kReleaseMode`, nunca un flag «de debug» tal cual.
- **La app va de borde a borde en todos los Android** (`targetSdk` 36 y
  `WindowCompat.enableEdgeToEdge` en `MainActivity`): la barra de navegación va
  encima de lo que la pantalla no aparte. Una pantalla encima aparta con
  `SafeArea` o sumando `MediaQuery.paddingOf(context).bottom`; las hojas, como
  `panel_minutos.dart`. Se prueba con `tester.view.padding`.
- **Más de un `AnimationController` en la vida de una pantalla:
  `TickerProviderStateMixin`**, no `SingleTicker…`: el `assert` solo salta en
  depuración (`test/hoy_varios_checks_test.dart`).
- **Las duraciones salen de `AppMovimiento`** (200/280 ms, `easeOutCubic`);
  las que no, con su motivo (`test/rejilla_y_movimiento_test.dart`).
- **Cada pantalla tiene su prueba a letra 2,0** (360×800, las tres identidades,
  `test/letra_grande_test.dart`): lo que no cabe baja de línea o se corta con
  «…», nunca se encoge, sin `FittedBox` ni `textScaler` fijo.
- **La caja de `NoriVestida` no es Nori** (deja aire, distinto en cada fase):
  se mide en el PNG de `test/postal_exportar_test.dart`.

## Paquetes

- **`flutter pub outdated` no lista los que ya están en su última versión**, y
  una versión resuelta no se supone: se mira en `pubspec.lock`.
- **Los changelogs, de la caché de pub**, no de la web:
  `dart pub cache add <paquete> --version <v>`.
- **Una subida de mayor puede exigir más**: `permission_handler` 13 pide
  `compileSdk` 37 y Flutter 3.44.4 usa 36; `flutter_secure_storage` 11.0.0
  también (11.1.0 vuelve a `flutter.compileSdkVersion`).
- **`flutter_secure_storage` 9→11 sin la 10** deja ilegible lo guardado: el
  arranque ve `null` y manda al login.
- **`flutter pub get` falla a menudo la primera vez tras cambiar el `ref:` del
  core** (`package_graph.json … missing`): `git checkout -- pubspec.lock`,
  `flutter clean` y otra vez.

## En el móvil

- **`adb shell pm revoke` falla en algunos fabricantes**: para probar diálogos
  de permiso, instalación limpia.
- **Google Sign-In en debug necesita la huella de depuración de esa máquina**
  en Firebase y un cliente OAuth Android propio en Google Cloud. Si no, APK de
  release.
- **Lo que solo falla en release no lo ve ningún test.** R8 borra lo que
  Android o una librería crean por su nombre (acciones de Glance, workers,
  receptores): lleva regla en `android/app/proguard-rules.pro`. Se ve con
  `adb logcat -c`, tocar, y
  `adb logcat -d --pid=$(adb shell pidof com.norday.habitos.prueba)`.
## PowerShell

- **`Set-Content` corrompe los `.dart`** (dobles secuencias y BOM): reparar con
  `[IO.File]::ReadAllBytes` / `WriteAllText` y
  `New-Object Text.UTF8Encoding $false`.
