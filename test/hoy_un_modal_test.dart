import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:habitos_app_mobile/screens/habito_detalle_screen.dart';
import 'package:habitos_app_mobile/services/pistas_nori.dart';
import 'package:habitos_app_mobile/widgets/nota_pista.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-192b (D-107): un solo modal por gesto. Prioridad: celebración de logro >
/// cierre del día > lo demás. La valoración ya no sale tras marcar: vive en el
/// Detalle como «¿Cómo te ha ido?».
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final usuarioOriginal = DashboardScreen.cargarUsuario;
  final hoyOriginal = DashboardScreen.cargarHoy;
  final completarOriginal = DashboardScreen.completarHabito;
  final celebrarOriginal = DashboardScreen.celebrarLogros;
  final cierreOriginal = DashboardScreen.mostrarCierre;
  final detalleOriginal = HabitoDetalleScreen.cargarDetalle;

  final hechos = <int>{};
  final celebrados = <List<String>>[];
  var cierres = 0;
  var logrosDelCheck = <String>[];
  var logrosDeRitmo = <String>[];
  var extra = 0;
  var hubaCheck = false;
  // La hoja de valoración del core es un diálogo sin tipo propio: se
  // reconoce por su campo de nota, que Hoy y el Detalle no tienen.
  final hojaValoracion = find.byType(TextField);
  var mostrarValoracion = false;
  final vistas = <String>[];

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
      'fechasCompletadas': hecho ? ['2026-11-16'] : <String>[],
    };
  }

  // Dos hábitos del día; el check del último pendiente cierra el día.
  Map<String, dynamic> hoy() => {
    'fecha': '2026-11-16',
    'hoy': '2026-11-16',
    'dias': [
      for (var d = 16; d <= 22; d++) {'fecha': '2026-11-$d', 'avance': 0.0},
    ],
    'avance': hechos.length / 2,
    'ritmoNivel': null,
    'delDia': {
      'hechos': hechos.length,
      'total': 2,
      'habitos': [for (var id = 1; id <= 2; id++) fila(id)],
    },
    'deLaSemana': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
    // Los logros de ritmo llegan con la recarga que sigue al check.
    'logrosOtorgados': hubaCheck ? logrosDeRitmo : <String>[],
  };

  setUpAll(() async {
    await initializeDateFormatting();
  });

  setUp(() {
    hechos
      ..clear()
      ..add(1);
    celebrados.clear();
    cierres = 0;
    logrosDelCheck = [];
    logrosDeRitmo = [];
    extra = 0;
    hubaCheck = false;
    mostrarValoracion = false;
    vistas.clear();
    SharedPreferences.setMockInitialValues({
      'mini_mascota_oculta': true,
      'detalle_habito_descubierto': true,
      'pista_vista_7_esta_semana': true,
      'pista_ultima_fecha_7': '2026-11-10',
      'pista_semana_vista_7': '2026-11-16',
    });
    PistasNori.reiniciar();
    PistasNori.ahora = () => DateTime(2026, 11, 16, 9);
    PistasNori.registrarVista = (id) async => vistas.add(id);
    DashboardScreen.cargarUsuario = () async => {'usuarioId': 7};
    DashboardScreen.cargarHoy = (int usuarioId, {String? fecha}) async => hoy();
    DashboardScreen.completarHabito = (int habitoId, {String? fecha}) async {
      hechos.add(habitoId);
      hubaCheck = true;
      return {
        'logros': logrosDelCheck,
        'puntosGanados': 0,
        'puntosExtraSemana': extra,
        'registroId': habitoId,
        'mostrarValoracion': mostrarValoracion,
      };
    };
    DashboardScreen.celebrarLogros = (codigos) async {
      celebrados.add(List.of(codigos));
    };
    DashboardScreen.mostrarCierre =
        ({
          required String titulo,
          required String despedida,
          String? textoCompartir,
        }) async {
          cierres++;
          return ResultadoCierreDelDia.cerrado;
        };
  });

  tearDown(() {
    DashboardScreen.cargarUsuario = usuarioOriginal;
    DashboardScreen.cargarHoy = hoyOriginal;
    DashboardScreen.completarHabito = completarOriginal;
    DashboardScreen.celebrarLogros = celebrarOriginal;
    DashboardScreen.mostrarCierre = cierreOriginal;
    HabitoDetalleScreen.cargarDetalle = detalleOriginal;
    PistasNori.reiniciar();
    marcarDiaCerrado(false);
    limpiarProgresoDia();
  });

  Widget app(Widget home) => MaterialApp(
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    locale: const Locale('es'),
    localizationsDelegates: [
      ...AppLocalizations.localizationsDelegates,
      ...NordayCoreLocalizations.localizationsDelegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  Future<void> esperar(WidgetTester tester, [int n = 8]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> montarHoy(WidgetTester tester, {bool activa = true}) async {
    tester.view.physicalSize = const Size(1080, 4000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(Scaffold(body: DashboardScreen(activa: activa))),
    );
    await esperar(tester);
  }

  Future<void> marcarElPendiente(WidgetTester tester) async {
    final pendiente = find
        .byWidgetPredicate(
          (w) => w is CheckCircular && !w.hecho && w.onTap != null,
        )
        .first;
    tester.widget<CheckCircular>(pendiente).onTap!();
    await esperar(tester);
  }

  testWidgets('tras marcar no sale la ValoracionSheet aunque el servidor la '
      'pida', (tester) async {
    mostrarValoracion = true;
    await montarHoy(tester);
    await marcarElPendiente(tester);
    expect(hojaValoracion, findsNothing);
  });

  testWidgets('logro y día completo en el mismo check: solo el logro; el '
      'cierre sale al volver a la pestaña', (tester) async {
    logrosDelCheck = ['ALGUNO'];
    await montarHoy(tester);
    await marcarElPendiente(tester);

    expect(celebrados, [
      ['ALGUNO'],
    ]);
    expect(cierres, 0);
    expect(diaCerradoNotifier.value, isFalse);

    await tester.pumpWidget(
      app(const Scaffold(body: DashboardScreen(activa: false))),
    );
    await esperar(tester);
    expect(cierres, 0);
    await tester.pumpWidget(
      app(const Scaffold(body: DashboardScreen(activa: true))),
    );
    await esperar(tester);
    expect(cierres, 1);
    expect(celebrados.length, 1);
  });

  testWidgets('día completo sin logro y con extra de la semana: cierre y sin '
      'nota extra_semana', (tester) async {
    extra = 20;
    await montarHoy(tester);
    await marcarElPendiente(tester);

    expect(cierres, 1);
    expect(find.byType(NotaPista), findsNothing);
    expect(vistas, isEmpty);
  });

  testWidgets('un logro de ritmo que llega en la recarga espera a la '
      'siguiente vuelta a la pestaña', (tester) async {
    logrosDelCheck = ['DELCHECK'];
    logrosDeRitmo = ['DERITMO'];
    await montarHoy(tester);
    await marcarElPendiente(tester);

    // Durante la secuencia, solo el del check.
    expect(celebrados, [
      ['DELCHECK'],
    ]);

    await tester.pumpWidget(
      app(const Scaffold(body: DashboardScreen(activa: false))),
    );
    await esperar(tester);
    await tester.pumpWidget(
      app(const Scaffold(body: DashboardScreen(activa: true))),
    );
    await esperar(tester);
    expect(celebrados, [
      ['DELCHECK'],
      ['DERITMO'],
    ]);
  });

  group('Detalle: «¿Cómo te ha ido?»', () {
    const clave = ValueKey('detalle_como_te_ha_ido');

    Map<String, dynamic> detalle(List<Map<String, dynamic>> registros) => {
      'nombre': 'Leer',
      'frecuencia': 'DIARIO',
      'meta': 1,
      'totalCompletados': 1,
      'completadosMesActual': 1,
      'heatmap': [
        {'fecha': '2026-12-01', 'veces': 1, 'completado': true},
      ],
      'ultimosRegistros': registros,
    };

    Future<void> abrirDetalle(
      WidgetTester tester,
      List<Map<String, dynamic>> registros,
    ) async {
      HabitoDetalleScreen.cargarDetalle = (id, {String? mes}) async =>
          detalle(registros);
      tester.view.physicalSize = const Size(1080, 4000);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          const HabitoDetalleScreen(habitoId: 1, usuarioId: 7, nombre: 'Leer'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    Map<String, dynamic> registro(
      int id, {
      bool completado = true,
      int? valoracion,
    }) => {
      'registroId': id,
      'fecha': '2026-12-0$id',
      'completado': completado,
      'valoracion': valoracion,
      'nota': null,
    };

    testWidgets('el último completado y sin valorar: sale y abre la hoja', (
      tester,
    ) async {
      // El más reciente es el de mayor registroId, sin importar el orden.
      await abrirDetalle(tester, [registro(5), registro(3, valoracion: 4)]);
      expect(find.byKey(clave), findsOneWidget);
      await tester.tap(find.byKey(clave));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(hojaValoracion, findsOneWidget);
    });

    testWidgets('con valoración no sale', (tester) async {
      await abrirDetalle(tester, [registro(5, valoracion: 4), registro(3)]);
      expect(find.byKey(clave), findsNothing);
    });

    testWidgets('con el último registro sin completar no sale', (tester) async {
      await abrirDetalle(tester, [registro(5, completado: false), registro(3)]);
      expect(find.byKey(clave), findsNothing);
    });
  });
}
