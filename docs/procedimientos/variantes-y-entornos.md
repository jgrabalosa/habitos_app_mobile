# Variantes: produccion y prueba

Las reglas de cada compilación están en el `CLAUDE.md`; los comandos, en el
`README.md`. Aquí, el detalle.

| Flavor | Paquete | Nombre | Backend |
|---|---|---|---|
| `produccion` | `com.norday.habitos` | Norday Habits | Producción (por defecto) |
| `prueba` | `com.norday.habitos.prueba` | Habits PRUEBA | Staging, con `--dart-define=NORDAY_API_URL=https://staging-api.norday.app/api` |

- **`lib/entorno.dart`** para la app en «Entorno incorrecto», sin hacer
  ninguna petición, si el flavor y la URL no cuadran: `prueba` contra
  producción, `produccion` contra otra cosa, o sin flavor.
- **Cinta «PRUEBA»** arriba a la derecha en todas las pantallas de la de
  prueba, también en el login (`conCintaDeEntorno`, en el `builder` del
  `MaterialApp`). Sin cinta, es producción.
- **La de prueba nunca abre Google Play**: si falta Focus PRUEBA, «Empezar
  sesión» lo dice (`AperturaEnfoque.faltaPrueba`) en vez de ir a la ficha, que
  lleva a la Focus de producción.
- **El nombre visible** sale de `manifestPlaceholders["appLabel"]` en
  `android/app/build.gradle.kts`, no del manifest.
- **`google-services.json` lleva las dos apps** (proyecto `habitos-app-5a054`).
  Google Sign-In de la de prueba tiene sus clientes OAuth Android en Google
  Cloud, con la huella de depuración y la de subida. La de producción se
  instala desde Play firmada con la **clave de firma de apps de Play**, no con
  la de subida: su SHA-1 (Play Console → Integridad de la app → Firma de apps)
  tiene que estar en Firebase y en un cliente OAuth Android de
  `com.norday.habitos`. Sin ella, Google Sign-In falla en la app de Play
  aunque funcione en una build local.
