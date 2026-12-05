import 'package:flutter/widgets.dart';

/// Las anclas del recorrido guiado, en un solo sitio.
///
/// Son tres, una por paso de la pista del alta: el check del hábito (en la
/// lista de Hoy), la pestaña de Nori y el botón del Menú (ambos en la barra
/// inferior del shell). Es estado global a conciencia: cada ancla vive en su
/// pantalla y la pista la busca desde el shell.
///
/// REGLA: la pantalla se engancha el ancla SÓLO mientras el recorrido está
/// activo (`RecorridoOnboarding.instancia.activo`). Una GlobalKey no puede
/// estar en dos widgets a la vez.
class AnclasRecorrido {
  AnclasRecorrido._();

  static final GlobalKey checkHabito = GlobalKey(
    debugLabel: 'recorrido: check del hábito',
  );

  static final GlobalKey pestanaNori = GlobalKey(
    debugLabel: 'recorrido: pestaña de Nori',
  );

  /// La pestaña Hábitos: el paso 1 de la pista cuando aún no hay hábitos.
  static final GlobalKey pestanaHabitos = GlobalKey(
    debugLabel: 'recorrido: pestaña Hábitos',
  );

  static final GlobalKey menu = GlobalKey(
    debugLabel: 'recorrido: botón del Menú',
  );
}
