# Lo que esta app le enchufa al paquete

`main()` fija `ApiServiceCore.appId = 'habitos'` antes de `runApp`: el core no
asume el dominio. El paquete no puede importar de aquí, así que la app se
conecta por estos puntos:

1. **`destinoTrasLogin`** (función suelta en `home_shell.dart`), para
   `LoginScreen` y `PerfilScreen`, que no conocen `HomeShell`.
2. **`Catalogos.registrarEnElMotor()`** en `main()`:
   `CatalogosCore.registrarLogrosDeDominio` (los logros de hábito; el core ya
   los traduce todos y mira primero los suyos: el de aquí queda de reserva) y
   `registrarProductosDeDominio` (la pausa, `PAUSA_HABITO`).
3. **`nordayNavigatorKey`**: `MaterialApp` usa el del paquete, porque
   `CelebracionService` lo necesita.
4. **`MascotaScreen.ayudaAnimo` y `ayudaXp`**: dos `AyudaCampo` con textos que
   hablan de hábitos.
5. **`EleccionIdentidadScreen.alElegir`**: tras la identidad gratis, a
   `HomeShell`.
6. **El progreso del día**: `DashboardScreen` lo publica con
   `publicarProgresoDia`; `HomeShell` monta `FondoIdentidad` y
   `CapaProgresoIdentidad` (la constelación de Profundidad) y llama a
   `limpiarProgresoDia` al salir. El letrero de Neotokyo+ y el ramo de Dulce
   van en la lista: `FiguraDelDiaHoy` (`estados_hoy.dart`) arriba de la
   sección «Hoy», siempre que se mira hoy y la sección no está plegada; con el
   día cerrado, «¡Todo hecho!» con el nombre de la figura. `FinalDelDiaHoy`
   solo ocupa sitio en Profundidad. **La constelación va detrás del contenido
   con el día abierto y delante con el día cerrado** (`diaCerradoNotifier`);
   una `GlobalKey` (`_claveConstelacion`) la mueve sin remontarla.
7. **El cierre del día**: `HomeShell` monta `CapaCierreDelDia` y
   `DashboardScreen` llama a `mostrarCierreDelDia` al completar lo último. Una
   vez al día por usuario (`cierre_dia_fecha_<usuarioId>`), nunca con la pista
   de Hoy abierta. Con `textoCompartir` acaba en «Compartir»
   (`estructura-de-la-app.md`). Páginas y barra van en
   `OcultoAlLectorDuranteCierre`.
8. **`SplashGenerico.rutaImagen` y `rutaMarca`**: los PNG de
   `assets/branding/` (`estructura-de-la-app.md`, «El icono de la app y el
   arranque»).
9. **El grano de papel**: `envolverConGrano` (`main.dart`) pone `GranoPapel`
   encima de todo; solo pinta en Dulce.
10. **`registrarTextosHabits()`** (`l10n/textos_habits.dart`), en `main()`
    antes de `runApp`: `TextosApp.registrar` con el nombre, el lema del login
    y los textos de actualización obligatoria y borrado de cuenta. Sin eso, el
    core dice «Norday». `onGenerateTitle` usa `appNombre` de la app.
11. **El aviso de actualización**: `AvisoActualizacion.comprobar(context)` al
    final de `_cargarUsuario`, sin esperar. No en un alta nueva ni con el
    recorrido; después de la tarjeta que salga. Avisa, nunca obliga (obligar
    es la versión mínima del backend); el core lo limita a una vez al día.
    Seam `HomeShell.comprobarActualizacion`.
12. **`CelebracionService.alVerLogros`**: `HomeShell` lo pone al conocer al
    usuario (abre `LogrosScreen`) y lo quita en `dispose` si sigue siendo el
    suyo. Con él, la celebración enseña «Ver mis logros».
