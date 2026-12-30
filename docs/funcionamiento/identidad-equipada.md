# Identidad equipada

La fuente de verdad es el backend, no el dispositivo: `Equipamiento` (del
paquete) lee `getInventarioProductos()` y casa el `codigo` del producto con
`catalogoIdentidades`. Ningún `productoId` cableado. En el dispositivo solo se
guarda, por usuario, la última identidad que confirmó el backend, para
aplicarla si falla la red al arrancar (`identidades-y-equipamiento.md` del
paquete).

No se carga en `main()`: antes del login no hay `usuarioId` ni token. Va tras
el login y en el splash con sesión guardada; hasta que responde, se ve el tema
por defecto. Al volver a primer plano se pide otra vez
(`identidad_al_volver.dart`).

El avatar del usuario es su Nori (`AvatarUsuario`, del core).
