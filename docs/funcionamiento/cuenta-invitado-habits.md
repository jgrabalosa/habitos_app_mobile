# Cuenta de invitado en Habits

Sin sesión, Habits abre la bienvenida del core (`BienvenidaScreen`):
«Continuar con Google», «Entrar con mi correo» y «Empezar sin cuenta». Solo
la última crea una cuenta de invitado (`proveedorAuth` `INVITADO`), que va a
elegir identidad y al recorrido de siempre, y se guarda después con «Guarda a
Nori». La cuenta de invitado en sí vive en el core (`cuenta-invitado.md` del
paquete).

## Cómo arranca (`SplashScreen._checkSession`, `main.dart`)

Primero, versión mínima y sesión caducada. Con token, entra, **sin esperar a
la red** (D-157): la versión mínima y la identidad salen de lo guardado en el
móvil (`hayQueActualizarAlArrancar`, `Equipamiento.cargarAlArrancar`) y se
comprueban por detrás. Sin token:

1. **Sesión caducada** → `LoginScreen(sesionCaducada: true)`, con el aviso.
2. **Hay un invitado guardado** (`ApiServiceCore.hayInvitadoGuardado()`) →
   entra con él sin preguntar. Si falla (sin red, 5xx) → la bienvenida.
3. **Si no** → `BienvenidaScreen(destinoTrasLogin:, destinoTrasInvitado:
   destinoConIdentidad)`.

Entrar pasa por el seam `SplashScreen.entrarComoInvitado` (por defecto
`SesionInvitado.entrarComoInvitadoEnLaApp`, del core). `alCaducarSesion` (con
la app abierta) lleva al login con el aviso.

## Cerrar sesión

En el Perfil, con la confirmación del core. `HomeShell._logout` lleva a la
bienvenida (con el mismo `destinoTrasInvitado`) y quita todo lo de debajo.

## El Menú del invitado

`HomeShell` lo sabe con `ApiServiceCore.esInvitado()` al cargar el usuario.

- Arriba, «Guarda a Nori», que abre `GuardaANori.mostrar(origen: 'menu', …)`.
  Con `guardada`, vuelve a mirar `esInvitado`.
- **No hay «Cerrar sesión»** (tampoco en el Perfil): para un invitado salir es
  perder la cuenta, y eso lo hace «Borrar mis datos», con su aviso.
- Los avisos de guardar la cuenta: «"Guarda a Nori" para el invitado» en
  `estructura-de-la-app.md`.

## Copia de Android

Las preferencias y el almacén seguro **no van en la copia de Android**:
`android/app/src/main/res/xml/copia_android_12.xml` y
`copia_android_antiguo.xml`.

Tests: `arranque_invitado_test.dart`, `menu_invitado_test.dart`,
`home_shell_cerrar_sesion_test.dart`.
