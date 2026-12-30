# Norday Habits — app móvil (Flutter)

App Android de hábitos, la primera del ecosistema Norday. Lo genérico vive en
el paquete [norday_flutter_core](https://github.com/jgrabalosa/norday_flutter_core),
que se consume por tag. Qué hace la app: `README.md`.

**En pausa desde la 2.1.** Antes de retomarla, lee `docs/CIERRE.md`: estado,
decisiones, pendiente e ideas (`docs/ideas/`).

## Antes de tocar…, lee…

- `screens/`, `services/`, `models/`, `widgets/`, `store/`, «Cómo funciona» o
  lo que sale tras un check: `docs/funcionamiento/estructura-de-la-app.md`; la
  ficha de Play, `store/ficha-play/LEEME.md`.
- El widget de Android (Kotlin, `widget_habits.dart`, dónde se ofrece):
  `docs/funcionamiento/widget-nori.md`.
- `main.dart`, `home_shell.dart`, lo que se registra en el core, el progreso o
  el cierre del día: `docs/funcionamiento/conexion-con-el-core.md`.
- El arranque sin sesión, el invitado o su Menú:
  `docs/funcionamiento/cuenta-invitado-habits.md`.
- Hábitos de minutos, el panel, las plantillas o «Empezar sesión»:
  `docs/funcionamiento/habitos-de-minutos.md`.
- `l10n/`, un `.arb` o los catálogos del backend: `docs/funcionamiento/textos.md`.
- Las pistas de Nori: `docs/funcionamiento/pistas-nori.md`.
- «Invitar a un amigo»: `docs/funcionamiento/invitar.md`.
- El idioma o la zona horaria: `docs/funcionamiento/idioma-y-zona.md`.
- La identidad equipada, el tema tras el login o el splash:
  `docs/funcionamiento/identidad-equipada.md`.
- El `ref:` del core, el `pubspec.lock` o un core sin tag:
  `docs/procedimientos/tocar-el-paquete.md`.
- Flavors, `lib/entorno.dart`, `google-services.json`, Google Sign-In o
  `build.gradle.kts`: `docs/procedimientos/variantes-y-entornos.md`.
- Un test, una dependencia, una prueba en el móvil o un script de PowerShell:
  `docs/lecciones.md`.

## Motor vs Disparadores

- **Motor** (genérico) → `norday_flutter_core`; **Disparadores** (lo que sabe
  de hábitos) → aquí. **Ningún widget o servicio genérico conoce conceptos de
  dominio** como «hábito»: antes de escribir algo genérico aquí, para.
- El paquete no importa de aquí: la app se enchufa por sus puntos de extensión
  y fija `ApiServiceCore.appId = 'habitos'` antes de `runApp`.
- Qué vive en el paquete: su `CLAUDE.md` e `inventario-core.md`. Aquí, `lib/`,
  `store/` y `assets/branding/` (lo único de assets que no se comparte).

## Marca (en toda UI nueva)

- **Norday Habits**, en todos los idiomas; **Norday** es la marca del
  ecosistema. **Tres identidades**: Profundidad, Neotokyo+ y Dulce.
- **La cara de Norday es Nori**: el icono de la app y el de los avisos. La
  brújula con la N queda en la marca (`store/`, `assets/branding/`) y abajo
  en el arranque.
- Paleta, tipografía, espaciado (`AppSpacing`), escala de letra e iconos
  (Lucide): el `CLAUDE.md` del core y su `marca.md`.

## Textos

Ninguna pantalla nueva lleva literales. Lo de hábitos, en `lib/l10n/app_*.arb`
(`AppLocalizations`); lo genérico, en los `core_*.arb` del paquete
(`NordayCoreLocalizations`). Tras editar un ARB, `flutter gen-l10n`; los
`app_localizations*.dart` no se versionan. **Caída obligatoria**: un código de
catálogo sin traducir o `null` muestra el nombre del backend, nunca el código.

## Compilar

- **`--flavor` siempre** (`produccion` o `prueba`). `lib/entorno.dart` para la
  app si el flavor y la URL no cuadran: no se quita ni se salta.
- **La de prueba nunca abre Google Play.**
- **Nunca se instala `--flavor produccion` en un móvil con la app de Play**:
  mismo paquete, otra firma; la salida sería desinstalar la de Play.
- **El core va por tag**; `pubspec.lock` se versiona y de él solo cambian las
  líneas del core; `pubspec_overrides.yaml` no se commitea. Para compilar sin
  mover el lock: `flutter pub get --enforce-lockfile`.
- **R8 (release) borra lo que se crea por reflexión**: lleva regla en
  `android/app/proguard-rules.pro`. El Kotlin y el widget se prueban en la APK
  release.
- **Apagado**: el widget 4×2 (dos cambios a la vez, `widget-nori.md`).
  «Empezar sesión», encendido desde que Focus está en Producción
  (`habitos-de-minutos.md`).

## Formato

- Antes de cada commit con `.dart`: `dart format lib test` (nunca
  `dart format .`) y después `flutter analyze`. Si salta
  `curly_braces_in_flow_control_structures`, se ponen llaves; no se deshace
  el formato.
- Un cambio que solo reformatea va en su propio commit. `dart format lib`
  toca también los `app_localizations*.dart`, que no se versionan: no importa.

## Git

- `git --no-pager` en `diff` y `log`.
- `git diff HEAD~1` incluye lo no commiteado: `git diff HEAD~1 HEAD`.
- Antes de `git tag`, `git --no-pager log -1`; un tag anotado resuelve con
  `git rev-parse <tag>^{commit}`.

## Estilo de trabajo

- Un paso a la vez; confirmar que compila antes de seguir.
- Si algo admite varios diseños o no está claro, preguntar antes de decidir.
- **Test en rojo antes del arreglo**: si pasa contra el código sin arreglar,
  no demuestra nada; parar.
