import 'package:norday_flutter_core/norday_flutter_core.dart';

/// Los receptores del widget de Nori (Kotlin, T-009a; tres tamaños en T-166).
///
/// Van completos, con el paquete, porque el flavor `prueba` cambia el
/// `applicationId` (`com.norday.habitos.prueba`) pero las clases siguen en
/// `com.norday.habitos`: con el nombre corto, `home_widget` buscaría la clase
/// dentro del paquete del flavor y no la encontraría.

/// El 2×2 («Nori»). Conserva el nombre de clase de siempre: los widgets que ya
/// están puestos en el escritorio siguen funcionando.
const String receptorWidgetNori =
    'com.norday.habitos.widget.NoriWidgetReceiver';

/// El 2×1 («Nori pequeño»).
const String receptorWidgetNoriPequeno =
    'com.norday.habitos.widget.NoriWidgetPequenoReceiver';

/// El 4×2 («Nori y tus hábitos»).
const String receptorWidgetNoriAncho =
    'com.norday.habitos.widget.NoriWidgetAnchoReceiver';

/// Si se ofrece el 4×2. **Apagado para la 2.0** (Quim, 12-dic): su receptor
/// lleva `android:enabled="false"` en el `AndroidManifest.xml`. Para volver a
/// ofrecerlo, las dos cosas a la vez.
const bool widgetGrandeDisponible = false;

/// Los que se ofrecen, en el orden en que se repintan. `anclar` usa el primero.
const List<String> receptoresWidgetNori = [
  receptorWidgetNori,
  receptorWidgetNoriPequeno,
  if (widgetGrandeDisponible) receptorWidgetNoriAncho,
];

/// Arranca el servicio que escribe los datos del widget de Nori. Se llama en
/// `main()`, después de [registrarTextosHabits], antes de `runApp`.
void iniciarWidgetHabits() {
  WidgetNori.iniciar(
    nombresAndroid: receptoresWidgetNori,
    receptoresPorTamano: {
      TamanoWidgetNori.mediano: receptorWidgetNori,
      TamanoWidgetNori.pequeno: receptorWidgetNoriPequeno,
      if (widgetGrandeDisponible)
        TamanoWidgetNori.grande: receptorWidgetNoriAncho,
    },
  );
}
