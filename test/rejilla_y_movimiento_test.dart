import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Orden de espacios y de movimiento (T-195b, D-107): todo espacio sale de la
/// rejilla de 4 y toda duración de transición, de `AppMovimiento`.
void main() {
  const ficheros = [
    'lib/screens/dashboard_screen.dart',
    'lib/screens/habito_detalle_screen.dart',
    'lib/screens/habito_screen.dart',
    'lib/widgets/estados_hoy.dart',
    'lib/screens/habitos_screen.dart',
  ];

  // Lista blanca: el dibujo de un gráfico, no un espacio de maqueta.
  const permitidos = {'1.5'};

  final numero = RegExp(r'(?<![\w.])\d+(?:\.\d+)?(?![\w.])');
  final espacio = RegExp(
    r'SizedBox\(\s*(?:height|width):\s*([^,)]*)[,)]'
    r'|EdgeInsets\.\w+\(([^;]*?)\)(?=\s*[,;)])',
    dotAll: true,
  );

  test('en los cinco ficheros no queda ningún espacio fuera de la rejilla', () {
    final malos = <String>[];
    for (final f in ficheros) {
      final texto = File(f).readAsStringSync();
      for (final m in espacio.allMatches(texto)) {
        // Sin la condición «i < 6» (el último día no lleva hueco) ni el «2 *»
        // de la franja de Nori: no son espacios.
        final cuerpo = (m.group(1) ?? m.group(2) ?? '').replaceAll(
          RegExp(r'i < 6|\b2 \*'),
          '',
        );
        for (final n in numero.allMatches(cuerpo)) {
          final v = n.group(0)!;
          if (permitidos.contains(v)) continue;
          if ((double.parse(v) % 4) != 0) malos.add('$f: ${m.group(0)}');
        }
      }
    }
    expect(malos, isEmpty);
  });

  test('ninguna duración de 200, 250 o 280 ms suelta en lib/', () {
    // Lista blanca: nada hoy; los 400 ms de las filas, el ciclo de 2400 ms de
    // ChevronDetalle y los 50 ms de postal_nori no entran en este patrón.
    final suelta = RegExp(r'Duration\(\s*milliseconds:\s*(200|250|280)\s*\)');
    final malos = <String>[];
    for (final e in Directory('lib').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      if (suelta.hasMatch(e.readAsStringSync())) malos.add(e.path);
    }
    expect(malos, isEmpty);
  });
}
