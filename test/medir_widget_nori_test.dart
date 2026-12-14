import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/services/analytics_service.dart';
import 'package:habitos_app_mobile/services/medir_widget_nori.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Qué se mide del widget de Nori (T-009h), con los seams y sin plataforma.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final enviarOriginal = AnalyticsHabitos.enviarEvento;

  late List<({String nombre, Map<String, Object> parametros})> eventos;
  late List<({String nombre, String valor})> propiedades;
  late StreamController<Uri?> toques;
  late bool tiene;
  Uri? lanzada;

  Future<void> asentar() => Future<void>.delayed(Duration.zero);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await MedirWidgetNori.reiniciarParaTest();
    eventos = [];
    propiedades = [];
    tiene = false;
    lanzada = null;
    toques = StreamController<Uri?>.broadcast();
    AnalyticsHabitos.enviarEvento = (nombre, parametros) async {
      eventos.add((nombre: nombre, parametros: parametros));
    };
    MedirWidgetNori.tieneWidget = () async => tiene;
    MedirWidgetNori.lanzadaDesdeWidget = () async => lanzada;
    MedirWidgetNori.toquesWidget = () => toques.stream;
    MedirWidgetNori.propiedad = (nombre, valor) async {
      propiedades.add((nombre: nombre, valor: valor));
    };
  });

  tearDown(() async {
    await MedirWidgetNori.reiniciarParaTest();
    await toques.close();
    AnalyticsHabitos.enviarEvento = enviarOriginal;
  });

  List<Map<String, Object>> de(String nombre) => [
    for (final e in eventos)
      if (e.nombre == nombre) e.parametros,
  ];

  group('abre la app', () {
    test('arranque en frío desde el widget: uno, con arranque frio', () async {
      lanzada = Uri();
      await MedirWidgetNori.alArrancar();
      expect(de('widget_abre_app'), [
        {'arranque': 'frio'},
      ]);
    });

    test('arranque normal: ninguno', () async {
      await MedirWidgetNori.alArrancar();
      expect(de('widget_abre_app'), isEmpty);
    });

    test('un toque con la app abierta: uno, caliente; dos, dos', () async {
      await MedirWidgetNori.alArrancar();
      toques.add(Uri());
      await asentar();
      expect(de('widget_abre_app'), [
        {'arranque': 'caliente'},
      ]);
      toques.add(Uri());
      await asentar();
      expect(de('widget_abre_app'), hasLength(2));
    });

    test('alArrancar dos veces: no se duplica nada', () async {
      lanzada = Uri();
      tiene = true;
      await MedirWidgetNori.alArrancar();
      await MedirWidgetNori.alArrancar();
      toques.add(Uri());
      await asentar();
      expect(de('widget_abre_app'), hasLength(2)); // frio + 1 caliente
      expect(de('widget_anadido'), hasLength(1));
    });
  });

  group('comprobar', () {
    test(
      'de no tenerlo a tenerlo: un widget_anadido y tiene_widget si',
      () async {
        await MedirWidgetNori.comprobar();
        expect(de('widget_anadido'), isEmpty);
        tiene = true;
        await MedirWidgetNori.comprobar();
        expect(de('widget_anadido'), hasLength(1));
        expect(propiedades.last, (nombre: 'tiene_widget', valor: 'si'));
      },
    );

    test('widget_anadido lleva los tamaños puestos, ordenados', () async {
      MedirWidgetNori.tamanosPuestos = () async => {
        TamanoWidgetNori.mediano,
        TamanoWidgetNori.grande,
      };
      tiene = true;
      await MedirWidgetNori.comprobar();
      expect(de('widget_anadido'), [
        {'tamanos': 'grande,mediano'},
      ]);
    });

    test(
      'si no se pueden saber los tamaños, widget_anadido va sin ellos',
      () async {
        MedirWidgetNori.tamanosPuestos = () async => throw StateError('x');
        tiene = true;
        await MedirWidgetNori.comprobar();
        expect(de('widget_anadido').single, isEmpty);
      },
    );

    test('tenerlo dos veces seguidas: uno solo', () async {
      tiene = true;
      await MedirWidgetNori.comprobar();
      await MedirWidgetNori.comprobar();
      expect(de('widget_anadido'), hasLength(1));
    });

    test('lo quita y lo vuelve a poner: otro más', () async {
      tiene = true;
      await MedirWidgetNori.comprobar();
      tiene = false;
      await MedirWidgetNori.comprobar();
      tiene = true;
      await MedirWidgetNori.comprobar();
      expect(de('widget_anadido'), hasLength(2));
    });

    test('sin marca y con widget: uno', () async {
      tiene = true;
      await MedirWidgetNori.comprobar();
      expect(de('widget_anadido'), hasLength(1));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(MedirWidgetNori.claveTenia), isTrue);
    });

    test('sin widget: ninguno y tiene_widget no', () async {
      await MedirWidgetNori.comprobar();
      expect(de('widget_anadido'), isEmpty);
      expect(propiedades, [(nombre: 'tiene_widget', valor: 'no')]);
    });

    test('no manda datos de hábitos', () async {
      tiene = true;
      lanzada = Uri();
      await MedirWidgetNori.alArrancar();
      expect(de('widget_anadido').single, isEmpty);
      expect(de('widget_abre_app').single.keys, ['arranque']);
    });

    test('si tieneWidget lanza, no lanza', () async {
      MedirWidgetNori.tieneWidget = () async => throw StateError('x');
      await MedirWidgetNori.comprobar();
      expect(eventos, isEmpty);
    });

    test('si las preferencias lanzan, no lanza', () async {
      tiene = true;
      MedirWidgetNori.preferencias = () async => throw StateError('x');
      await MedirWidgetNori.comprobar();
      expect(de('widget_anadido'), isEmpty);
    });

    test('si la propiedad lanza, sigue y mide', () async {
      tiene = true;
      MedirWidgetNori.propiedad = (_, _) async => throw StateError('x');
      await MedirWidgetNori.comprobar();
      expect(de('widget_anadido'), hasLength(1));
    });

    test('si el arranque en frío lanza, no lanza', () async {
      MedirWidgetNori.lanzadaDesdeWidget = () async => throw StateError('x');
      await MedirWidgetNori.alArrancar();
      expect(de('widget_abre_app'), isEmpty);
    });
  });
}
