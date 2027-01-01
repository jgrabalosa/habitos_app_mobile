import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/models/habito.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:habitos_app_mobile/screens/habito_detalle_screen.dart';
import 'package:habitos_app_mobile/screens/habito_screen.dart';
import 'package:habitos_app_mobile/screens/habitos_screen.dart';
import 'package:habitos_app_mobile/screens/ideas_habito_screen.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-191 (D-107): tocar un hábito abre siempre el Detalle; «Pausar» vive en el
/// Detalle; los estados vacíos y el del Detalle (esqueleto y error).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final resumenOriginal = HabitosScreen.cargarResumen;
  final categoriasOriginal = HabitosScreen.cargarCategorias;
  final detalleOriginal = HabitoDetalleScreen.cargarDetalle;
  final usuarioOriginal = DashboardScreen.cargarUsuario;
  final hoyOriginal = DashboardScreen.cargarHoy;

  late AppLocalizations l;

  setUp(() async {
    l = await AppLocalizations.delegate.load(const Locale('es'));
    SharedPreferences.setMockInitialValues({
      'mini_mascota_oculta': true,
      'detalle_habito_descubierto': true,
    });
    HabitosScreen.cargarCategorias = (_) async => <dynamic>[];
  });

  tearDown(() {
    HabitosScreen.cargarResumen = resumenOriginal;
    HabitosScreen.cargarCategorias = categoriasOriginal;
    HabitoDetalleScreen.cargarDetalle = detalleOriginal;
    DashboardScreen.cargarUsuario = usuarioOriginal;
    DashboardScreen.cargarHoy = hoyOriginal;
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

  Map<String, dynamic> fila(int id, String nombre, {required bool activo}) => {
    'habito': Habito(
      habitoId: id,
      nombre: nombre,
      frecuencia: 'DIARIO',
      meta: 1,
      activo: activo,
    ),
    'totalCompletados': 0,
  };

  Future<void> montarHabitos(WidgetTester tester) async {
    await tester.pumpWidget(app(const HabitosScreen(usuarioId: 7)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('Hábitos: la fila', () {
    setUp(() {
      HabitosScreen.cargarResumen = (_) async => [
        fila(1, 'Leer', activo: true),
        fila(2, 'Correr', activo: false),
      ];
      HabitoDetalleScreen.cargarDetalle = (id, {String? mes}) =>
          Completer<Map<String, dynamic>>().future;
    });

    testWidgets('tocar un hábito abre el Detalle, no la edición', (
      tester,
    ) async {
      await montarHabitos(tester);
      await tester.tap(find.text('Leer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(HabitoDetalleScreen), findsOneWidget);
      expect(find.byType(HabitoScreen), findsNothing);
    });

    testWidgets('la lista no ofrece «Pausar»; el pausado, «Reanudar»', (
      tester,
    ) async {
      await montarHabitos(tester);

      expect(find.text(l.pausaTooltip), findsNothing);
      expect(find.text(l.pausaReanudar), findsOneWidget);
    });

    testWidgets('el Detalle de un pausado se abre desde la fila', (
      tester,
    ) async {
      await montarHabitos(tester);
      await tester.tap(find.text('Correr'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(HabitoDetalleScreen), findsOneWidget);
      expect(find.byTooltip(l.pausaTooltip), findsNothing);
    });

    testWidgets('con el detalle cargado, el pausado no ofrece pausar y el '
        'activo sí', (tester) async {
      HabitoDetalleScreen.cargarDetalle = (id, {String? mes}) async => {
        'nombre': 'Hábito',
        'frecuencia': 'DIARIO',
        'meta': 1,
        'totalCompletados': 0,
        'completadosMesActual': 0,
        'heatmap': [
          {'fecha': '2026-12-01', 'veces': 0, 'completado': false},
        ],
        'ultimosRegistros': <dynamic>[],
      };
      for (final activo in [true, false]) {
        await tester.pumpWidget(
          app(
            HabitoDetalleScreen(
              habitoId: 1,
              usuarioId: 7,
              nombre: 'Hábito',
              activo: activo,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.byTooltip(l.pausaTooltip),
          activo ? findsOneWidget : findsNothing,
        );
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('Hábitos: vacío', () {
    testWidgets('sin ningún hábito: estado vacío, sin filtros ni orden', (
      tester,
    ) async {
      HabitosScreen.cargarResumen = (_) async => <Map<String, dynamic>>[];
      await montarHabitos(tester);

      expect(find.text(l.habitosVacioTitulo), findsOneWidget);
      expect(find.text(l.crearPrimerHabito), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.byType(SegmentedButton<Object?>), findsNothing);
      expect(find.text(l.habitosOrdenRecientes), findsNothing);
    });
  });

  group('Hoy: vacío', () {
    testWidgets('sin hábitos hoy: EstadoVacio con «Crear mi primer hábito»', (
      tester,
    ) async {
      DashboardScreen.cargarUsuario = () async => {'usuarioId': 7};
      DashboardScreen.cargarHoy = (int usuarioId, {String? fecha}) async => {
        'fecha': '2026-11-15',
        'hoy': '2026-11-15',
        'dias': [
          for (var d = 9; d <= 15; d++)
            {'fecha': '2026-11-${d.toString().padLeft(2, '0')}', 'avance': 0.0},
        ],
        'avance': 0.0,
        'delDia': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
        'deLaSemana': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
        'logrosOtorgados': <String>[],
      };
      tester.view.physicalSize = const Size(1080, 4000);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const Scaffold(body: DashboardScreen())));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }

      expect(find.byKey(const ValueKey('estado_vacio')), findsOneWidget);
      expect(find.text(l.crearPrimerHabito), findsOneWidget);
      expect(find.textContaining('Ve a la pestaña Hábitos'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('estado_vacio_accion')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.byType(IdeasHabitoScreen).evaluate().isNotEmpty ||
            find.byType(HabitoScreen).evaluate().isNotEmpty,
        isTrue,
      );
    });
  });

  group('Detalle: carga y error', () {
    Future<void> montarDetalle(WidgetTester tester) async {
      await tester.pumpWidget(
        app(
          const HabitoDetalleScreen(habitoId: 1, usuarioId: 7, nombre: 'Leer'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('cargando: esqueleto, sin spinner', (tester) async {
      HabitoDetalleScreen.cargarDetalle = (id, {String? mes}) =>
          Completer<Map<String, dynamic>>().future;
      await montarDetalle(tester);

      expect(find.byKey(const ValueKey('esqueleto_detalle')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('error sin datos: EstadoError, sin SnackBar, y reintenta', (
      tester,
    ) async {
      var llamadas = 0;
      HabitoDetalleScreen.cargarDetalle = (id, {String? mes}) async {
        llamadas++;
        throw Exception('sin red');
      };
      await montarDetalle(tester);

      expect(find.byKey(const ValueKey('estado_error')), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(llamadas, 1);

      await tester.tap(find.byKey(const ValueKey('estado_error_reintentar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(llamadas, 2);
    });
  });
}
