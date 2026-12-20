# Tocar el paquete (`norday_flutter_core`)

## El core de hoy

**`v0.72.0`** (20-dic-2026: `LineaGanado`, lo ganado en el detalle, D-126),
`resolved-ref` `a5da994ce3a8729c4ba3b5512a789e3c75ccdc19`. Con qué core salió
cada versión publicada: el `CHANGELOG.md`. Los tags de antes y sus commits:
la historia de git de este fichero.

## Pasar a un tag nuevo

Un cambio en `norday_flutter_core` no llega solo:

1. Se mergea y se tagea allí.
2. Aquí, el `ref:` del `pubspec.yaml` al tag nuevo.
3. `flutter pub upgrade norday_flutter_core`: pub cachea el commit resuelto.
4. Comprobar el `pubspec.lock`: `source: git`, el `ref:` nuevo y el
   `resolved-ref` que da `git rev-parse <tag>^{commit}` en el core.
5. El `pubspec.lock` se versiona, pero del lock solo entran las líneas del
   core. Si cambia algo más, no va en el commit.
6. Leer el `CHANGELOG` del core entre los dos tags: un salto puede dejar algo
   de aquí repetido (al pasar de la 0.65 a la 0.71 hubo que quitar
   `lib/orientacion.dart`, porque `fijarOrientacionVertical()` ya estaba en
   el core).

## Probar un core sin tag

Hay dos formas, cada una para lo suyo:

- **En local, con el core en tu disco**: `pubspec_overrides.yaml` con
  `path: ../norday_flutter_core`. No se commitea (está en `.gitignore`).
- **Para una APK de prueba**: el core por commit (`ref:` con el hash) en una
  rama `wip-prueba-<fecha>`. Esa rama nunca se mergea; a `main` solo llega
  el core por tag.
