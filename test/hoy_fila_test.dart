import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:habitos_app_mobile/widgets/chevron_detalle.dart';
import 'package:habitos_app_mobile/widgets/identidad_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La fila de Hoy (T-193a, D-107): relleno de 16 × 12, sin «Ver detalle»,
/// chevron en la línea del nombre, mapa y ritmo en la misma línea, antetítulos
/// en mayúsculas por estilo y esqueleto con la forma real de Hoy.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  final usuarioOriginal = DashboardScreen.cargarUsuario;
  final hoyOriginal = DashboardScreen.cargarHoy;

  Map<String, dynamic> fila(int id, {bool semanal = false}) => {
    'habito': {
      'habitoId': id,
      'nombre': 'Hábito $id',
      'frecuencia': semanal ? 'SEMANAL' : 'DIARIO',
      'meta': semanal ? 3 : 1,
      'activo': true,
    },
    'completados': 0,
    'meta': semanal ? 3 : 1,
    'hecho': false,
    'completadoEnFecha': false,
    'ritmoNivel': 2,
    'fechasCompletadas': <String>[],
  };

  Map<String, dynamic> hoy() => {
    'fecha': '2026-11-15',
    'hoy': '2026-11-15',
    'dias': [
      for (var d = 9; d <= 15; d++)
        {'fecha': '2026-11-${d.toString().padLeft(2, '0')}', 'avance': 0.0},
    ],
    'avance': 0.0,
    'ritmoNivel': null,
    'delDia': {
      'hechos': 0,
      'total': 1,
      'habitos': [fila(1)],
    },
    'deLaSemana': {
      'hechos': 0,
      'total': 1,
      'habitos': [fila(2, semanal: true)],
    },
    'logrosOtorgados': <String>[],
  };

  setUpAll(() async {
    await initializeDateFormatting();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'detalle_habito_descubierto': true,
    });
    DashboardScreen.cargarUsuario = () async => {'usuarioId': 7};
    DashboardScreen.cargarHoy = (int usuarioId, {String? fecha}) async => hoy();
  });

  tearDown(() {
    DashboardScreen.cargarUsuario = usuarioOriginal;
    DashboardScreen.cargarHoy = hoyOriginal;
    marcarDiaCerrado(false);
    limpiarProgresoDia();
    aplicarIdentidadEquipada(identidadInicial.codigo);
  });

  Future<void> montarHoy(
    WidgetTester tester, {
    double ancho = 360,
    double escala = 1,
    bool esperarNori = true,
  }) async {
    tester.view.physicalSize = Size(ancho * 3, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        locale: const Locale('es'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...NordayCoreLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(escala)),
          child: child!,
        ),
        home: const Scaffold(body: DashboardScreen()),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    if (!esperarNori) return;
    // La mini Nori lee la mascota por red real y falla; se le da tiempo.
    for (
      var i = 0;
      i < 20 && find.byType(MiniMascota).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  // El vagabundeo de Nori deja un `Future.delayed` sin cancelar: se desmonta
  // Hoy dentro del test y se deja pasar más que su espera máxima.
  Future<void> desmontar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  }

  Finder tarjetaHabito1() => find
      .ancestor(
        of: find.text('Hábito 1'),
        matching: find.byType(TarjetaIdentidad),
      )
      .first;

  testWidgets('la fila: relleno 16 × 12, sin «Ver detalle» y el chevron en la '
      'línea del nombre', (tester) async {
    await montarHoy(tester);
    final tarjeta = tarjetaHabito1();
    final relleno =
        (tester.widget<TarjetaIdentidad>(tarjeta).child as Padding).padding;
    final hayVerDetalle =
        find.text('Ver detalle').evaluate().isNotEmpty ||
        find.textContaining('Ver det').evaluate().isNotEmpty;
    final chevron = tester.getCenter(
      find.descendant(of: tarjeta, matching: find.byType(ChevronDetalle)),
    );
    final nombre = tester.getCenter(
      find.descendant(of: tarjeta, matching: find.text('Hábito 1')),
    );
    await desmontar(tester);

    expect(relleno, const EdgeInsets.symmetric(horizontal: 16, vertical: 12));
    expect(hayVerDetalle, isFalse);
    expect((chevron.dy - nombre.dy).abs(), lessThanOrEqualTo(2));
  });

  testWidgets('el mapa de la semana y el ritmo van en la misma línea', (
    tester,
  ) async {
    await montarHoy(tester);
    final tarjeta = tarjetaHabito1();
    final ritmo = tester.getCenter(
      find.descendant(of: tarjeta, matching: find.byType(IndicadorNivel)),
    );
    final celda = tester.getCenter(
      find
          .descendant(
            of: find.descendant(of: tarjeta, matching: find.byType(Wrap)),
            matching: find.byWidgetPredicate(
              (w) => w is SizedBox && w.width == 16 && w.height == 16,
            ),
          )
          .first,
    );
    await desmontar(tester);
    expect((ritmo.dy - celda.dy).abs(), lessThanOrEqualTo(2));
  });

  testWidgets('a 320 con letra 1,5 en Dulce, la fila no desborda', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_DULCE');
    await montarHoy(tester, ancho: 320, escala: 1.5);
    final excepcion = tester.takeException();
    await desmontar(tester);
    expect(excepcion, isNull);
  });

  test('los títulos de sección van en texto normal en los tres .arb', () {
    for (final idioma in ['es', 'en', 'pt']) {
      final arb =
          jsonDecode(File('lib/l10n/app_$idioma.arb').readAsStringSync())
              as Map<String, dynamic>;
      for (final clave in [
        'dashSeccionHoy',
        'dashCompletados',
        'dashFlexiblesTitulo',
      ]) {
        final valor = arb[clave] as String;
        expect(
          valor,
          isNot(valor.toUpperCase()),
          reason: '$idioma/$clave va en mayúsculas en el .arb',
        );
      }
    }
  });

  testWidgets('el antetítulo se ve en mayúsculas y se lee en texto normal', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await montarHoy(tester);
    final hoyMayus = find.descendant(
      of: find.byWidgetPredicate((w) => w is Antetitulo && w.texto == 'Hoy'),
      matching: find.text('HOY'),
    );
    final visible = hoyMayus.evaluate().length;
    final etiqueta = visible == 1 ? tester.getSemantics(hoyMayus).label : '';
    await desmontar(tester);
    semantica.dispose();
    expect(visible, 1);
    // El nodo suma el contador («0 de 1»): lo que importa es que empieza por
    // el texto normal, no por las mayúsculas.
    expect(etiqueta, startsWith('Hoy'));
    expect(etiqueta, isNot(contains('HOY')));
  });

  test('Profundidad: el aro del check pendiente es el neutro, no ámbar', () {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    final t = temaEquipadoNotifier.value;
    expect(t.aroCheck, t.aroVacio);
  });

  testWidgets(
    'el esqueleto tiene la forma de Hoy y su fila mide lo que la real',
    (tester) async {
      final carga = Completer<Map<String, dynamic>>();
      DashboardScreen.cargarHoy = (int usuarioId, {String? fecha}) =>
          carga.future;
      await montarHoy(tester, esperarNori: false);

      Finder cajas(double ancho, double alto) => find.byWidgetPredicate(
        (w) => w is SkeletonBox && w.width == ancho && w.height == alto,
      );
      final aros = cajas(64, 64).evaluate().length;
      final celdas = cajas(32, 32).evaluate().length;
      final filaEsqueleto = find
          .byWidgetPredicate((w) => w.runtimeType.toString() == '_FilaSkeleton')
          .first;
      final altoEsqueleto = tester.getSize(filaEsqueleto).height;

      carga.complete(hoy());
      await montarHoyEsperar(tester);
      final altoReal = tester.getSize(tarjetaHabito1()).height;
      await desmontar(tester);

      expect(aros, 0);
      expect(celdas, 7);
      expect((altoEsqueleto - altoReal).abs(), lessThanOrEqualTo(8));
    },
  );
}

/// Deja pasar el tiempo tras completar la carga y que aparezca Nori.
Future<void> montarHoyEsperar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  for (var i = 0; i < 20 && find.byType(MiniMascota).evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}
