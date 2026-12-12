import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
// home_widget llega por el core (transitiva); ver medir_widget_nori.dart.
// ignore: depend_on_referenced_packages
import 'package:home_widget/home_widget.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

import 'api_service_habitos.dart';
import 'widget_habits.dart';

/// Marcar un hábito de un toque desde el widget 4×2 (H44, T-250).
///
/// T-249 manda, al tocar una fila `tocable`, `nordayhabitos://marcar?id=<id>` a
/// [marcarDesdeWidget] (`HomeWidgetBackgroundIntent`). Aquí no hay pantalla: ni
/// sonido, ni celebración, ni Analytics. Las monedas y los logros los da el
/// servidor igual.

/// La clave con la hora (ISO, local) del último toque que no se pudo marcar.
/// El 4×2 la lee (Kotlin) y, si es de hace menos de 2 minutos, avisa.
const String claveAvisoWidget = 'nori_aviso_widget';

/// Lo que se necesita del almacén del widget. En producción, `HomeWidget`.
abstract class AlmacenWidget {
  Future<Object?> leer(String clave);
  Future<void> guardar(String clave, Object? valor);
  Future<void> repintar();
}

class _AlmacenReal implements AlmacenWidget {
  @override
  Future<Object?> leer(String clave) => HomeWidget.getWidgetData<Object>(clave);

  @override
  Future<void> guardar(String clave, Object? valor) async {
    await HomeWidget.saveWidgetData<Object>(clave, valor);
  }

  @override
  Future<void> repintar() async {
    for (final receptor in receptoresWidgetNori) {
      await HomeWidget.updateWidget(qualifiedAndroidName: receptor);
    }
  }
}

/// Completa el hábito en el servidor (uno de veces: sin minutos ni clave).
@visibleForTesting
Future<void> Function(int id) completarEnServidor = (id) async {
  await ApiServiceHabitos.completarHabito(id);
};

/// El almacén del widget.
@visibleForTesting
AlmacenWidget almacenWidget = _AlmacenReal();

/// El token de sesión; null sin sesión.
@visibleForTesting
Future<String?> Function() leerToken = ApiServiceCore.getToken;

/// La hora de ahora.
@visibleForTesting
DateTime Function() ahoraWidget = DateTime.now;

/// Vuelve todo a lo de fábrica (para los tests).
@visibleForTesting
void restablecerMarcarDesdeWidget() {
  completarEnServidor = (id) async {
    await ApiServiceHabitos.completarHabito(id);
  };
  almacenWidget = _AlmacenReal();
  leerToken = ApiServiceCore.getToken;
  ahoraWidget = DateTime.now;
  _enVuelo.clear();
}

final Set<int> _enVuelo = <int>{};

String _fecha(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Registra [marcarDesdeWidget] en `home_widget` (solo Android). Sin esperar:
/// si falla, se anota y la app arranca igual.
void registrarMarcarDesdeWidget() {
  if (defaultTargetPlatform != TargetPlatform.android) return;
  unawaited(
    HomeWidget.registerInteractivityCallback(marcarDesdeWidget).catchError((
      Object e,
    ) {
      debugPrint('registrarMarcarDesdeWidget: $e');
      return false;
    }),
  );
}

/// El callback de segundo plano de `home_widget`. Corre en su propio isolate,
/// sin pasar por `main()`: por eso fija el dominio antes de llamar al backend.
/// Nunca lanza.
@pragma('vm:entry-point')
Future<void> marcarDesdeWidget(Uri? uri) async {
  if (uri?.host != 'marcar') return;
  final id = int.tryParse(uri!.queryParameters['id'] ?? '');
  if (id == null) return;
  // Un segundo toque al mismo hábito con el primero en vuelo no hace nada.
  if (!_enVuelo.add(id)) return;
  try {
    if (ApiServiceCore.appId.isEmpty) ApiServiceCore.appId = 'habitos';
    await _marcar(id);
  } catch (e) {
    debugPrint('marcarDesdeWidget: $e');
  } finally {
    _enVuelo.remove(id);
  }
}

Future<void> _marcar(int id) async {
  final almacen = almacenWidget;
  final crudo = await almacen.leer('nori_habitos_hoy');
  final fecha = await almacen.leer('nori_progreso_fecha');
  final lista = _leerLista(crudo);
  final fila = lista == null ? null : _buscar(lista, id);
  if (lista == null ||
      fila == null ||
      fecha != _fecha(ahoraWidget()) ||
      fila['t'] != true) {
    await almacen.repintar();
    return;
  }

  // Al momento: el widget lo enseña hecho antes de que conteste el servidor.
  final quedaHecho = _marcarFila(fila);
  await _guardarLista(lista);
  if (quedaHecho) await _sumarHechos(1);
  await almacen.repintar();

  final token = await leerToken();
  if (token == null) {
    await _deshacer(id, quedaHecho);
    return;
  }
  try {
    await completarEnServidor(id);
  } catch (e) {
    debugPrint('marcarDesdeWidget: el servidor no lo marcó ($e)');
    await _deshacer(id, quedaHecho);
    await almacen.guardar(claveAvisoWidget, ahoraWidget().toIso8601String());
    await almacen.repintar();
  }
}

/// Aplica el toque a la fila. `true` si el hábito queda hecho.
bool _marcarFila(Map<String, dynamic> fila) {
  final c = fila['c'];
  final m = fila['m'];
  if (c is int && m is int) {
    fila['c'] = c + 1;
    if (c + 1 < m) return false;
  }
  fila['h'] = true;
  fila['t'] = false;
  return true;
}

/// Lo contrario de [_marcarFila], sobre lo que haya ahora en el almacén (otro
/// toque a otro hábito puede haberlo cambiado entretanto).
Future<void> _deshacer(int id, bool habiaQuedadoHecho) async {
  final lista = _leerLista(await almacenWidget.leer('nori_habitos_hoy'));
  final fila = lista == null ? null : _buscar(lista, id);
  if (lista != null && fila != null) {
    final c = fila['c'];
    if (c is int && fila['m'] is int && c > 0) fila['c'] = c - 1;
    if (habiaQuedadoHecho) {
      fila['h'] = false;
      fila['t'] = true;
    }
    await _guardarLista(lista);
  }
  if (habiaQuedadoHecho) await _sumarHechos(-1);
  await almacenWidget.repintar();
}

Future<void> _sumarHechos(int delta) async {
  final almacen = almacenWidget;
  final hechos = await almacen.leer('nori_hechos');
  final total = await almacen.leer('nori_total');
  if (hechos is! int) return;
  final nuevos = (hechos + delta).clamp(0, 1 << 30);
  await almacen.guardar('nori_hechos', nuevos);
  if (total is int && total > 0) {
    await almacen.guardar('nori_avance', nuevos / total);
  }
}

Future<void> _guardarLista(List<dynamic> lista) =>
    almacenWidget.guardar('nori_habitos_hoy', jsonEncode(lista));

List<dynamic>? _leerLista(Object? crudo) {
  if (crudo is! String) return null;
  try {
    final j = jsonDecode(crudo);
    return j is List ? j : null;
  } catch (_) {
    return null;
  }
}

Map<String, dynamic>? _buscar(List<dynamic> lista, int id) {
  for (final e in lista) {
    if (e is Map<String, dynamic> && e['i'] == id) return e;
  }
  return null;
}
