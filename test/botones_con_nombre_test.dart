import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/models/habito.dart';
import 'package:habitos_app_mobile/screens/habito_detalle_screen.dart';
import 'package:habitos_app_mobile/screens/habito_screen.dart';
import 'package:habitos_app_mobile/screens/habitos_screen.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// TalkBack dice qué hace cada botón de icono (auditoría del 24-dic-2026): el
/// «+» de Hábitos, los meses y los lápices del Detalle y el «−» y el «+» del
/// formulario eran «botón» a secas.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final resumen = HabitosScreen.cargarResumen;
  final categoriasLista = HabitosScreen.cargarCategorias;
  final detalle = HabitoDetalleScreen.cargarDetalle;
  final categoriasFormulario = HabitoScreen.cargarCategorias;
  final programado = HabitoScreen.cargarObjetivoProgramado;

  setUpAll(initializeDateFormatting);
  setUp(
    () => SharedPreferences.setMockInitialValues({
      'mini_mascota_oculta': true,
      'detalle_habito_descubierto': true,
    }),
  );
  tearDown(() {
    HabitosScreen.cargarResumen = resumen;
    HabitosScreen.cargarCategorias = categoriasLista;
    HabitoDetalleScreen.cargarDetalle = detalle;
    HabitoScreen.cargarCategorias = categoriasFormulario;
    HabitoScreen.cargarObjetivoProgramado = programado;
  });

  Future<void> comprobar(WidgetTester tester, Widget pantalla) async {
    final semantica = tester.ensureSemantics();
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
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
        home: pantalla,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantica.dispose();
  }

  testWidgets('Hábitos', (tester) async {
    HabitosScreen.cargarCategorias = (_) async => <dynamic>[];
    HabitosScreen.cargarResumen = (_) async => [
      {
        'habito': Habito(
          habitoId: 1,
          nombre: 'Leer',
          frecuencia: 'DIARIO',
          meta: 1,
          activo: true,
        ),
        'totalCompletados': 0,
      },
    ];
    await comprobar(tester, const Scaffold(body: HabitosScreen(usuarioId: 7)));
    expect(find.byTooltip('Nuevo hábito'), findsOneWidget);
  });

  testWidgets('Detalle', (tester) async {
    HabitoDetalleScreen.cargarDetalle = (id, {String? mes}) async => {
      'nombre': 'Leer',
      'frecuencia': 'DIARIO',
      'meta': 1,
      'totalCompletados': 1,
      'completadosMesActual': 1,
      'heatmap': [
        {'fecha': '2026-12-01', 'veces': 1, 'completado': true},
      ],
      'ultimosRegistros': [
        {'registroId': 1, 'fecha': '2026-12-01', 'completado': true},
      ],
    };
    await comprobar(
      tester,
      const HabitoDetalleScreen(habitoId: 1, usuarioId: 7, nombre: 'Leer'),
    );
    expect(find.byTooltip('Editar valoración'), findsOneWidget);
    expect(find.byTooltip('Mes anterior'), findsOneWidget);
    // Y la fecha, escrita como se dice, no «2026-12-01».
    expect(find.text('1 dic 2026'), findsOneWidget);
  });

  testWidgets('Formulario', (tester) async {
    HabitoScreen.cargarCategorias = (_) async => <Map<String, Object>>[];
    HabitoScreen.cargarObjetivoProgramado = (_) async => null;
    await comprobar(tester, const HabitoScreen(usuarioId: 7));
    expect(find.byTooltip('Uno más'), findsOneWidget);
    expect(find.byTooltip('Uno menos'), findsOneWidget);
  });
}
