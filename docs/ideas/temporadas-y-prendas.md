# Temporadas y prendas de Nori: lo que hay que saber para la siguiente

_Destilado del diseño de «Nori vestida» (Quim, 14 a 18-nov-2026) y del arte en el servidor (16-nov). Cómo funciona hoy, en el core: `prendas-de-nori.md`, `arte-prendas.md` y `nori-canonica.md`. Aquí queda lo que no está en el código: las reglas, por qué y las debilidades. La primera temporada (invierno y Navidad 2026) salió con la 2.0._

## Reglas en vigor
- **Prendas sueltas, una por sitio.** La colección es solo una etiqueta (tienda y marketing). Sitios de hoy: `Cabeza` y `Cuerpo`; uno nuevo es una categoría más y un hueco más en el orden de capas, sin tocar lo de hoy.
- **Venta por periodos con la tabla `oferta`** (producto, desde, hasta, precio). Sin ofertas, se vende siempre a su precio; con ofertas, solo dentro de una vigente y a su precio. **Precio 0 = regalo**, sin mirar el saldo. **Volver a venderla otro año es otra fila.** Las fechas, en la zona del usuario. **Equipar no mira fechas.**
- **Lo de temporada vuelve** el año siguiente (D-71): nada de «ahora o nunca», ni cuentas atrás ni «últimos días».
- **Lo comprado se lee del inventario, nunca del catálogo:** al acabar la temporada sale del catálogo, pero sigue siendo tuyo.
- **El alta de una prenda:** `origenApp = null` y en la lista `PRODUCTOS` de `CatalogoGamificacionInitializer` (si no, el siguiente arranque la retira); con `coleccion` y `version_minima_core`; ofertas con fechas completas, sin solaparse.
- **El arte, del servidor** (`/arte/` de los dominios de la API, con manifiesto; ficheros con la huella de los píxeles en el nombre e inmutables; el manifiesto, 5 minutos de caché). Se publica con `publicar_arte.py`, siempre con el manifiesto del servidor: primero staging, después producción.
- **Cada prenda dice qué capas oculta** (`oculta: [brote]`) y, si no oculta el brote, cuánto lo sube en cada fase. Imagen por `<codigo>_<fase>_<estado>` y, si no, `<codigo>_<fase>`; sin imagen, no se pinta. Cada prenda dice en qué fases se ve.
- **Lo que no se tapa es la pantalla negra de la cara** (con 6 px de margen). Un gorro baja por los lados de la cabeza.
- **El arte:** sobre el cuerpo sin brote original y sobre fondo transparente o neutro, **nunca verde** (deja halo sobre Dulce). Unas 5 imágenes por prenda (una por fase, más la cría dormida y quizá el adulto dormido en las de cuerpo).
- **Textos:** nombres y descripciones en el core (`CatalogosCore`, por código `PRENDA_*`), en es, en y pt; el backend solo da el nombre de caída. Nori es chico; la palabra es «monedas».
- **Marketing** no anuncia hasta que la app avisa de que sale la versión.

## Debilidades a largo plazo
1. **La memoria, no el peso:** cada capa ocupa 4 MB al pintarse; se descomprime al tamaño en pantalla (`ImagenMascota`).
2. **Nori queda congelada:** todo el armario está dibujado sobre la silueta de las 12 imágenes base (un contrato con versión). Una fase o pose nueva obliga a repasar todas las prendas.
3. **Versiones antiguas de la app:** el catálogo filtra por la versión del core (`X-Norday-Core`, `version_minima_core`) para que una app vieja no compre lo que no sabe pintar.
4. **Sitios que chocan** (capucha y cuello, gorro y orejas): la regla general `oculta`.
5. **Catálogo y economía:** unas 30 prendas al año piden colecciones y precios que encajen con lo que se gana (`rebalanceo.md`).
6. **«Si se ve bien en mi móvil, se ve bien en todos» no basta:** halos sobre fondos claros, rayas muy pequeñas, móviles con poca memoria. La hoja de revisión del core (`tool/nori_canonica/hoja_revision.py`) antes de publicar.

## Precios de referencia (D-71)
Identidad 1.250 · gorro de lana y bufanda 400 · traje 500 · pausa 350 · comida 100 · el gorro de Papá Noel, regalo.
