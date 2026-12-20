# Cuenta de invitado en Habits (T-107g)

Sin sesión, Habits **abre la bienvenida del core** (`BienvenidaScreen`, D-99,
T-170) con «Continuar con Google», «Entrar con mi correo» y «Empezar sin
cuenta». Solo esta última crea una cuenta de invitado (`proveedorAuth`
`INVITADO`); la persona va a elegir identidad y al recorrido de siempre. Ya
registrará su cuenta después con la hoja «Guarda a Nori». Tras la bienvenida
del core, la presentación de Habits (`PresentacionNori`, T-194) ya no presenta
a Nori: enseña la tuya, aún en el huevo. Lo de la cuenta de
invitado en sí vive en el core: `docs/funcionamiento/cuenta-invitado.md` del
paquete.

## Cómo arranca (`SplashScreen._checkSession`, `main.dart`)

Primero, como siempre: versión mínima y sesión caducada. Con token, el arranque
no cambia. Sin token:

1. **Sesión caducada** → `LoginScreen(sesionCaducada: true)`, con el aviso.
2. **Hay un invitado guardado** (`ApiServiceCore.hayInvitadoGuardado()`) →
   entra con él sin preguntar: vuelve a su cuenta. Si entrar lanza (sin red,
   5xx) → la bienvenida.
3. **Cualquier otro caso** → `BienvenidaScreen(destinoTrasLogin:,
   destinoTrasInvitado: destinoConIdentidad)`. No se llama a
   `entrarComoInvitado`.

Entrar pasa por el seam `SplashScreen.entrarComoInvitado` (por defecto
`SesionInvitado.entrarComoInvitadoEnLaApp`, del core). Con su respuesta:
`destinoConIdentidad(ctx, esNuevo, posee, usuarioId)`.

`alCaducarSesion` (sesión que caduca con la app abierta) sigue llevando al
login con el aviso.

## Cerrar sesión

«Cerrar sesión» está en el **Perfil** (T-266; ya no en el Menú), con la
confirmación del core. `HomeShell._logout` lleva a la **bienvenida** (con el
mismo `destinoTrasInvitado`), no al login, y quita todo lo de debajo
(`pushAndRemoveUntil`).

## Lo que ya no existe

- La entrada automática de «la primera vez» y la marca
  `invitado_arranque_hecho`: ya no se lee ni se escribe. `resena_dias_uso` es
  solo de la valoración de Play.
- «Ya tengo cuenta» en la elección de identidad del invitado
  (`_yaTengoCuenta` y el parámetro `alTenerCuenta` de `destinoConIdentidad`): la
  bienvenida ya ofrece Google y el correo antes de crear nada. El parámetro de
  `EleccionIdentidadScreen` del core se queda.
- Las preferencias y el almacén seguro **no van en la copia de Android** (H1,
  10-dic, T-167). Reglas en `android/app/src/main/res/xml/copia_android_12.xml`
  y `copia_android_antiguo.xml`.

## El Menú de un invitado (`mostrarMenuShell(esInvitado: …)`)

`HomeShell` lo sabe con `ApiServiceCore.esInvitado()` al cargar el usuario.

- Arriba del todo, «Guarda a Nori» (`LucideIcons.cloudUpload`), que abre
  `GuardaANori.mostrar(origen: 'menu', destinoTrasLogin: destinoTrasLogin)`. Con
  `guardada`, `HomeShell` vuelve a mirar `esInvitado` (ya no lo es).
- **No hay «Cerrar sesión»** (ni en el Perfil: el core no lo pinta al
  invitado): para un invitado salir es perder la cuenta, y eso lo hace «Borrar
  mis datos» del Perfil, con su aviso.
- Una cuenta normal ve el mismo Menú sin «Guarda a Nori»; su «Cerrar sesión»
  está en el Perfil.

## Los avisos para guardar la cuenta

Al terminar el primer día y cuando Nori sale del huevo (T-107h, hecho): «Los
avisos "Guarda a Nori" del invitado» en `estructura-de-la-app.md`.

Tests: `arranque_invitado_test.dart`, `menu_invitado_test.dart`,
`home_shell_cerrar_sesion_test.dart`.
