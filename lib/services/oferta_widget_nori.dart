import 'package:flutter/widgets.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dónde y cuándo Habits ofrece el widget de Nori (T-009g). La hoja, los
/// eventos y la comprobación de anclaje son del core (`HojaWidgetNori`,
/// `WidgetNori`); aquí solo se decide el momento.
///
/// Tres sitios:
///  - el Menú: siempre, porque es la persona quien lo pide;
///  - tras el primer cierre del día: una vez (`widget_ofrecido_cierre`), con
///    «Ahora no»; la hoja la decide `DashboardScreen`, que no pone otra en el
///    mismo cierre;
///  - la tarjeta «Así fue tu semana»: una vez (`widget_ofrecido_semana`), con
///    «Ahora no», como enlace discreto.
///
/// A quien ya tiene el widget (`WidgetNori.tieneWidget`) no se le ofrece en el
/// cierre ni en la semana; el Menú sí lo tiene siempre.
class OfertaWidgetNori {
  OfertaWidgetNori._();

  /// Marca: la hoja del cierre ya salió una vez en este móvil.
  static const String claveCierre = 'widget_ofrecido_cierre';

  /// Marca: el enlace de la semana ya se abrió una vez en este móvil.
  static const String claveSemana = 'widget_ofrecido_semana';

  /// Seams de test. En producción, el core y las preferencias.
  @visibleForTesting
  static Future<bool> Function() tieneWidget = WidgetNori.tieneWidget;

  @visibleForTesting
  static Future<ResultadoHojaWidget> Function(
    BuildContext context, {
    required String origen,
    bool conAhoraNo,
  })
  mostrarHoja = HojaWidgetNori.mostrar;

  @visibleForTesting
  static Future<SharedPreferences> Function() preferencias =
      SharedPreferences.getInstance;

  @visibleForTesting
  static void reiniciarParaTest() {
    tieneWidget = WidgetNori.tieneWidget;
    mostrarHoja = HojaWidgetNori.mostrar;
    preferencias = SharedPreferences.getInstance;
  }

  /// Entrada del Menú: abre la hoja siempre, sin «Ahora no».
  static Future<void> desdeMenu(BuildContext context) async {
    await mostrarHoja(context, origen: 'menu');
  }

  /// Tras el primer cierre del día. Devuelve si ha salido la hoja. Nunca
  /// lanza. La marca se guarda justo antes de abrirla, cuando ya se sabe que
  /// no hay widget y que el contexto sigue montado.
  static Future<bool> trasCierreDelDia(BuildContext context) async {
    try {
      if (await tieneWidget()) return false;
      final prefs = await preferencias();
      if (prefs.getBool(claveCierre) == true) return false;
      if (!context.mounted) return false;
      // La hoja se pide antes de esperar a la marca: así el contexto no cruza
      // un await. La marca va con ella, no después.
      final hoja = mostrarHoja(context, origen: 'cierre_dia', conAhoraNo: true);
      await prefs.setBool(claveCierre, true);
      await hoja;
      return true;
    } catch (_) {
      // Un aviso suave: si algo falla, no se insiste.
      return false;
    }
  }

  /// Si el enlace de la tarjeta de la semana debe enseñarse: no hay widget y
  /// nunca se abrió. Nunca lanza.
  static Future<bool> debeEnlazarseEnSemana() async {
    try {
      if (await tieneWidget()) return false;
      final prefs = await preferencias();
      return prefs.getBool(claveSemana) != true;
    } catch (_) {
      return false;
    }
  }

  /// El enlace de la tarjeta de la semana: marca y abre la hoja con «Ahora no».
  static Future<void> desdeSemana(BuildContext context) async {
    if (!context.mounted) return;
    final hoja = mostrarHoja(context, origen: 'semana', conAhoraNo: true);
    try {
      final prefs = await preferencias();
      await prefs.setBool(claveSemana, true);
    } catch (_) {
      // Sin marca, como mucho el enlace sale otra vez la semana que viene.
    }
    await hoja;
  }
}
