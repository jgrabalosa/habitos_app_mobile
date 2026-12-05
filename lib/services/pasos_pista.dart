import '../l10n/app_localizations.dart';
import 'anclas_recorrido.dart';
import 'recorrido_onboarding.dart';

/// Los tres pasos de la pista del alta, sin cambiar de pestaña: el círculo del
/// primer hábito, la pestaña de Nori y el botón del Menú. Los tres son de
/// explicación (con botón): el hueco no deja pasar los toques.
///
/// Sin hábitos ([hayHabitos] en `false`), el primer paso señala la pestaña
/// Hábitos en vez del círculo.
List<PasoRecorrido> pasosPista(AppLocalizations l, {bool hayHabitos = true}) =>
    [
      if (hayHabitos)
        PasoRecorrido(
          ancla: AnclasRecorrido.checkHabito,
          titulo: l.pistaCheckTitulo,
          cuerpo: l.pistaCheckCuerpo,
          textoBoton: l.recSiguiente,
        )
      else
        PasoRecorrido(
          ancla: AnclasRecorrido.pestanaHabitos,
          titulo: l.pistaCrearTitulo,
          cuerpo: l.pistaCrearCuerpo,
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
