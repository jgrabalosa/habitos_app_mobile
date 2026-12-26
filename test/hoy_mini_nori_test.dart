import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:habitos_app_mobile/widgets/identidad_ui.dart';
import 'package:habitos_app_mobile/widgets/tira_semana.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Nori en Hoy (D-158): en la fila del título de la primera sección. No tapa
/// nada, sube con la lista y al tocarla se va a su pestaña.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  final usuarioOriginal = DashboardScreen.cargarUsuario;
  final hoyOriginal = DashboardScreen.cargarHoy;

  Map<String, dynamic> fila(int id) => {
    'habito': {
      'habitoId': id,
      'nombre': 'Hábito $id',
      'frecuencia': 'DIARIO',
      'meta': 1,
      'activo': true,
    },
    'completados': 0,
    'meta': 1,
    'hecho': false,
    'completadoEnFecha': false,
    'ritmoNivel': 2,
    'fechasCompletadas': <String>[],
  };

  var deHoy = 4;
  var deLaSemana = 0;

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
      'total': deHoy,
      'habitos': [for (var id = 1; id <= deHoy; id++) fila(id)],
    },
    'deLaSemana': {
      'hechos': 0,
      'total': deLaSemana,
      'habitos': [for (var id = 21; id <= 20 + deLaSemana; id++) fila(id)],
    },
    'logrosOtorgados': <String>[],
  };

  setUpAll(() async {
    await initializeDateFormatting();
  });

  setUp(() {
    deHoy = 4;
    deLaSemana = 0;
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
    Size pantalla = const Size(360, 800),
    double letra = 1,
    VoidCallback? alIrANori,
  }) async {
    tester.view.physicalSize = pantalla * 3;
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
        builder: (context, hijo) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(letra)),
          child: hijo!,
        ),
        home: Scaffold(body: DashboardScreen(alIrANori: alIrANori)),
      ),
    );
    // La mini Nori lee la mascota por red real (fuera del reloj falso del
    // test) y falla; se le da tiempo de verdad a fallar y a que aparezca.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('va en la fila de «Hoy» y no cruza ninguna tarjeta', (
    tester,
  ) async {
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await montarHoy(tester);
      expect(find.byType(MiniMascota), findsOneWidget, reason: codigo);
      final nori = tester.getRect(find.byType(MiniMascota));
      final titulo = tester.getRect(find.byType(TituloSeccion));
      expect(titulo.contains(nori.topLeft), isTrue, reason: codigo);
      expect(
        nori.bottom,
        lessThanOrEqualTo(titulo.bottom + 0.01),
        reason: codigo,
      );
      final tarjetas = find.byType(TarjetaIdentidad);
      for (var i = 0; i < tarjetas.evaluate().length; i++) {
        expect(
          tester.getRect(tarjetas.at(i)).overlaps(nori),
          isFalse,
          reason: codigo,
        );
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('sube con la lista', (tester) async {
    deHoy = 9;
    await montarHoy(tester);
    final antes = tester.getTopLeft(find.byType(MiniMascota)).dy;
    await tester.drag(find.byType(ListView), const Offset(0, -120));
    await tester.pump();
    expect(
      tester.getTopLeft(find.byType(MiniMascota)).dy,
      lessThan(antes - 60),
    );
  });

  testWidgets('al tocarla se va a su pestaña', (tester) async {
    var idas = 0;
    await montarHoy(tester, alIrANori: () => idas++);
    await tester.tap(find.byType(MiniMascota));
    expect(idas, 1);
  });

  testWidgets('si hoy no toca nada, va con lo de la semana', (tester) async {
    deHoy = 0;
    deLaSemana = 2;
    await montarHoy(tester);
    expect(find.byType(MiniMascota), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(TituloSeccion),
        matching: find.byType(MiniMascota),
      ),
      findsOneWidget,
    );
  });

  testWidgets('con las dos secciones, una sola Nori, en la de hoy', (
    tester,
  ) async {
    deLaSemana = 2;
    await montarHoy(tester, pantalla: const Size(360, 1600));
    expect(find.byType(TituloSeccion), findsNWidgets(2));
    expect(find.byType(MiniMascota), findsOneWidget);
    expect(
      tester
          .getRect(find.byType(TituloSeccion).first)
          .overlaps(tester.getRect(find.byType(MiniMascota))),
      isTrue,
    );
  });

  testWidgets('a 320 y letra ×2, sin desbordes', (tester) async {
    deLaSemana = 1;
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await montarHoy(tester, pantalla: const Size(320, 1800), letra: 2);
      expect(tester.takeException(), isNull, reason: codigo);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('sin nada hecho, el primer hábito va pegado al título', (
    tester,
  ) async {
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await montarHoy(tester);
      final titulo = tester.getRect(find.byType(TituloSeccion));
      final fila = tester.getRect(find.byType(CheckCircular).first);
      expect(find.byType(TiraSemana), findsOneWidget);
      expect(fila.top - titulo.bottom, lessThan(60), reason: codigo);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
