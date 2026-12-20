import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:habitos_app_mobile/widgets/panel_minutos.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `/hoy` con un solo hábito del día, de minutos, a 20 de 30: «Completar»
/// deja el día hecho y lo cierra.
Map<String, dynamic> hoyConUnHabito() => {
  'fecha': '2026-11-15',
  'hoy': '2026-11-15',
  'dias': [
    for (var d = 9; d <= 15; d++)
      {'fecha': '2026-11-${d.toString().padLeft(2, '0')}', 'avance': 0.0},
  ],
  'avance': 0.66,
  'ritmoNivel': null,
  'delDia': {
    'hechos': 0,
    'total': 1,
    'habitos': [
      {
        'habito': {
          'habitoId': 1,
          'nombre': 'Leer',
          'frecuencia': 'DIARIO',
          'meta': 1,
          'activo': true,
          'unidad': 'MINUTOS',
          'minutosObjetivo': 30,
        },
        'completados': 0,
        'meta': 1,
        'hecho': false,
        'completadoEnFecha': true,
        'ritmoNivel': 2,
        'fechasCompletadas': <String>[],
        'unidad': 'MINUTOS',
        'minutosHechos': 20,
        'minutosObjetivo': 30,
      },
    ],
  },
  'deLaSemana': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
  'logrosOtorgados': <String>[],
};

/// La valoración de Google Play en Habits (D-132): una vez por móvil (la
/// marca y la llamada a Google son del core, `ValoracionPlay`). Tras la
/// ceremonia del cierre del día o, desde el tercer día de uso (días con algún
/// check), tras el primer check del día, en el primer momento sin otra hoja.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final usuarioOriginal = DashboardScreen.cargarUsuario;
  final hoyOriginal = DashboardScreen.cargarHoy;
  final eventoOriginal = DashboardScreen.registrarResenaPedida;
  final celebrarOriginal = DashboardScreen.celebrarLogros;
  final completarOriginal = PanelMinutos.completar;
  final registrosOriginal = PanelMinutos.registros;

  late int peticiones;
  late List<Object> momentos;
  late int minutosEnviados;
  late List<String> logrosDelCheck;

  /// Los minutos que ya lleva hoy el hábito en el servidor.
  late int base;
  late AppLocalizations l;

  /// El servidor: parte de [base] min y suma lo que la app le ha enviado.
  Future<Map<String, dynamic>> cargarHoyDelServidor(
    int usuarioId, {
    String? fecha,
  }) async {
    final hoy = hoyConUnHabito();
    final fila =
        (hoy['delDia'] as Map<String, dynamic>)['habitos'][0]
            as Map<String, dynamic>;
    final hechos = base + minutosEnviados;
    fila['minutosHechos'] = hechos;
    if (hechos >= 30) {
      fila['completados'] = 1;
      fila['hecho'] = true;
      (hoy['delDia'] as Map<String, dynamic>)['hechos'] = 1;
    }
    return hoy;
  }

  setUpAll(() async {
    await initializeDateFormatting();
    l = await AppLocalizations.delegate.load(const Locale('es'));
  });

  /// Hoy en el reloj del móvil, en `AAAA-MM-DD`.
  String hoyMovil() {
    final a = DateTime.now();
    return '${a.year.toString().padLeft(4, '0')}-'
        '${a.month.toString().padLeft(2, '0')}-'
        '${a.day.toString().padLeft(2, '0')}';
  }

  /// [diasUso] ya contados antes de hoy (ayer fue el último), salvo con
  /// [hoyContado].
  void prefs({
    required int diasUso,
    bool pendiente = false,
    bool yaPedida = false,
    bool hoyContado = false,
  }) {
    SharedPreferences.setMockInitialValues({
      'mini_mascota_oculta': true,
      'detalle_habito_descubierto': true,
      'resena_dias_uso': diasUso,
      'resena_ultima_fecha': hoyContado ? hoyMovil() : '2000-01-01',
      if (pendiente) 'resena_pendiente': true,
      if (yaPedida) ValoracionPlay.claveHecha: true,
    });
  }

  setUp(() {
    peticiones = 0;
    momentos = [];
    logrosDelCheck = [];
    base = 20;
    DashboardScreen.cargarUsuario = () async => {'usuarioId': 7};
    minutosEnviados = 0;
    DashboardScreen.cargarHoy = cargarHoyDelServidor;
    ValoracionPlay.solicitar = () async => peticiones++;
    DashboardScreen.registrarResenaPedida = (momento) async =>
        momentos.add(momento);
    DashboardScreen.celebrarLogros = (_) async {};
    PanelMinutos.registros = (_) async => const [];
    PanelMinutos.completar =
        (
          int habitoId, {
          String? fecha,
          int? minutos,
          String? clave,
          String? origen,
        }) async {
          minutosEnviados += minutos ?? 0;
          return {'logros': logrosDelCheck, 'puntosGanados': 0};
        };
  });

  tearDown(() {
    DashboardScreen.cargarUsuario = usuarioOriginal;
    DashboardScreen.cargarHoy = hoyOriginal;
    ValoracionPlay.solicitar = () async {};
    DashboardScreen.registrarResenaPedida = eventoOriginal;
    DashboardScreen.celebrarLogros = celebrarOriginal;
    PanelMinutos.completar = completarOriginal;
    PanelMinutos.registros = registrosOriginal;
  });

  Future<void> montar(WidgetTester tester) async {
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
    await tester.pumpAndSettle();
  }

  /// La ceremonia del cierre no se asienta (su animación no acaba): se avanza
  /// el reloj a pasos en vez de `pumpAndSettle`.
  Future<void> avanzar(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  /// Suma lo que falta desde el panel: deja el día hecho y corre toda la
  /// secuencia (celebración, día de uso y, si toca, cierre).
  Future<void> completarElDia(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(RegExp('Sumar minutos a Leer')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Completar ·'));
    await avanzar(tester);
  }

  /// Suma 5 minutos: cuenta el día de uso pero no deja el día hecho.
  Future<void> sumarSinCerrar(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(RegExp('Sumar minutos a Leer')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.minSumaRapida(5)));
    await avanzar(tester);
  }

  group('tras el cierre del día', () {
    testWidgets('el primer día completado: se pide en el cierre', (
      tester,
    ) async {
      prefs(diasUso: 0);
      await montar(tester);
      await completarElDia(tester);

      final sp = await SharedPreferences.getInstance();
      expect(peticiones, 1);
      expect(momentos, ['cierre']);
      expect(sp.getBool(ValoracionPlay.claveHecha), isTrue);
    });

    testWidgets('ya pedida en este móvil: el cierre no pide nada', (
      tester,
    ) async {
      prefs(diasUso: 5, yaPedida: true, pendiente: true);
      await montar(tester);
      await completarElDia(tester);

      expect(peticiones, 0);
      expect(momentos, isEmpty);
    });
  });

  group('desde el tercer día de uso, tras el primer check del día', () {
    testWidgets('el tercer día, sin cerrar el día: se pide tras el check', (
      tester,
    ) async {
      prefs(diasUso: 2);
      await montar(tester);
      await sumarSinCerrar(tester);

      final sp = await SharedPreferences.getInstance();
      expect(sp.getInt('resena_dias_uso'), 3);
      expect(peticiones, 1);
      expect(momentos, ['check']);
      expect(sp.containsKey('resena_pendiente'), isFalse);
    });

    testWidgets('el segundo día, sin cerrar el día: nada', (tester) async {
      prefs(diasUso: 1);
      await montar(tester);
      await sumarSinCerrar(tester);

      final sp = await SharedPreferences.getInstance();
      expect(sp.getInt('resena_dias_uso'), 2);
      expect(peticiones, 0);
      expect(sp.containsKey('resena_pendiente'), isFalse);
    });

    testWidgets('quien ya la usaba (con más días y el día ya contado): en el '
        'siguiente check', (tester) async {
      prefs(diasUso: 20, hoyContado: true, pendiente: true);
      await montar(tester);
      await sumarSinCerrar(tester);

      expect(peticiones, 1);
      expect(momentos, ['check']);
    });

    testWidgets('si el check trae un logro, no se pide encima: queda para el '
        'siguiente momento libre', (tester) async {
      prefs(diasUso: 2);
      base = 0;
      logrosDelCheck = ['PRIMEROS_PASOS'];
      await montar(tester);
      await sumarSinCerrar(tester);

      final sp = await SharedPreferences.getInstance();
      expect(peticiones, 0);
      expect(sp.getBool('resena_pendiente'), isTrue);

      // El siguiente check del mismo día, sin logro ni cierre: ahora sí.
      logrosDelCheck = [];
      await sumarSinCerrar(tester);
      expect(peticiones, 1);
      expect(momentos, ['check']);
      expect(sp.containsKey('resena_pendiente'), isFalse);
    });

    testWidgets('la marca sigue después de volver a montar la pantalla', (
      tester,
    ) async {
      prefs(diasUso: 2);
      logrosDelCheck = ['PRIMEROS_PASOS'];
      await montar(tester);
      await sumarSinCerrar(tester);

      await tester.pumpWidget(const SizedBox());
      logrosDelCheck = [];
      await montar(tester);

      final sp = await SharedPreferences.getInstance();
      expect(sp.getBool('resena_pendiente'), isTrue);
      expect(peticiones, 0);

      // Y en el siguiente cierre, ya con la pantalla nueva, se pide.
      await completarElDia(tester);
      expect(peticiones, 1);
    });
  });
}
