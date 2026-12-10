# Cuenta de invitado en Habits (T-107g)

Quien abre Habits por primera vez **no ve el login**: el móvil crea una cuenta
de invitado (`proveedorAuth` `INVITADO`) y la persona va directa a elegir
identidad y al recorrido de siempre. Ya registrará su cuenta después con la
hoja «Guarda a Nori». Lo de la cuenta de invitado en sí vive en el core:
`docs/funcionamiento/cuenta-invitado.md` del paquete.

## Cómo arranca (`SplashScreen._checkSession`, `main.dart`)

Primero, como siempre: versión mínima y sesión caducada. Con token, el arranque
no cambia. Sin token y sin sesión caducada:

1. **Hay un invitado guardado** (`ApiServiceCore.hayInvitadoGuardado()`) →
   entra como invitado: vuelve a su cuenta.
2. **Primera vez en este móvil** → entra como invitado (cuenta nueva). Es
   primera vez si en `SharedPreferences` no está `invitado_arranque_hecho`
   **ni** `resena_dias_uso`.
3. **Cualquier otro caso** → `LoginScreen`, como siempre.

Entrar pasa por el seam `SplashScreen.entrarComoInvitado` (por defecto
`SesionInvitado.entrarComoInvitadoEnLaApp`, del core). Con su respuesta:
`destinoConIdentidad(ctx, esNuevo, posee, usuarioId, alTenerCuenta: …)`.

Si entrar lanza (sin red, 5xx) → `LoginScreen` y **la marca no se guarda**, así
que el siguiente arranque lo vuelve a intentar.

## La marca `invitado_arranque_hecho` y `resena_dias_uso`

- `invitado_arranque_hecho` (`bool`, `SharedPreferences`): se escribe **solo
  cuando entrar como invitado ha salido bien**. Sobrevive al cierre de sesión.
- `resena_dias_uso` (la escribe Hoy el primer día de uso, ver
  `estructura-de-la-app.md`) también sobrevive al cierre de sesión. Se mira
  porque las personas que ya usaban la app **antes** de que existiera el
  invitado no tienen la marca nueva: sin esta comprobación, quien cerró sesión
  iría a una cuenta de invitado vacía en vez de al login.
- Las preferencias (`FlutterSharedPreferences.xml`) y el almacén seguro
  (`FlutterSecureStorage.xml`) **no van en la copia de Android** (H1, 10-dic,
  T-167): si volvieran al reinstalar, `resena_dias_uso` haría creer a
  `_debeEntrarComoInvitado` que la app ya se usó y no habría forma de entrar
  como invitado. Reglas en `android/app/src/main/res/xml/copia_android_12.xml`
  y `copia_android_antiguo.xml`, enlazadas desde `<application>`.

## «Ya tengo cuenta»

`destinoConIdentidad` acepta `VoidCallback? alTenerCuenta` y se lo pasa a
`EleccionIdentidadScreen`. Solo lo pone el arranque del invitado. Al pulsarlo:
`ApiServiceCore.logout()` (olvida al invitado recién creado),
`limpiarProgresoDia()` y `pushAndRemoveUntil` a
`LoginScreen(destinoTrasLogin: destinoTrasLogin)`. Sin `alTenerCuenta`, la
pantalla es la de siempre.

## El Menú de un invitado (`mostrarMenuShell(esInvitado: …)`)

`HomeShell` lo sabe con `ApiServiceCore.esInvitado()` al cargar el usuario.

- Arriba del todo, «Guarda a Nori» (`LucideIcons.cloudUpload`), que abre
  `GuardaANori.mostrar(origen: 'menu', destinoTrasLogin: destinoTrasLogin)`. Con
  `guardada`, `HomeShell` vuelve a mirar `esInvitado` (ya no lo es).
- **No hay «Cerrar sesión»**: para un invitado salir es perder la cuenta, y eso
  lo hace «Borrar mis datos» del Perfil, con su aviso.
- Una cuenta normal ve el Menú de siempre.

## Pendiente

- Los avisos para guardar la cuenta (al terminar el primer día y cuando Nori
  sale del huevo) son de T-107h.

Tests: `arranque_invitado_test.dart`, `menu_invitado_test.dart`.
