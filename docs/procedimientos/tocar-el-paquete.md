# Tocar el paquete (`norday_flutter_core`)

El core va por tag: el `ref:` del `pubspec.yaml`, y su commit en el
`resolved-ref` del `pubspec.lock`. Con qué core salió cada versión: el
`CHANGELOG.md`.

## Pasar a un tag nuevo

Un cambio en `norday_flutter_core` no llega solo:

1. Se mergea y se tagea allí.
2. Aquí, el `ref:` del `pubspec.yaml` al tag nuevo.
3. `flutter pub upgrade norday_flutter_core` (pub cachea el commit resuelto).
   Si falla con `package_graph.json`, ver `docs/lecciones.md`.
4. Comprobar el `pubspec.lock`: `source: git`, el `ref:` nuevo y el
   `resolved-ref` que da `git rev-parse "<tag>^{commit}"` en el core (en
   PowerShell, entre comillas).
5. El `pubspec.lock` se versiona, pero del lock solo entran las líneas del
   core. Si cambia algo más, no va en el commit.
6. Leer el `CHANGELOG` del core entre los dos tags: un salto puede dejar algo
   de aquí repetido en el core, y entonces se quita de aquí.

## Probar un core sin tag

- **En local, con el core en tu disco**: `pubspec_overrides.yaml` con
  `path: ../norday_flutter_core`. No se commitea (está en `.gitignore`).
- **Para una APK de prueba**: el core por commit (`ref:` con el hash) en una
  rama `wip-prueba-<fecha>`. Esa rama nunca se mergea; a `main` solo llega el
  core por tag.
