import 'package:norday_flutter_core/norday_flutter_core.dart';

import 'app_localizations.dart';

/// Le da al core los textos que dependen de qué app es: el nombre, la
/// explicación de la actualización obligatoria y lo que se pierde al borrar
/// la cuenta. El lema del login es el del core (`loginTagline`), desde el
/// 1-ene-2027 (D-170).
///
/// Desde el core 0.55.0 sus claves `appTitulo`, `actualizacionTexto` y
/// `perfilEliminarCuerpo` son neutras («Norday» y frases sin dominio): los
/// textos que hablan de hábitos son los de aquí.
///
/// Se llama en `main()`, antes de `runApp`, igual que se fija
/// `ApiServiceCore.appId`.
void registrarTextosHabits() {
  TextosApp.registrar(
    nombre: (c) => AppLocalizations.of(c)!.appNombre,
    actualizacionObligatoria: (c) =>
        AppLocalizations.of(c)!.actualizacionObligatoriaTexto,
    eliminarCuenta: (c) => AppLocalizations.of(c)!.eliminarCuentaCuerpo,
    widgetGrande: (c) => AppLocalizations.of(c)!.widgetGrandeLinea,
  );
}
