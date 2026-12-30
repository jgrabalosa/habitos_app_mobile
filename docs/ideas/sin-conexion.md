# La app sin cobertura: qué hace hoy y qué hacer

_Informe de un agente de investigación, 21-nov-2026, por encargo de Quim («¿la app no debería guardar lo que se hace sin conexión y mandarlo después? ¿Cuáles son las buenas prácticas?»). Origen: el 21-nov, con la APK de prueba, comprar una Pausa dio «Sin conexión» y al repetir fue bien. **Sin decidir nada todavía** (el primer escalón quedó en «Futuro», D-58). [H] = hecho comprobado; [R] = recomendación._

## 1. Qué hacía el código al cortarse la red (21-nov) [H]
Leído en `norday_flutter_core` `7d2c8ab`, `habitos_app_mobile` `604a1c2` y `habitos-app` `6a0ef79`. Al retomarlo, comprobarlo otra vez contra el código de entonces.
- **`ApiServiceCore.enviar()`** (`lib/services/api_service_core.dart`): timeout de 15 s (30 en el login). `TimeoutException` → «La conexión ha tardado demasiado»; cualquier `ClientException` u otro error → «Sin conexión. Comprueba tu red…». **Sin reintentos, sin cola, sin `connectivity_plus` y sin base de datos local** (solo `shared_preferences` y `flutter_secure_storage`).
- **`comprarProducto()`**: un `POST` sin cuerpo ni clave. Si falla, un SnackBar; si va bien, recarga los datos, que tienen su propio `catch` y también pueden decir «Sin conexión».
- **Backend, `ProductoService.comprarProducto`**: bloquea al usuario y mira el saldo. La Pausa es `CONSUMIBLE`: cada compra suma `cantidad + 1` y cobra un `COMPRA` en `usuario_moneda`. **Un consumible repetido se cobra otra vez**; un `EQUIPABLE` repetido da 409.
- **Lo que significa:** «Sin conexión» no demuestra que la compra no llegara: la red puede caerse después de mandar el `POST`, puede haber fallado solo la recarga de después, y un `.timeout()` de Dart no cancela la petición.
- **Completados:** `completarHabito()` manda `fecha: null` para hoy (el servidor decide el día en la zona del usuario); los de veces van **sin clave**. El backend **ya acepta `clave`** (UUID) en cualquier completado (`registro.clave_cliente`, único, V23) y rechaza fechas futuras o anteriores al lunes de la semana. Deshacer necesita el `registroId` del servidor.

## 2. Cómo lo hacen las apps buenas
- [H] **Android (guía oficial):** la base local es la fuente de verdad; tres formas de escribir: *online-only* para lo crítico («transferencias bancarias», con la UI desactivada sin red), en cola para lo no crítico, y *lazy* para lo crítico que puede esperar. Reintentos con backoff solo para errores de red, con tope; WorkManager con `CONNECTED`; conflictos, «gana la última» con versiones.
- [H] **Flutter (guía oficial):** lo mismo: un repositorio, un flag `synchronized` por registro, sincronizar con `Timer` o `workmanager`, `connectivity_plus` antes.
- [H] **Todoist:** cada comando lleva un `uuid` del cliente; los objetos nuevos sin red, un `temp_id` que el servidor cambia por el real.
- [H] **Habitica:** el servidor manda; lo que no llega no existe. **Loop:** todo local, sin cuenta (no aplica a una economía compartida).
- [R] Las apps con la economía en el servidor no son *offline-first* del todo: leen de una copia local, ponen en cola lo de poco riesgo con clave, y **el dinero siempre con red**.

## 3. Qué se puede hacer sin conexión en Norday [R]
- **Completar: sí, en cola.** UUID al tocar, `{habitoId, clave, fechaLocal, instante}`, «pendiente» en la UI sin monedas confirmadas; al sincronizar, con **`fecha` explícita** (si no, un completado del domingo que llega el lunes cuenta el lunes). Choca con el suelo del «lunes de esta semana»: habría que decidir un margen (por ejemplo, 48 h si la clave se creó dentro de plazo).
- **Comprar: no, se bloquea sin red.** Encolar permite gastar dos veces el mismo saldo (dos móviles, dos apps). Si la compra falla por red, se reintenta con la misma clave.
- **Trampas:** la hora del móvil, acotada por el servidor y una ventana corta respecto a la hora de llegada; el doble gasto ya lo frena el bloqueo del usuario: falta que un reintento no vuelva a comprar.

## 4. Idempotencia
- [H] **Stripe:** clave del cliente (UUID v4); el servidor guarda la primera respuesta y la devuelve en los reintentos; parámetros distintos → error; las claves se pueden purgar a las 24 h. **Borrador IETF `Idempotency-Key`** (-08, 22-oct-2026, aún no es RFC): misma clave con otro cuerpo → 422; reintento con la original en curso → 409; sin clave cuando es obligatoria → 400.
- [R] **Compra:** cabecera `Idempotency-Key: <uuid>` creada al pulsar «Comprar» y repetida en cada reintento de esa pulsación; en el backend, una tabla `compra(clave UNIQUE, usuario_id, producto_id, resultado, fecha)` en la misma transacción que cobra (el patrón de `sesion_enfoque` y `registro.clave_cliente`). Misma clave y producto → el resultado guardado; otro producto → 422. **Completados:** que la app mande `clave` también en los de veces.

## 5. Herramientas [H, pub.dev a 21-nov-2026]
- Base local: **drift** 2.35.4 y **sqflite** 2.4.6, mantenidas; **isar** (abr-2023) y **hive** (jun-2022), paradas (forks activos: `isar_community`, `hive_ce`); objectbox 5.3.2; sembast 3.10.1. **workmanager** 0.10.10. **connectivity_plus** 7.3.2: tener red no es tener internet (lo dice su página).
- [R] drift si algún día hace falta cola; `connectivity_plus` solo como pista; `workmanager` solo en el último escalón (batería; poco fiable en iOS).
- **Play Billing, para cuando se cobre:** reconocer o consumir en 3 días o Google reembolsa; verificar `purchaseToken` en el backend; `queryPurchasesAsync()` en `onResume` (el caso «pagado pero sin red» está documentado).

## 6. Recomendación por escalones [R]
1. **Que no se cobre dos veces (barato, primero):** `Idempotency-Key` en la compra (backend y core); tras un fallo de red, «No sabemos si se completó» y recargar saldo e inventario antes de dejar repetir; separar el error de la compra del de la recarga; `clave` también en los completados de veces. Riesgo bajo: la APK instalada no manda clave y el backend la acepta sin ella, como hoy.
2. **Reintento corto y botón sin red:** 2–3 reintentos (1, 3, 8 s) solo por timeout, red o 5xx, con la misma clave; «Comprar» desactivado sin red; copia de lectura de hábitos y saldo.
3. **Cola de completados, solo si los usuarios lo piden:** complica deshacer (por clave), logros que aparecen tarde, el suelo semanal, dos apps contra el mismo saldo y varios móviles.
4. **Sincronización en segundo plano,** solo si la 3 se queda corta.

**Nunca:** comprar sin conexión ni dar por buenas en el móvil las monedas calculadas allí.

## Fuentes
- https://developer.android.com/topic/architecture/data-layer/offline-first
- https://docs.flutter.dev/app-architecture/design-patterns/offline-first
- https://docs.stripe.com/api/idempotent_requests
- https://datatracker.ietf.org/doc/draft-ietf-httpapi-idempotency-key-header/
- https://developer.todoist.com/api/v1/
- https://habitica.fandom.com/wiki/Sync
- https://raw.githubusercontent.com/iSoron/uhabits/dev/README.md
- https://pub.dev/packages/connectivity_plus
- https://developer.android.com/google/play/billing/integrate
