# Norday Habits — Historial de cambios

## Sin publicar

### Cambios

- El lema de la entrada es el de Norday: «Un poco cada día, a tu manera» (D-170).
- Los errores se dicen siempre igual: «No se ha podido…» (D-170).

### Arreglos

- En inglés, el error al guardar salía con el apóstrofo doble («Couldn''t»).
- Fuera nueve textos que no usaba ninguna pantalla.

## 2.1.1 (15) — sin publicar

Estado: en preparación, para publicarla hacia el 7-ene-2027, cuando acabe la Navidad. Con el core 0.78.0. No necesita nada nuevo del backend.

### Cambios

- El icono vuelve a ser Nori sin el gorro de Papá Noel (D-97), y al abrir ya no sale la tarjeta que lo regalaba. Quien lo tiene lo conserva.
- Abre al momento, aunque la red vaya mal: entra con lo que ya sabe tu móvil y se pone al día por detrás (D-157).
- Una llegada más limpia: al elegir el aspecto entras sin la ventana de premio, y «¿Cómo nos conociste?» espera a otro día, con «Saltar» siempre a la vista (D-157).
- Los logros sueltos llevan a Nori en vez de un trofeo, y los de una serie, su medalla. «Ver mis logros» lleva al logro que se celebra.
- Nori tiene su sitio en Hoy, junto al título: ya no flota encima de tus hábitos, sube con la lista y, si la tocas, vas a su pestaña (D-158).
- En Neotokyo+ y en Dulce, Hoy empieza sin hueco: el letrero o el ramo aparece al hacer el primer hábito (D-158).
- En Profundidad, las estrellas del día tienen su sitio en Hoy, encima de tus hábitos, y ya no se dibujan por detrás de la lista. Al acabar el día entran una a una y forman la constelación (D-166).
- Dulce se lee mejor: los párrafos y los datos van en letra redonda, y a mano quedan los nombres y los botones (D-158).
- La pestaña elegida de la barra de abajo se marca con una pastilla, como en Norday Focus (D-158).
- En Profundidad, el cielo ya no lleva estrellas grandes debajo del texto (D-158).
- En Dulce se leen la hora y la batería del móvil. Los logros comunes llevan también la etiqueta «Conocimiento».
- Una contraseña nueva pide 8 caracteres o más. Cambiarla ya no te saca de la app, y cambiar el correo pide la contraseña.

### Arreglos

- Sin conexión, la pestaña Hábitos ya no dice «Aún no tienes hábitos»: dice que no los ha podido cargar y deja reintentar.
- En el detalle de un hábito, la fecha de cada registro se lee «24 dic 2026».
- TalkBack dice qué hace cada botón de icono y lee los días del calendario del detalle.
- La rueda de los minutos sale con la letra de tu identidad, y no con la del móvil.
- El aviso de que las notificaciones están desactivadas se va solo: se quedaba fijo abajo en Hoy.
- En el Perfil y en la Tienda, si algo falla (por ejemplo, la contraseña de ahora está mal), se ve en la propia hoja; antes quedaba tapado detrás.
- «Cómo funciona» dice bien cuándo hay premio por días: al llegar a 3, 7, 30, 100 y 365 con un mismo hábito, seguidos o no.
- Al borrar la cuenta, el aviso dice que se va todo lo de Norday, también lo de las otras apps.
- Textos que no decían lo que pasa: «Pausar» está solo en el detalle del hábito, los semanales valen hasta el domingo incluido y la app tiene efectos de sonido, no música.
- El objetivo de un hábito se llama siempre «objetivo», y no a veces «meta». En inglés, el ritmo es siempre «pace».
- TalkBack dice «1 día completado», en singular.

## 2.1.0 (14) — 20-dic-2026

Estado: publicada en Producción el 20-dic-2026 a las 22:30, al 100 % (aprobada por Google el mismo día, con publicación gestionada), con el backend `6447763` (V50 y V51) desplegado a las 20:39. Con el core 0.73.0. La versión mínima sigue en 13: no obliga a actualizar.

### Cambios

- El Menú ya no tiene la entrada antigua de Colección: la identidad se cambia en Apariencia (T-260).
- «¿Cómo me has encontrado?»: una pregunta de un toque, una sola vez, tras la presentación de Nori (o al abrir la app, si ya la usabas). Se puede saltar (D-132).
- La valoración en Google Play se pide una sola vez: tras tu primer día completado o, desde tu tercer día, tras el primer hábito del día. Antes, hasta tres veces (D-132).
- Los sonidos de logro y de completar suenan a la mitad y el modo silencio los calla (core 0.70).
- El Menú es el mismo que el de Norday Focus, y «Cerrar sesión» está ahora en tu Perfil (T-266).
- En el detalle de un hábito, cada registro enseña lo que ganaste: las monedas, la XP de Nori y los logros (D-126).
- Al final de tu Perfil, el enlace a la política de privacidad, que Google Play pide dentro de la app (core 0.73).

### Arreglos

- Abrir la app desde fuera con un enlace que no conoce ya no deja un error en Crashlytics; se ignora y se apunta para saber de dónde viene (T-259).
- En Android 14 o anterior, la app se dibuja de borde a borde, como en Android 15: la barra de estado deja de tener el velo oscuro y la de navegación queda transparente encima de la app. Quita el aviso de Android vitals de Play Console.

Para anunciar: nada.

## 2.0.0 (13) — 15-dic-2026

Estado: publicada en Producción el 15-dic-2026 a las 23:05, al 100 % (aprobada por Google el 14-dic, con publicación gestionada), con el backend `06285fd` (V34 a V49) desplegado a las 22:57 y el arte del cuarto y de las comidas en producción. Con el core 0.65.0. La versión mínima sube a 13 (23:08): la actualización es obligatoria.

### Novedades

- Al abrir la app sin cuenta, y al cerrar sesión, ves una bienvenida con
  «Continuar con Google», «Entrar con mi correo» y «Empezar sin cuenta». Ya no
  se entra sola como invitado la primera vez, y desaparece «Ya tengo cuenta».
- El icono de la app es ahora Nori, también con los iconos con tema de Android.
- Hasta el 7 de enero, Nori lleva en el icono el gorro de Papá Noel (con los
  iconos con tema, la silueta de siempre).
- Desde la pantalla de Nori se puede compartir una postal de Nori vestido en su terrario, con un texto y el enlace de invitación.
- La pantalla de Nori nueva: la casa de Nori a pantalla completa, la tarjeta del momento y las hojas Comer, Vestir y Decorar.
- La tienda, ordenada en pestañas (Nori, Casa, Identidades, Comida y pausas), con la temporada y las novedades arriba; «Probar» te lleva a Nori con la prenda o el objeto puesto.
- La identidad se cambia en Apariencia (en el Menú), con la vista previa de cada una. Colección desaparece: la ropa y los objetos se ponen en la pantalla de Nori, y la comida, en Comer.
- El widget de Nori pasa a ser dos, uno por tamaño: «Nori pequeño» (2×1) y «Nori» (2×2), con Nori en un rincón de su cuarto y el progreso en un anillo (con «1/3» dentro). Tocar el widget abre la app. «Nori y tus hábitos» (4×2) llega más adelante.
- El selector de widgets de Android (12+) enseña ya cómo es cada widget —2×1 con «1 / 3» y 2×2 con Nori y el anillo— en lugar de Nori sola; en el escritorio, hasta el primer pintado, sigue la vista neutra sin cifras (T-257).
- La hoja «Nori en tu pantalla de inicio» deja elegir entre el widget pequeño (2×1) y el mediano (2×2), con el mediano elegido al abrir. `widget_anadido` lleva ahora `tamanos` con lo puesto (T-256b).
- Neotokyo+ separa lo hecho de lo semanal: lo hecho va en cian (y solo lo hecho) y lo semanal —chip, «Esta semana», objetivo programado— pasa a rosa; la pestaña activa de la barra también va en cian. Profundidad y Dulce no cambian (T-252).
- El widget mediano (2×2) pasa el anillo de hábitos arriba a la derecha, algo más pequeño (56 dp) y sobre un disco del color de la identidad, con «1/3» y «hoy» dentro; el cuarto se ve limpio, sin el velo oscuro, y Nori crece un poco (H44, T-247).
- El cuarto de Nori se abre ya listo: al abrir la app, mientras estás en Hoy, se preparan las imágenes de la casa y de la ropa puesta, para que la primera entrada en la pestaña de Nori no vaya pieza a pieza (H39).
- Cada identidad firma sus títulos de sección y su pestaña activa: Profundidad, estrellita, línea dorada y un punto con resplandor; Neotokyo+, neón; Dulce, subrayado y trazo a lápiz. Propuesta para probar en el móvil (H38).
- El Menú recupera su toque de antes: iconos en el color de las monedas, un filo corto que se desvanece por los lados como separador, y entradas algo más pequeñas (H37).
- Las pistas de Nori llegan al cuarto (con la misma regla: una vez por cuenta, una al día, nunca con la guía) y Hoy estrena una tras un logro: «¡Una serie nueva! En Menú › Mis logros las tienes todas.» (T-208).
- «Cómo funciona» pasa a ocho apartados, en el orden de la app (Hoy, Tus hábitos, Nori y su cuarto, Monedas y tienda, Logros, El ritmo, Nori en tu pantalla, Tu cuenta), y «Ver otra vez la pista» pasa a «Ver otra vez la guía» (T-206).
- Las ayudas dicen la verdad: la satisfacción habla de «¿Cómo te ha ido?» y no de «al marcar», «Cómo funciona» → La tienda habla de identidades y de los muebles del cuarto, y Nori cuenta que vive en su cuarto (T-203).
- En el widget, las cifras de hoy llevan «hábitos hoy» al lado: bajo «1 / 3» en el pequeño y bajo el anillo en el de 2×2, para que se entienda qué cuentan (T-204).

### Mejoras

- Los «?» de la app enlazan con «Cómo funciona» mediante «Saber más» (frecuencia, meta, «esta semana», ritmo, ánimo y XP), y «Cómo funciona» termina con «Escríbenos», que abre el correo a hola@norday.app.
- En inglés, «Cómo funciona» habla de Nori como «he», igual que el resto de la app y la ficha de Play.
- En Hoy, la mini Nori se mueve por toda la altura de la pantalla (antes, solo por la mitad de abajo) y su franja de la derecha es más estrecha: puedes dejarla junto a los checks sin taparlos. Se queda donde la sueltes, también tras actualizar.
- En Hoy, la vuelta de los checks sin hacer es más rápida (1 s cada 4 s), más gruesa y más visible; en Dulce, en rosa.
- Fuera código del Hoy de antes del rediseño que ya no se usaba (no cambia nada para ti).
- Las ayudas de la experiencia de Nori (el «?» de la mascota y «Cómo funciona») dicen el tope de las comidas: 15 por cada comida, hasta 3 al día.
- Sin pausas, «Ir a la tienda» al pausar un hábito abre la tienda nueva directamente en «Comida y pausas».
- En la pestaña de Nori con el cuarto, la barra de estado del sistema ya no enseña el cielo de estrellas sobre el techo: una franja del color del techo la cubre y sus iconos pasan a oscuros; en las demás pestañas, igual que antes (T-198).
- Con la letra del sistema al máximo (2,0) nada se desborda ni se pisa: el título de sección de Hoy, el Menú (nunca más ancho que la pantalla), la cabecera de otro día (el mes se centra en el sitio que deja «Hoy»), el Detalle y el desplegable de categoría del formulario; lo que no cabe baja de línea o se corta con «…», nunca se encoge (T-197).
- El widget de Android: lo hecho va en el color de «hecho», solo hay dos tamaños de letra, el filo de Neotokyo+ es más fino y suave, cada tamaño tiene su previsualización y, sin sesión, invita a abrir Norday en vez de a iniciar sesión (T-196).
- Los espacios del Detalle, Hoy, Hábitos y los estados vuelven a la rejilla de 4 (nada se mueve más de 2 dp), las transiciones usan las duraciones y la curva comunes de `AppMovimiento`, y del arranque a la app se pasa con un fundido (T-195b).
- El acento como texto (la palabra del ritmo, el chip elegido y «En pausa») usa su variante de texto, que contrasta en las tres identidades; cada estilo de letra va en su papel (antetítulos con `Antetitulo`, nombres en `titleMedium`, título del Detalle en `headlineSmall`, sin tamaños a mano) y el icono del hábito mide 20 en todas las pantallas (T-195a).
- Las tarjetas de novedad (presentación, gorro, permiso de avisos y «Así fue tu semana») son una sola, con la fase real de Nori; el gorro tiene «Ahora no» y avisa si falla; y la presentación del alta enseña tu Nori en el huevo en vez de volver a presentarla (T-194).
- En Hoy, Nori pequeña se queda en una franja de abajo y ya no tapa filas, la constelación de Profundidad va detrás del texto con el día abierto, y el sitio del letrero/ramo del día es más bajo (T-193b).
- La fila de Hoy respira más (relleno de 16 × 12), sin el texto «Ver detalle» (queda el chevron junto al nombre), con el mapa de la semana y el ritmo en la misma línea; los títulos de sección son texto normal en mayúsculas por estilo, y el esqueleto de carga tiene la forma real de Hoy (T-193a).
- Tras marcar un hábito sale como mucho un modal (logro > cierre del día; lo que no sale se aplaza a la próxima vez que vuelvas a Hoy) y la valoración pasa al Detalle como «¿Cómo te ha ido?» (T-192b).
- El check de Hoy se pinta al momento, sin esperar a la red; si falla, vuelve a pendiente con un aviso, como deshacer (T-192a).
- Tocar un hábito abre siempre el Detalle (también desde Hábitos) y «Pausar» vive solo ahí; Hoy y Hábitos sin hábitos enseñan a Nori con «Crear mi primer hábito», y el Detalle carga con esqueleto y, si falla, con «Reintentar» (T-191).
- Todas las hojas de abajo (Minutos, Ritmo, Meta, Categoría, Icono y las acciones de una categoría) salen de una sola función, con la forma, el fondo y la barrita de la identidad; la celda elegible de emojis e iconos comparte forma, y el permiso de avisos del formulario es la tarjeta de Nori de siempre (T-190).
- Detalle, Formulario, Ideas, Cómo funciona e Invitar llevan el cielo de la identidad con la barra transparente, como Logros y Tienda; el formulario toma la forma de la identidad y sus campos, el borde del tema. «Empieza con una idea» ya no repite el título (T-189).
- El Menú: entradas más cómodas, iconos neutros, forma de la identidad sin sombra negra, y «Cerrar sesión» pide confirmación. Con una hoja de Nori abierta, atrás solo la cierra (T-188).

Las versiones anteriores están en la historia de git de este fichero.
