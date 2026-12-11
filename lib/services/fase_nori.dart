import 'package:flutter/foundation.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// La fase real de Nori antes de enseñar una tarjeta de novedad.
///
/// El dibujo por defecto de `TarjetaNovedad` lee `faseMascotaNotifier`, que al
/// abrir la app suele estar a `null` (lo llenan la mini Nori y la pantalla de
/// Nori, que cargan después). Aquí se llena antes de abrir la tarjeta.
abstract final class FaseNori {
  /// Seam de test. En producción, el core.
  @visibleForTesting
  static Future<Map<String, dynamic>> Function(int) leerMascota =
      ApiServiceCore.getMascota;

  @visibleForTesting
  static void reiniciarParaTest() {
    leerMascota = ApiServiceCore.getMascota;
  }

  /// Si aún no se sabe la fase, la lee de la mascota y la deja en
  /// [faseMascotaNotifier]. Nunca lanza: si falla, la tarjeta sale con la fase
  /// por defecto.
  static Future<void> asegurar(int usuarioId) async {
    if (faseMascotaNotifier.value != null || usuarioId <= 0) return;
    try {
      final fase = (await leerMascota(usuarioId))['fase'];
      if (fase is String) faseMascotaNotifier.value = fase;
    } catch (_) {
      // Sin la fase, la tarjeta sale con su dibujo por defecto.
    }
  }
}
