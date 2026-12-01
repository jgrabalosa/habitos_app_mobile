import 'package:norday_flutter_core/norday_flutter_core.dart';

/// Nombre completo del receptor del widget de Nori (Kotlin, T-009a).
///
/// Va completo, con el paquete, porque el flavor `prueba` cambia el
/// `applicationId` (`com.norday.habitos.prueba`) pero las clases siguen en
/// `com.norday.habitos`: con el nombre corto, `home_widget` buscaría la clase
/// dentro del paquete del flavor y no la encontraría.
const String receptorWidgetNori =
    'com.norday.habitos.widget.NoriWidgetReceiver';

/// Arranca el servicio que escribe los datos del widget de Nori. Se llama en
/// `main()`, después de [registrarTextosHabits], antes de `runApp`.
void iniciarWidgetHabits() {
  WidgetNori.iniciar(nombreAndroid: receptorWidgetNori);
}
