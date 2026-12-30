# habitos_app_mobile — Norday Habits

App Android de **Norday Habits**, la app de hábitos del ecosistema **Norday**,
en Google Play (`com.norday.habitos`). Versiones y estado: `CHANGELOG.md` y
`docs/CIERRE.md`.

## Qué hace

- **Hoy**: los hábitos del día, la semana en una tira y el progreso dibujado
  en el fondo de la identidad. **Hábitos** diarios o semanales, de veces o de
  minutos (que se pueden hacer con Norday Focus: «Empezar sesión»), con
  categoría, icono, recordatorio y catorce ideas para empezar.
- **Ritmo, monedas, logros y pausas**, y **Nori**, que crece con los hábitos y
  vive en un cuarto que se viste y se decora con las monedas de la app (nunca
  con dinero).
- **Tres identidades** (Profundidad, Neotokyo+ y Dulce), el **widget de Nori**,
  **empezar sin cuenta**, «Cómo funciona» e «Invitar a un amigo».
- En **español, inglés y portugués** (de Portugal), con zona horaria propia.

Flutter 3.44.4 (Dart 3.12), Android, Firebase y Lucide Icons. Backend:
[`habitos-app`](https://github.com/jgrabalosa/habitos-app); lo genérico, en
[`norday_flutter_core`](https://github.com/jgrabalosa/norday_flutter_core).

## Compilar

Fuera de Git: `android/app/google-services.json` (Firebase, con las dos
apps) y, solo para release, `android/key.properties` con el keystore.

Dos variantes, y siempre se indica una con `--flavor`: `produccion`
(`com.norday.habitos`, contra producción) y `prueba`
(`com.norday.habitos.prueba`, «Habits PRUEBA», contra staging). Las reglas
(entre ellas, nunca `produccion` en un móvil con la de Play), en `CLAUDE.md`;
el detalle, en `docs/procedimientos/variantes-y-entornos.md`.

La de prueba, junto a la de Play:

```powershell
flutter pub get --enforce-lockfile
flutter gen-l10n
flutter run --flavor prueba --dart-define=NORDAY_API_URL=https://staging-api.norday.app/api
```

Instalada y sin cable, en release (lo que solo falla con R8 se ve aquí):

```powershell
flutter build apk --release --flavor prueba --dart-define=NORDAY_API_URL=https://staging-api.norday.app/api
adb install -r build\app\outputs\flutter-apk\app-prueba-release.apk
```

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
flutter pub get --enforce-lockfile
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

- [`CLAUDE.md`](CLAUDE.md) — reglas obligatorias y qué leer antes de tocar qué.
- [`docs/`](docs/) — `CIERRE.md` (estado y pendientes), `funcionamiento/`,
  `procedimientos/`, `lecciones.md` e `ideas/`.
- [`CHANGELOG.md`](CHANGELOG.md) — lo que trae cada versión.
- `store/` — los gráficos y la ficha de Play (`store/ficha-play/`).
