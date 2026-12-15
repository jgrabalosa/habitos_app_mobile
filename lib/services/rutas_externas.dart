import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Una ruta que llegó de fuera (un intent con datos) y que la app ignora.
/// Sale en Crashlytics como no fatal, agrupada por este tipo.
class RutaExternaIgnorada implements Exception {
  static const int maxCaracteres = 300;

  final String uri;

  RutaExternaIgnorada(String uri)
    : uri = uri.length > maxCaracteres ? uri.substring(0, maxCaracteres) : uri;

  @override
  String toString() => 'RutaExternaIgnorada: $uri';
}

/// Se come las rutas que Android manda con la app abierta: no navega a ningún
/// sitio y avisa por [alIgnorar]. Sin esto, `MaterialApp` intenta un
/// `pushNamed` de una ruta que no existe y lanza.
class RutasExternasIgnoradas with WidgetsBindingObserver {
  RutasExternasIgnoradas(this.alIgnorar);

  final void Function(Uri uri) alIgnorar;

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) {
    alIgnorar(routeInformation.uri);
    return SynchronousFuture<bool>(true);
  }
}

/// Apunta la ruta ignorada en Crashlytics como no fatal. Nunca lanza.
void apuntarRutaExterna(Uri uri) {
  unawaited(_apuntar(uri));
}

Future<void> _apuntar(Uri uri) async {
  try {
    await FirebaseCrashlytics.instance.recordError(
      RutaExternaIgnorada(uri.toString()),
      StackTrace.current,
      fatal: false,
    );
  } catch (e) {
    debugPrint('Crashlytics apuntarRutaExterna falló: $e');
  }
}

/// Registra el observer. Hay que llamarlo antes de `runApp`: el primer
/// observer registrado que devuelve true gana, y el de `MaterialApp` se
/// registra después.
void registrarRutasExternas({
  void Function(Uri uri) alIgnorar = apuntarRutaExterna,
}) {
  final binding = WidgetsBinding.instance;
  binding.addObserver(RutasExternasIgnoradas(alIgnorar));
  final ruta = binding.platformDispatcher.defaultRouteName;
  if (ruta != '/') {
    alIgnorar(Uri.parse(ruta));
  }
}
