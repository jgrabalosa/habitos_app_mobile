import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:habitos_app_mobile/screens/habitos_screen.dart';
import 'package:habitos_app_mobile/models/habito.dart';
import 'package:habitos_app_mobile/widgets/identidad_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-120b: las proporciones de Hoy. La tarjeta de hábito, más compacta: el
/// chip 1 dp más bajo y las tarjetas de Hoy a 8 dp una de otra (las demás
/// pantallas siguen a 12).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  setUpAll(() async {
    await initializeDateFormatting();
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

  testWidgets('el chip tiene relleno vertical de 2,5', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ChipIdentidad(texto: 'Diario')),
      ),
    );
    final contenedor = tester.widget<Container>(
      find.descendant(
        of: find.byType(ChipIdentidad),
        matching: find.byType(Container),
      ),
    );
    expect(
      contenedor.padding,
      const EdgeInsets.symmetric(horizontal: 10, vertical: 2.5),
    );
  });

  group('separación entre tarjetas', () {
    final usuarioOriginal = DashboardScreen.cargarUsuario;
    final hoyOriginal = DashboardScreen.cargarHoy;
    final resumenOriginal = HabitosScreen.cargarResumen;
    final categoriasOriginal = HabitosScreen.cargarCategorias;

    Map<String, dynamic> habito(int id, String nombre) => {
      'habitoId': id,
      'nombre': nombre,
      'frecuencia': 'DIARIO',
      'meta': 1,
      'activo': true,
    };

    setUp(() {
      SharedPreferences.setMockInitialValues({
        'mini_mascota_oculta': true,
        'detalle_habito_descubierto': true,
      });
      DashboardScreen.cargarUsuario = () async => {'usuarioId': 7};
      DashboardScreen.cargarHoy = (int usuarioId, {String? fecha}) async => {
        'fecha': '2026-11-15',
        'hoy': '2026-11-15',
        'dias': [
          for (var d = 9; d <= 15; d++)
            {'fecha': '2026-11-${d.toString().padLeft(2, '0')}', 'avance': 0.0},
        ],
        'avance': 0.0,
        'ritmoNivel': 2,
        'delDia': {
          'hechos': 0,
          'total': 1,
          'habitos': [
            {
              'habito': habito(1, 'Leer'),
              'completados': 0,
              'meta': 1,
              'hecho': false,
              'completadoEnFecha': false,
              'ritmoNivel': 2,
              'fechasCompletadas': <String>[],
            },
          ],
        },
        'deLaSemana': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
        'logrosOtorgados': <String>[],
      };
      HabitosScreen.cargarResumen = (_) async => [
        {'habito': Habito.fromJson(habito(1, 'Leer')), 'totalCompletados': 0},
      ];
      HabitosScreen.cargarCategorias = (_) async => <dynamic>[];
    });

    tearDown(() {
      DashboardScreen.cargarUsuario = usuarioOriginal;
      DashboardScreen.cargarHoy = hoyOriginal;
      HabitosScreen.cargarResumen = resumenOriginal;
      HabitosScreen.cargarCategorias = categoriasOriginal;
    });

    testWidgets('en Hoy, la tarjeta del hábito lleva margen inferior de 8', (
      tester,
    ) async {
      aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
      tester.view.physicalSize = const Size(1080, 4000);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const Scaffold(body: DashboardScreen())));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      final tarjeta = tester.widget<TarjetaIdentidad>(
        find.ancestor(
          of: find.text('Leer'),
          matching: find.byType(TarjetaIdentidad),
        ),
      );
      expect(tarjeta.margen, const EdgeInsets.only(bottom: 8));
    });

    testWidgets('la tarjeta del ritmo lleva relleno vertical de 12 (T-122b)', (
      tester,
    ) async {
      aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
      tester.view.physicalSize = const Size(1080, 4000);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const Scaffold(body: DashboardScreen())));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      final relleno = tester.widget<Padding>(
        find
            .ancestor(
              of: find.byType(IndicadorNivel),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(relleno.padding, const EdgeInsets.fromLTRB(16, 12, 16, 12));
    });

    testWidgets('en la pestaña Hábitos, la tarjeta sigue con 12', (
      tester,
    ) async {
      aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
      await tester.pumpWidget(app(const HabitosScreen(usuarioId: 7)));
      await tester.pumpAndSettle();
      final tarjeta = tester.widget<TarjetaIdentidad>(
        find.ancestor(
          of: find.text('Leer'),
          matching: find.byType(TarjetaIdentidad),
        ),
      );
      expect(tarjeta.margen, const EdgeInsets.only(bottom: 12));
    });
  });
}
