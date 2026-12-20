# Invitar a un amigo

`lib/screens/invitar_screen.dart`, desde el Menú. Todo vive en esta app: sin
cambios en el core ni en el servidor.

## La postal

`TarjetaInvitacion`: 4:5, 360 × 450 puntos, capturada a 1080 × 1350 px.

- El fondo de la identidad a sangre, sin panel.
- La Nori de quien invita, grande (la figura ocupa el 57 % del alto), en su
  fase y vestida (`NoriVestida` con `prendasEquipadasNotifier`; se importa de
  `package:norday_flutter_core/widgets/nori_vestida.dart`, no está en el
  barrel). Sin el arte descargado, sin prendas.
- Arriba, un dato de quien invita, de `getMascota`: «Pipo ya es cría · nivel
  7», o «Mi Nori …» sin nombre. Un interruptor, encendido, lo quita antes de
  compartir.
- Abajo, el wordmark pequeño.
- **El enlace no se dibuja**: `https://norday.app/invitar` va en la última
  línea del texto que acompaña, donde se puede pulsar.

El dibujo de Nori deja aire distinto en cada fase: `_encuadreNori` guarda
cuánto ocupa la figura. Si cambia el arte de Nori, se vuelve a medir con
`test/postal_exportar_test.dart`.

## Qué hace

1. Al abrir, mide `invitar_abierto` y pide la mascota. Mientras llega, la
   postal sale sin Nori y «Compartir» espera.
2. «Compartir» captura la postal y la manda con el texto al menú de
   `share_plus`.
3. Mide `invitar_compartido` con `resultado` (`compartido`, `cancelado`,
   `no_disponible`) y `con_dato`. Nunca el nombre.

## Casos

- **Sin red o con error**: Nori adulta, sin dato ni interruptor; se comparte
  igual, con `con_dato` a `false`.
- **Sin nivel**: como sin red, en la fase que llegó.
- **Interruptor apagado**: sin la línea del dato; Nori, igual.

## Ver la postal sin móvil

```
flutter test test/postal_exportar_test.dart --dart-define=EXPORTAR_POSTAL=true
```

Deja en `build/postal/` las tres identidades con y sin dato, y el huevo y la
adulta en Profundidad. Sin la variable, esos tests se omiten.
