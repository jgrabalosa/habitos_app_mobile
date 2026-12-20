# La economía de Norday Habits: lo decidido y la investigación

_Del rebalanceo del 24-nov-2026 (D-71) y su auditoría del 12-dic (D-113). Las cifras de entonces salieron del backend (`ParametrosPremio`, `LogrosHabitosInitializer`, `CatalogoGamificacionInitializer`, `ProductosHabitosInitializer`, `MascotaService`, `ProductoService`): al retomarlo, mirarlas otra vez en el código._

## Lo decidido (D-71 y D-113)
- **Lo que se gana no cambia.** Sube lo que se compra, igual para todos y fijo. Lo comprado y los saldos no se tocan.
- **Precios:** identidad 1.250 (la primera, gratis) · gorro de lana y bufanda 400 · traje de Papá Noel 500 · gorro de Papá Noel, regalo · pausa 350 · comida 100. La casa: 9 básicas a 0 y Brote, 13 piezas, 5.450.
- **Nori, como mucho 3 comidas al día** (45 XP); la cuarta no se gasta y Nori dice que está lleno.
- **Lo de temporada vuelve**, el año siguiente y ampliado: nada de «ahora o nunca».
- **Auditoría del 12-dic: los precios se quedan.** Todo lo que se queda, unas 10.150 monedas: ~8 meses el usuario ligero, ~3-4 el normal, ~2 el constante; encaja con los ~66 días de un hábito. RACHA_150 a RACHA_300 a 250, definitivos. «Recetario completo» cuenta solo las comidas a la venta hoy.
- **Lo que mantiene viva la economía: algo nuevo cada mes.**
- **Pendiente:** la revisión con los datos reales de producción (saldos, lo ganado y lo gastado por concepto; consulta de solo lectura en el VPS como `root`). **Idea aparcada:** una segunda moneda, más difícil de ganar, para lo más especial («me gusta, pero no para ahora»).

## Lo que se ganaba (24-nov)
| Fuente | Cuánto |
|---|---|
| Un día de hábito bien hecho (diario o semanal) | 25 monedas y 5 XP |
| Semana completa en un semanal | +20 % de lo ganado esa semana con ese hábito |
| Hitos de cada hábito (una vez por hábito) | 50, 100, 300, 750 y 2.000 a los 3, 7, 30, 100 y 365 días hechos |
| Logros de Habits (una vez) | ~4.850: constancia, ritmo, volumen, inicio y variedad |
| Logros del motor (una vez) | ~1.050: identidades (250 cada una), fases de Nori e inicio |
| Comer (Nori) | 15 XP por comida |

**Nori:** 35 XP por nivel; cría en el 3 y **adulto en el 11** (350 XP). Lo que pasa después de adulto: `nori-despues-adulto.md`.

**Tres usuarios tipo (modelo):** ligero (2 hábitos, 50 %) ~25 al día; normal (3 hábitos, 70 %) ~52; constante (5 hábitos, 90 %) ~112. A la larga, lo que más paga son los días (el 70 % de lo ganado en un año); los logros y los hitos pesan al principio.

## Cómo lo hacen otras apps
| App | Cómo se gana | Cómo se gasta | Lo que enseña |
|---|---|---|---|
| **Finch** | Dos monedas: la energía (por objetivo; hace crecer al pájaro) y las piedras arcoíris (misiones, eventos, hitos) | Ropa y muebles; regalar cuesta 200 piedras | **Separa crecer de comprar.** Hitos tempranos y frecuentes. Si se pasa de caro, molesta |
| **Habitica** | Oro por tarea según dificultad; una diaria que se cumple siempre da menos con el tiempo | Equipo, pociones, premios propios | Rendimientos decrecientes en lo rutinario |
| **Forest** | ~3 monedas por 10 minutos | Un árbol nuevo, 500 a 2.000 | **Demasiado escaso frustra** |
| **Focus Friend** | Calcetines según la sesión | Al principio cientos; después, miles; cada habitación más cara | Costes que suben; colecciones por temas |
| **Duolingo** | Gemas por misiones, ligas y logros | Comodines | **Una moneda sin en qué gastarla deja de importar** |

**La regla de las economías de juego:** lo que entra («grifos») y lo que sale («sumideros») tienen que equilibrarse; sin sumideros, se acumula hasta que nada vale la pena; se mantiene viva **añadiendo contenido nuevo** cada cierto tiempo.

## Qué dice la psicología
1. **Premios y motivación propia** (Deci, Koestner y Ryan, 1999): los premios tangibles y esperados rebajan la motivación propia; el refuerzo positivo la sube. En tareas poco interesantes (beber agua), el premio ayuda (Cameron y Pierce). → Las monedas, como **reconocimiento**, no como sueldo.
2. **Autodeterminación:** puntos y niveles dan competencia; **elegir y personalizar da autonomía**. → La casa, la ropa y la identidad que eliges tú.
3. **Gamificación** (Sailer y Homner, 2020): efectos pequeños pero reales; mejor con historia y relación. → Nori y su casa pesan más que las cifras.
4. **La novedad se gasta** (baja a las cuatro semanas); lo que frena el declive es la variedad. → **Novedades cada mes, no premios más grandes.**
5. **El gradiente de la meta** (Kivetz y otros, 2006): se acelera al acercarse y un empujón inicial ayuda. → Enseñar lo que falta y regalar el primer paso.
6. **Un hábito tarda ~66 días** (Lally y otros, 2009) y saltarse un día no lo estropea. → Acompañar bien los primeros meses; nunca castigar un día perdido.
7. **El lado oscuro:** rachas que dan ansiedad, FOMO, cuentas atrás. → Sin escasez artificial: lo de temporada vuelve y nada se pierde por no entrar.

## Fuentes
- Finch: [Energía y piedras arcoíris](https://help.finchcare.com/hc/en-us/articles/37780134479757-Energy-vs-Rainbow-Stones) · [Deconstructor of Fun](https://www.deconstructoroffun.com/blog/x0hd2ssr80y5n7gv0w967pg7hwd7tl)
- Habitica: [Oro (GP)](https://habitica.fandom.com/wiki/GP)
- Focus Friend: [Deconstructor of Fun](https://www.deconstructoroffun.com/blog/hay-day-with-a-to-do-list-how-focus-friend-cracked-productivity-retention)
- Duolingo: [UX Design, «Duolingo's economy is broken»](https://uxdesign.cc/ux-design-spotlight-duolingos-economy-is-broken-eae6653d9687)
- Economías de juego: [Unity, guía](https://unity.com/resources/game-economy-design-guide) · [1kx, sumideros y grifos](https://medium.com/1kxnetwork/sinks-faucets-lessons-on-designing-effective-virtual-game-economies-c8daf6b88d05)
- Psicología: [Deci, Koestner y Ryan 1999](https://pubmed.ncbi.nlm.nih.gov/10589297/) · [Cameron y Pierce](https://link.springer.com/doi/10.1007/BF03392017) · [Sailer y Homner 2020](https://opus.bibliothek.uni-augsburg.de/opus4/frontdoor/index/index/docId/109056) · [Efecto novedad](https://dro.dur.ac.uk/36081) · [Kivetz, Urminsky y Zheng 2006](https://business.columbia.edu/faculty/research/goal-gradient-hypothesis-resurrected-purchase-acceleration-illusionary-goal) · [Lally (UCL)](https://www.ucl.ac.uk/news/2009/aug/how-long-does-it-take-form-habit)
