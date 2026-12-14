import 'dart:async';

// home_widget llega por el core (transitiva). Añadirla a pubspec.yaml
// cambiaría el pubspec y el lock; el brief pide no tocarlos.
// ignore: depend_on_referenced_packages
import 'package:home_widget/home_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics_service.dart';

/// Qué se mide del widget de Nori (T-009h): si se añade, si abre la app y
/// quién lo tiene. Nunca lanza: medir no puede romper la app. Sin datos de
/// hábitos en eventos ni propiedad.
class MedirWidgetNori {
  MedirWidgetNori._();

  /// Marca: la última vez que se comprobó, el widget estaba añadido.
  static const String claveTenia = 'widget_nori_tenia';

  @visibleForTesting
  static Future<bool> Function() tieneWidget = WidgetNori.tieneWidget;

  @visibleForTesting
  static Future<Set<TamanoWidgetNori>> Function() tamanosPuestos =
      WidgetNori.tamanosPuestos;

  @visibleForTesting
  static Future<Uri?> Function() lanzadaDesdeWidget =
      HomeWidget.initiallyLaunchedFromHomeWidget;

  @visibleForTesting
  static Stream<Uri?> Function() toquesWidget = () => HomeWidget.widgetClicked;

  @visibleForTesting
  static Future<SharedPreferences> Function() preferencias =
      SharedPreferences.getInstance;

  @visibleForTesting
  static Future<void> Function(String nombre, String valor) propiedad =
      (nombre, valor) =>
          AnalyticsCore.analytics.setUserProperty(name: nombre, value: valor);

  static bool _arrancado = false;
  static StreamSubscription<Uri?>? _suscripcion;

  @visibleForTesting
  static Future<void> reiniciarParaTest() async {
    await _suscripcion?.cancel();
    _suscripcion = null;
    _arrancado = false;
    tieneWidget = WidgetNori.tieneWidget;
    tamanosPuestos = WidgetNori.tamanosPuestos;
    lanzadaDesdeWidget = HomeWidget.initiallyLaunchedFromHomeWidget;
    toquesWidget = () => HomeWidget.widgetClicked;
    preferencias = SharedPreferences.getInstance;
    propiedad = (nombre, valor) =>
        AnalyticsCore.analytics.setUserProperty(name: nombre, value: valor);
  }

  /// Una vez por proceso: abre-app en frío y en caliente, y primera
  /// comprobación.
  static Future<void> alArrancar() async {
    if (_arrancado) return;
    _arrancado = true;
    try {
      if (await lanzadaDesdeWidget() != null) {
        await AnalyticsHabitos.widgetAbreApp('frio');
      }
    } catch (e) {
      debugPrint('MedirWidgetNori: arranque en frío: $e');
    }
    try {
      _suscripcion = toquesWidget().listen(
        (_) => AnalyticsHabitos.widgetAbreApp('caliente'),
        onError: (Object e) => debugPrint('MedirWidgetNori: toque: $e'),
      );
    } catch (e) {
      debugPrint('MedirWidgetNori: suscripción: $e');
    }
    await comprobar();
  }

  /// Los tamaños puestos, ordenados por nombre y unidos por comas. Si no se
  /// puede saber, vacío.
  static Future<String> _tamanos() async {
    try {
      final nombres = [for (final t in await tamanosPuestos()) t.name]..sort();
      return nombres.join(',');
    } catch (e) {
      debugPrint('MedirWidgetNori: tamaños: $e');
      return '';
    }
  }

  /// Pone `tiene_widget` y, si ha pasado de no tenerlo a tenerlo, manda
  /// `widget_anadido`.
  static Future<void> comprobar() async {
    try {
      final tiene = await tieneWidget();
      try {
        await propiedad('tiene_widget', tiene ? 'si' : 'no');
      } catch (e) {
        debugPrint('MedirWidgetNori: propiedad: $e');
      }
      final prefs = await preferencias();
      final tenia = prefs.getBool(claveTenia) == true;
      if (tiene && !tenia) {
        await AnalyticsHabitos.widgetAnadido(tamanos: await _tamanos());
      }
      await prefs.setBool(claveTenia, tiene);
    } catch (e) {
      debugPrint('MedirWidgetNori: comprobar: $e');
    }
  }
}
