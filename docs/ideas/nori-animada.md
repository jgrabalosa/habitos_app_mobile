# Nori animada para la app (Nori viva)

_Del diseño aprobado por Quim el 13-nov-2026 (el encargo «Diseño de la app y Nori»). Lo que ya se hizo de aquel encargo (iconos por hábito, Nori vestida) vive en el código y en los docs del core; aquí queda lo pendiente. Lo hace Claude o el robot (core) cuando estén las imágenes._

## Decisiones
1. **IA, sí** para el arte de Nori (las imágenes ya salieron de Gemini y ChatGPT).
2. **Nori se anima por código.** Para la app se compara con Rive (como en la web) y con la técnica de [`bot-avatar`](https://github.com/Jaciezyt/bot-avatar) rehecha en Flutter: Nori por capas desde un solo dibujo de frente, con paralaje para un falso 3D, primero los ojos y luego la cabeza, mirando hacia donde se toca (o con el giroscopio), con gestos (asentir) y caras según su ánimo (Quim, 13-dic).
3. **En el cuarto, Nori sigue quieta** (D-105); la animación es para el resto de sitios.

## Lo que hay
- 12 imágenes planas: 3 fases × 4 ánimos.
- `MascotaAnimadaViva` las mueve por código: respiración, vaivén y balanceo según el ánimo.
- No parpadea, no reacciona, y al cambiar de ánimo salta de una imagen a otra.

## La idea
La cara de Nori es una pantalla negra con ojos y boca de luz verde. Si se «apaga» esa pantalla en la imagen, la cara se puede dibujar por código encima y animarla sin tocar el cuerpo.

## Lo que hace falta
1. **Tres imágenes de «Nori sin cara»,** una por fase, con la pantalla negra vacía y todo lo demás idéntico. Las hace Quim (con la misma IA, «apaga la pantalla de la cara y deja todo lo demás igual», o a mano en Photopea). **Solo puede cambiar lo de dentro del visor, nunca la silueta:** las prendas de Nori están dibujadas sobre ella.
2. **La cara, dibujada en Flutter:** ojos y boca verdes como formas, una cara por cada uno de los 4 ánimos. El diseño de las caras, de marketing.
3. **Movimiento:** parpadeo de vez en cuando; cambio de ánimo con transición suave; reacción al marcar un hábito (un saltito y ojos de alegría).
4. **Donde ya sale Nori, sale la nueva:** Hoy, la pantalla de la mascota y el resto de sitios donde se usa `MascotaAnimadaViva`. Las mismas fases y ánimos que calcula el backend.
5. **Con Nori vestida:** la cara va justo encima del cuerpo y debajo de las prendas (el orden de capas del core).

**Clips con IA, aparte:** para momentos que no cambian (el nacimiento de huevo a cría, el splash) y para redes, en **WebP animado**, no en GIF (el GIF tiene transparencia de todo o nada y 256 colores).

## Candidatas de «pantalla por pantalla» (sin confirmar)
- Primer hábito: el huevo se mueve al marcar el primer hábito.
- Hoy: el estado vacío, con Nori durmiendo.
- Mascota: tocar a Nori (cosquillas) y comer con animación.
- Detalle de hábito: el calendario del mes con el dibujo de la identidad.
- Ideas de hábito: una imagen pequeña por idea.
