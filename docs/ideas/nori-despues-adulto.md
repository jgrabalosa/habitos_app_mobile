# Qué pasa después de Nori adulto (idea 47): estudio y propuesta

_Claude, 1-dic-2026, a petición de Quim («Investiga qué podemos hacer, piensa cosas y revisa otras apps. También puedes buscar investigaciones psicológicas»). Leído el código de `main` (backend `2834864`, `MascotaService`). Parte de `rebalanceo.md` §7.5. **Quim, 18:31: «Esto se va a idea por ahora»**: se retoma cuando él quiera, con las preguntas del punto 6._

## 1. Cómo es hoy
- **Nori sube un nivel cada 35 XP, siempre igual.** Es huevo en los niveles 1 y 2, cría del 3 al 10 y **adulto desde el 11**. Después los niveles siguen subiendo y **no cambia nada**: ni Nori, ni la casa, ni un logro (solo hay `MASCOTA_CRIA` y `MASCOTA_ADULTO`).
- **La XP sale de dos sitios:** 5 por hábito hecho y 15 por comida, como mucho 3 comidas al día (45 XP). Con la comida, el nivel dice más de lo que se compra que de lo que se hace:

  | Nivel | XP | Solo hábitos (3 hábitos al 70 %, ~10 XP/día) | Con 1 comida al día (~25) | Con 3 comidas (~55) |
  |---|---|---|---|---|
  | 11 (adulto) | 350 | ~1 mes | 2 semanas | 6 días |
  | 20 | 665 | 2 meses | 26 días | 12 días |
  | 50 | 1.715 | 5 meses y medio | 2 meses | 1 mes |
  | 100 | 3.465 | 11 meses | 4 meses y medio | 2 meses |

- **Nori adulto llega hacia el mes**, cuando la novedad empieza a bajar (`rebalanceo.md`). Y el hábito tarda de media **66 días** en hacerse automático: **Nori deja de cambiar justo antes de que el hábito se asiente.**

## 2. Lo que hacen otras apps
| App | Qué pasa cuando la mascota ya ha crecido | Lo que cogemos |
|---|---|---|
| **Finch** | El pájaro crece por **días de aventura** (pequeño a los 7, adulto a los 67) y la app te dice cuánto falta para la siguiente etapa. Ya adulto sigue saliendo de aventura, vuelve con historias, desarrolla su personalidad y **crece la relación** con él | Contar días, no XP; decir cuánto falta; la relación sigue creciendo |
| **Pokémon GO (el compañero)** | Cuatro niveles de **amistad** (bueno, gran, ultra y mejor compañero, a 1, 70, 150 y 300 corazones). Cada uno desbloquea algo: te trae regalos, recuerdos, y al final un lazo. **Los niveles de amistad nunca bajan** | Niveles de amistad que nunca bajan; regalos y un lazo |
| **Neko Atsume** | Un gato que viene muchas veces te deja **un recuerdo** (una pluma, unas cerillas mojadas). Nadie sabe cuándo | El regalo por la relación, sin fecha fija |
| **Habitica** | Tope en el nivel 100 y el **Orbe del Renacimiento**: vuelves al nivel 1. Un jugador cuenta que, a la tercera, ya no tiene gracia | **No reiniciar a Nori:** perderlo no encaja con «Nori nunca empeora» |
| **Tamagotchi** | La mascota envejece, muere y llega otra generación | **Descartado** por la misma regla |

## 3. Lo que dice la psicología
- **El hábito se asienta a los 66 días de media (de 18 a 254), y después la automaticidad se estanca** (Lally, UCL, 2010). Pasado ese punto, la app ya no tiene que empujar: le toca **acompañar y celebrar**, no inventar más metas.
- **Al llegar a una meta se levanta el pie del acelerador** (Green y Anderson, Wharton: los récords personales como punto de referencia). Nori adulto es una meta alcanzada: sin otra a la vista, toca bajón.
- **A mitad de camino la motivación cae al mínimo** («Stuck in the Middle», Bonezzi y otros): el principio y el final quedan lejos. → **Metas cercanas y escalonadas**, no un nivel 100 a un año.
- **Los premios de fuera pueden comerse las ganas de dentro** (el efecto de sobrejustificación). → Que lo de después no sean más puntos, sino **cosas de Nori y de la relación**.
- **Nos acostumbramos a lo bueno** (la adaptación hedónica), y **lo inesperado alegra más que lo previsto** (el error de predicción de la dopamina, Schultz). → Alguna sorpresa pequeña, **sin parecerse a una tragaperras**: nunca se paga, nunca se pierde y siempre llega.
- **El apego a una mascota se relaciona con el bienestar a través de las tres necesidades** (autonomía, competencia y vínculo). → Lo de después de adulto refuerza **el vínculo con Nori**.

## 4. Ideas
1. **Los días buenos con Nori.** Un contador que **nunca baja**: los días en que hiciste al menos un hábito (como los días de aventura de Finch). No es una racha: un día sin nada no quita nada. Como no sale de la XP, **la comida no lo acelera** («crecer no es comprar»).
2. **El camino de Nori:** hitos en días buenos, cada vez más espaciados (30, 66, 100, 150, 200, 365, 500 y 730), y Nori dice **cuánto falta para el siguiente**: «Faltan 9 días buenos para…». Metas cercanas.
3. **Lo que trae cada hito**, siempre gratis y para siempre:
   - **un gesto nuevo de Nori** (una voltereta, silbar, saludar al abrir la app): por código, sin arte;
   - **un detalle en la casa** que cuenta vuestra historia (una foto de los dos en la pared, una plantita que crece, una estrella con su nombre en el cielo de Profundidad): arte pequeño;
   - **un regalo de Nori**: una comida de premio que no se vende (la semilla estelar o el néctar de arcoíris) o un objeto exclusivo;
   - **el lazo de mejor amigo** en el hito grande (365), como el de Pokémon GO.
4. **La flor de Nori.** Nori es un brote: en vez de una cuarta fase, **una flor que le va creciendo en la cabeza**, capullo a los 100 días buenos y abierta a los 365. Se ve de un vistazo que lleva mucho contigo. Es arte de marketing (una capa encima de Nori, en sus fases).
5. **Las sorpresas de Nori:** a partir de adulto, de vez en cuando (unas dos veces al mes, sin día fijo) Nori vuelve de un paseo con algo pequeño, como los recuerdos de Neko Atsume: una frase, una piedrecita para la casa o una comida de premio. Sin pagar y sin perder nada.
6. **Arreglar el nivel.** Se puede dejar como está (solo un número) o **ocultarlo después de adulto** y enseñar los días buenos. Lo que no recomiendo: que suba más caro (la comida lo seguiría inflando) o reiniciarlo (Habitica).
7. **Descartadas:** renacer o reiniciar a Nori, generaciones, que envejezca, rankings, rachas y cualquier cosa que se pierda por no entrar.

## 5. La propuesta
**Después de adulto, Nori no crece: se hace más vuestro.** Las ideas 1, 2 y 3 en una primera fase, que se hace por código y **no espera a marketing**:
- **un contador de días buenos** que nunca baja, en la pantalla de Nori («142 días buenos juntos»);
- **el camino**, con los 8 hitos y cuánto falta para el siguiente;
- **en cada hito, un gesto nuevo de Nori** (por código) y, en algunos, **un regalo**: la comida de premio y, en el de 365, el lazo;
- **un logro por hito grande** (100 y 365), con el modelo común.

**Después, con arte de marketing:** la flor (4), los detalles de la casa (3) y las sorpresas (5).

**Las tarjetas** (para cuando se decida): el backend, con el contador (en la mascota: se suma el primer hábito hecho de cada día, y nunca resta aunque se deshaga uno de otro día), los hitos, los regalos y los logros; y el core, con el contador, el camino, los gestos y el aviso del hito.

## 6. Preguntas para Quim
1. **¿El eje son los días buenos** (lo que propongo: no se compra con comida y nunca baja) **o el nivel de siempre?**
2. **¿Qué trae cada hito en la primera fase?** Gestos nuevos, regalos (comida de premio), el lazo, logros: todos o algunos.
3. **¿La flor de Nori** (una capa de arte) **te gusta** para pedirla a marketing?
4. **¿El nivel se sigue viendo** después de adulto, o se cambia por los días buenos?
5. **¿Cuándo?**

## Fuentes
- Finch: [FAQ de Finch](https://befinch.notion.site/Finch-FAQ-474652d0123d4883ac7a0cd6c8f5aa70) · [Android Authority](https://androidauthority.com/finch-habit-tracker-app-hands-on-3537434) · [App Store](https://apps.apple.com/PH/app/id1528595748)
- Pokémon GO: [Niantic, Buddy Adventure](https://niantic.helpshift.com/hc/faq/2155-buddy-adventure) · [Pokémon GO Hub](https://www.pokemongohub.net/post/guide/buddy-adventure-guide-everything-you-need-to-know)
- Neko Atsume: [MobyGames](https://www.mobygames.com/game/75842/neko-atsume-kitty-collector/)
- Habitica: [el Orbe del Renacimiento](https://habitica.fandom.com/wiki/Orb_of_Rebirth) · [un jugador](https://steemit.steemapps.com/motivation/@ashleighmattern/habitica-the-game-that-can-change-your-life)
- Psicología: [Lally, 66 días (BPS)](https://bps.org.uk/research-digest/how-form-habit) · [Wharton, los récords personales](https://www.weforum.org/stories/leadership/what-science-says-about-quitting-while-you-re-ahead/) · [NYU, «Stuck in the Middle»](https://stern.nyu.edu/experience-stern/faculty-research/andrea-bonezzi-motivation) · [Schultz, el error de predicción](https://pmc.ncbi.nlm.nih.gov/articles/PMC4826767) · [Greater Good, la adaptación hedónica](https://greatergood.berkeley.edu/article/item/how_to_stop_taking_things_for_granted) · [el apego a la mascota y las necesidades básicas](https://koreascience.kr/article/JAKO202321257634712.page?lang=en)
