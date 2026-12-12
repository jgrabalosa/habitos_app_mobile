import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/services/marcar_desde_widget.dart';

class _AlmacenFalso implements AlmacenWidget {
  final Map<String, Object?> datos = {};
  int repintados = 0;

  @override
  Future<Object?> leer(String clave) async => datos[clave];

  @override
  Future<void> guardar(String clave, Object? valor) async {
    datos[clave] = valor;
  }

  @override
  Future<void> repintar() async {
    repintados++;
  }

  List<Map<String, dynamic>> get habitos => [
    for (final e in jsonDecode(datos['nori_habitos_hoy'] as String) as List)
      e as Map<String, dynamic>,
  ];
}

Uri _uri(int id) => Uri.parse('nordayhabitos://marcar?id=$id');

void main() {
  late _AlmacenFalso almacen;
  late List<int> llamadas;
  final hoy = DateTime(2026, 12, 12, 16, 0);

  void sembrar(List<Map<String, dynamic>> habitos, {String? fecha}) {
    almacen.datos['nori_habitos_hoy'] = jsonEncode(habitos);
    almacen.datos['nori_progreso_fecha'] = fecha ?? '2026-12-12';
    almacen.datos['nori_hechos'] = 1;
    almacen.datos['nori_total'] = 4;
    almacen.datos['nori_avance'] = 0.25;
  }

  setUp(() {
    almacen = _AlmacenFalso();
    llamadas = [];
    almacenWidget = almacen;
    ahoraWidget = () => hoy;
    leerToken = () async => 'token';
    completarEnServidor = (id) async {
      llamadas.add(id);
    };
  });

  tearDown(restablecerMarcarDesdeWidget);

  test('un hábito normal queda hecho, suma uno y llama al servidor', () async {
    sembrar([
      {'n': 'Leer', 'h': false, 'i': 7, 't': true},
      {'n': 'Correr', 'h': true, 'i': 8, 't': false},
    ]);
    await marcarDesdeWidget(_uri(7));
    final leer = almacen.habitos.first;
    expect(leer['h'], isTrue);
    expect(leer['t'], isFalse);
    expect(almacen.datos['nori_hechos'], 2);
    expect(almacen.datos['nori_avance'], 0.5);
    expect(llamadas, [7]);
    expect(almacen.datos.containsKey('nori_aviso_widget'), isFalse);
    expect(almacen.repintados, greaterThan(0));
  });

  test('de veces 1/3 sube a 2 y sigue tocable; con 2/3 pasa a hecho', () async {
    sembrar([
      {'n': 'Agua', 'h': false, 'i': 3, 't': true, 'c': 1, 'm': 3},
    ]);
    await marcarDesdeWidget(_uri(3));
    expect(almacen.habitos.first['c'], 2);
    expect(almacen.habitos.first['t'], isTrue);
    expect(almacen.habitos.first['h'], isFalse);
    expect(almacen.datos['nori_hechos'], 1);

    await marcarDesdeWidget(_uri(3));
    expect(almacen.habitos.first['c'], 3);
    expect(almacen.habitos.first['t'], isFalse);
    expect(almacen.habitos.first['h'], isTrue);
    expect(almacen.datos['nori_hechos'], 2);
    expect(llamadas, [3, 3]);
  });

  test('si el servidor falla, todo vuelve y se guarda el aviso', () async {
    sembrar([
      {'n': 'Leer', 'h': false, 'i': 7, 't': true},
    ]);
    final antes = almacen.datos['nori_habitos_hoy'];
    completarEnServidor = (id) async => throw Exception('sin red');
    await marcarDesdeWidget(_uri(7));
    expect(almacen.habitos, jsonDecode(antes as String));
    expect(almacen.datos['nori_hechos'], 1);
    expect(almacen.datos['nori_avance'], 0.25);
    expect(almacen.datos['nori_aviso_widget'], hoy.toIso8601String());
  });

  test('si falla un de veces, c vuelve a como estaba', () async {
    sembrar([
      {'n': 'Agua', 'h': false, 'i': 3, 't': true, 'c': 2, 'm': 3},
    ]);
    completarEnServidor = (id) async => throw Exception('sin red');
    await marcarDesdeWidget(_uri(3));
    final fila = almacen.habitos.first;
    expect(fila['c'], 2);
    expect(fila['h'], isFalse);
    expect(fila['t'], isTrue);
    expect(almacen.datos['nori_hechos'], 1);
  });

  test('sin token no llama al servidor y deja todo como estaba', () async {
    sembrar([
      {'n': 'Leer', 'h': false, 'i': 7, 't': true},
    ]);
    leerToken = () async => null;
    await marcarDesdeWidget(_uri(7));
    expect(llamadas, isEmpty);
    expect(almacen.habitos.first['h'], isFalse);
    expect(almacen.datos['nori_hechos'], 1);
  });

  test('otro día, id ausente o t:false: no se llama al servidor', () async {
    sembrar([
      {'n': 'Leer', 'h': false, 'i': 7, 't': true},
    ], fecha: '2026-12-11');
    await marcarDesdeWidget(_uri(7));

    sembrar([
      {'n': 'Leer', 'h': false, 'i': 7, 't': true},
    ]);
    await marcarDesdeWidget(_uri(99));

    sembrar([
      {'n': 'Leer', 'h': true, 'i': 7, 't': false},
    ]);
    await marcarDesdeWidget(_uri(7));

    expect(llamadas, isEmpty);
    expect(almacen.datos['nori_hechos'], 1);
    expect(almacen.repintados, 3);
  });

  test('un uri que no es marcar o sin id numérico no hace nada', () async {
    sembrar([
      {'n': 'Leer', 'h': false, 'i': 7, 't': true},
    ]);
    await marcarDesdeWidget(null);
    await marcarDesdeWidget(Uri.parse('nordayhabitos://otra?id=7'));
    await marcarDesdeWidget(Uri.parse('nordayhabitos://marcar?id=x'));
    expect(llamadas, isEmpty);
    expect(almacen.repintados, 0);
  });

  test('dos toques al mismo id con el primero en vuelo: una llamada', () async {
    sembrar([
      {'n': 'Leer', 'h': false, 'i': 7, 't': true},
    ]);
    final soltar = Completer<void>();
    completarEnServidor = (id) {
      llamadas.add(id);
      return soltar.future;
    };
    final primero = marcarDesdeWidget(_uri(7));
    final segundo = marcarDesdeWidget(_uri(7));
    await segundo;
    soltar.complete();
    await primero;
    expect(llamadas, [7]);
    expect(almacen.datos['nori_hechos'], 2);
  });
}
