import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El check de Hoy se pinta al momento, sin esperar a la red (T-192a), y se
/// devuelve con un aviso si la red falla, igual que deshacer.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  final usuarioOriginal = DashboardScreen.cargarUsuario;
  final hoyOriginal = DashboardScreen.cargarHoy;
  final completarOriginal = DashboardScreen.completarHabito;

  final hechos = <int>{};
  late Completer<Map<String, dynamic>> envio;
  var llamadas = 0;

  Map<String, dynamic> fila(int id) {
    final hecho = hechos.contains(id);
    return {
      'habito': {
        'habitoId': id,
        'nombre': 'Hábito $id',
        'frecuencia': 'DIARIO',
        'meta': 1,
        'activo': true,
      },
      'completados': hecho ? 1 : 0,
      'meta': 1,
      'hecho': hecho,
      'completadoEnFecha': hecho,
      'ritmoNivel': 2,
      'fechasCompletadas': hecho ? ['2026-11-15'] : <String>[],
    };
  }

  Map<String, dynamic> hoy() => {
    'fecha': '2026-11-15',
    'hoy': '2026-11-15',
    'dias': [
      for (var d = 9; d <= 15; d++)
        {'fecha': '2026-11-${d.toString().padLeft(2, '0')}', 'avance': 0.0},
    ],
    'avance': hechos.length / 4,
    'ritmoNivel': null,
    'delDia': {
      'hechos': hechos.length,
      'total': 4,
      'habitos': [for (var id = 1; id <= 4; id++) fila(id)],
    },
    'deLaSemana': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
    'logrosOtorgados': <String>[],
  };

  Map<String, dynamic> respuestaOk(int id) => {
    'logros': <String>[],
    'puntosGanados': 0,
    'registroId': id,
    'mostrarValoracion': false,
  };

  setUpAll(() async {
    await initializeDateFormatting();
  });

  setUp(() {
    hechos.clear();
    llamadas = 0;
    SharedPreferences.setMockInitialValues({
      'mini_mascota_oculta': true,
      'detalle_habito_descubierto': true,
    });
    DashboardScreen.cargarUsuario = () async => {'usuarioId': 7};
    DashboardScreen.cargarHoy = (int usuarioId, {String? fecha}) async => hoy();
    DashboardScreen.completarHabito = (int habitoId, {String? fecha}) {
      llamadas++;
      return envio.future;
    };
  });

  tearDown(() {
    DashboardScreen.cargarUsuario = usuarioOriginal;
    DashboardScreen.cargarHoy = hoyOriginal;
    DashboardScreen.completarHabito = completarOriginal;
    marcarDiaCerrado(false);
    limpiarProgresoDia();
    aplicarIdentidadEquipada(identidadInicial.codigo);
  });

  Future<void> montar(WidgetTester tester) async {
    // El Completer se crea aquí, dentro del tiempo falso del test: creado en
    // `setUp`, su resultado no llegaba con `pump` y el check no se deshacía.
    envio = Completer<Map<String, dynamic>>();
    tester.view.physicalSize = const Size(1080, 4000);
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
        home: const Scaffold(body: DashboardScreen()),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Finder pendiente() => find.byWidgetPredicate(
    (w) => w is CheckCircular && !w.hecho && w.onTap != null,
  );

  int hechosEnPantalla(WidgetTester tester) => tester
      .widgetList<CheckCircular>(find.byType(CheckCircular))
      .where((c) => c.hecho)
      .length;

  testWidgets('el check se pinta con un solo pump, sin esperar a la red', (
    tester,
  ) async {
    await montar(tester);
    expect(hechosEnPantalla(tester), 0);

    tester.widget<CheckCircular>(pendiente().first).onTap!();
    await tester.pump();

    expect(envio.isCompleted, isFalse);
    expect(hechosEnPantalla(tester), 1);
    expect(progresoDiaNotifier.value.hechos, 1);

    hechos.add(1);
    envio.complete(respuestaOk(1));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(hechosEnPantalla(tester), 1);
    expect(progresoDiaNotifier.value.hechos, 1);
  });

  testWidgets('si la red falla, el check vuelve a pendiente y avisa', (
    tester,
  ) async {
    await montar(tester);
    tester.widget<CheckCircular>(pendiente().first).onTap!();
    await tester.pump();
    expect(progresoDiaNotifier.value.hechos, 1);

    envio.completeError(Exception('sin red'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(hechosEnPantalla(tester), 0);
    expect(progresoDiaNotifier.value.hechos, 0);
    final l = AppLocalizations.of(
      tester.element(find.byType(DashboardScreen)),
    )!;
    expect(find.text(l.dashSinConexion), findsOneWidget);
  });

  testWidgets('el último pendiente del día no cierra el día si la red falla', (
    tester,
  ) async {
    hechos.addAll({1, 2, 3});
    await montar(tester);
    expect(diaCerradoNotifier.value, isFalse);

    tester.widget<CheckCircular>(pendiente().first).onTap!();
    await tester.pump();
    expect(diaCerradoNotifier.value, isFalse);

    envio.completeError(Exception('sin red'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(diaCerradoNotifier.value, isFalse);
    expect(progresoDiaNotifier.value.hechos, 3);
  });

  testWidgets('dos toques seguidos envían una sola vez', (tester) async {
    await montar(tester);
    final check = tester.widget<CheckCircular>(pendiente().first);

    check.onTap!();
    await tester.pump();
    // El mismo check, ya pintado como hecho: el segundo toque no hace nada.
    check.onTap!();
    await tester.pump();

    expect(llamadas, 1);
    expect(progresoDiaNotifier.value.hechos, 1);
  });
}
