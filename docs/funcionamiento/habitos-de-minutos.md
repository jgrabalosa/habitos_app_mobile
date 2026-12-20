# Hábitos de minutos

Las reglas, sin widgets ni red, en `models/minutos.dart` (límites 1–600, metas
y sumas rápidas, lo que envía «Completar»).

- **El check**: el mismo `CheckCircular` que uno de veces, marcado al cumplir
  la meta. Su toque, hecho o no, abre el panel; lo que va a medias lo dice el
  chip de la fila.
- **Duraciones**: todo lo que enseña minutos pasa por `duracionLegible`
  (`l10n/textos_minutos.dart`): «45 min», «1 h», «1 h 30 min». Los pares, por
  `parMinutos`: «20 / 30 min» si las dos son menores de 60, «45 min / 1 h
  30 min» si alguna llega. Se guarda siempre en minutos; la cifra libre del
  panel y los +5/+15/+30 van en minutos.
- **La meta del formulario no se escribe**: chips de `metasRapidasMinutos`
  (10, 15, 30 min, 1 h, 2 h) y «Otra…», que abre `mostrarHojaMetaMinutos`
  (horas 0–10 y minutos de 5 en 5). Con 10 h, solo 0 min; con 0 h, no hay
  0 min. Una meta que no es múltiplo de 5 se incluye tal cual: nunca se
  redondea sola (`minutosDeRueda`).
- **Panel** (`widgets/panel_minutos.dart`): solo suma. Bajo el progreso, «Te
  faltan …» o «Meta cumplida (· +… de más)». «Completar · +X» envía justo lo
  que falta como una suma más (`MANUAL`); solo sale si falta algo. Mientras
  falta, solo salen los botones menores que lo que falta. Deshacer quita la
  última entrada y dice su cantidad y la hora local (`Registro.creadoEn` llega
  en UTC sin zona). Cada envío lleva su clave y repite la misma si no hubo
  respuesta clara; mientras envía no se cierra, y cerrar tras un envío
  incierto devuelve `desconocido`.
- **«Empezar sesión»** es lo último del panel y solo sale si el día que se mira
  es hoy (una sesión cuenta en el día en que empieza). Lo abre
  `services/abrir_enfoque.dart`: Norday Focus con el hábito, por un canal de
  `MainActivity.kt`, o su ficha de Play (nunca desde la de prueba); los dos
  paquetes de Focus van en `<queries>`. **Está apagado**
  (`PanelMinutos.enfoqueDisponible = false`): **Habits con él no sale a
  Producción hasta que Norday Focus sea visible en Producción** (o salen a la
  vez), porque llevaría a una ficha que no existe. En prueba cerrada solo
  vale si los testers de Habits lo son también de Focus. Los tests de
  «Empezar sesión» lo encienden en `setUp`.
- **Plantillas** (`models/plantilla_habito.dart`): 14, en el orden del día, con
  `unidad`, `minutos`, `horaAviso` y `nombresAntiguos` (para seguir ocultando
  la idea). Meditar (15), Caminar (30), Tocar un instrumento (20) y Leer (30)
  son de minutos. Los `id` no cambian nunca: van a Analytics. Cada una guarda
  un `codigoIcono` que ya esté en el catálogo (un test lo comprueba).
