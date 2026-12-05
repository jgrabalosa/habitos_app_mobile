import '../l10n/app_localizations.dart';
import 'anclas_recorrido.dart';
import 'recorrido_onboarding.dart';

/// Los tres pasos de la pista del alta, sin cambiar de pestaña: el círculo del
/// primer hábito, la pestaña de Nori y el botón del Menú. Los tres son de
/// explicación (con botón): el hueco no deja pasar los toques.
List<PasoRecorrido> pasosPista(AppLocalizations l) => [
  PasoRecorrido(
    ancla: AnclasRecorrido.checkHabito,
    titulo: l.pistaCheckTitulo,
    cuerpo: l.pistaCheckCuerpo,
    textoBoton: l.recSiguiente,
  ),
  PasoRecorrido(
    ancla: AnclasRecorrido.pestanaNori,
    titulo: l.pistaNoriTitulo,
    cuerpo: l.pistaNoriCuerpo,
    textoBoton: l.recSiguiente,
  ),
  PasoRecorrido(
    ancla: AnclasRecorrido.menu,
    titulo: l.pistaMenuTitulo,
    cuerpo: l.pistaMenuCuerpo,
    textoBoton: l.recListo,
  ),
];
