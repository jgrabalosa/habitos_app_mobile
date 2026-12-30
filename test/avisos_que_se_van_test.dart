import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Flutter deja fijo en pantalla un `SnackBar` con botón (`SnackBarAction`) si
/// no lleva `persist: false` (T-397). Ninguno de la app se queda.
void main() {
  test('todo aviso con botón lleva persist: false', () {
    var conBoton = 0;
    final fijos = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final trozos = f.readAsStringSync().split(RegExp(r'\bSnackBar\('));
      for (final trozo in trozos.skip(1)) {
        final corte = trozo.indexOf('SnackBarAction(');
        if (corte < 0) continue;
        conBoton++;
        // Antes del botón o después: dentro de este mismo aviso.
        if (!trozo.contains('persist: false')) fijos.add(f.path);
      }
    }
    expect(conBoton, greaterThan(0), reason: 'el filtro no encuentra nada');
    expect(fijos, isEmpty);
  });
}
