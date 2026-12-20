import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/habito_detalle_screen.dart';
import 'package:habitos_app_mobile/widgets/estrellas_registro.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lo ganado en cada registro del Detalle (D-126): «+20 [moneda] · +10 XP»
/// (`LineaGanado` del core) a la derecha de las estrellas y los logros con su
/// nombre en su propia línea, de `monedas`, `xp` y `logros` de
/// `ultimosRegistros`. Sin datos (un backend sin el cambio, registros viejos),
/// nada.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final detalleOriginal = HabitoDetalleScreen.cargarDetalle;
  final ganado = find.byKey(const ValueKey('registro_ganado'));
  final logros = find.byKey(const ValueKey('registro_ganado_logros'));

  setUpAll(() async {
    await initializeDateFormatting();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'mini_mascota_oculta': true,
      'detalle_habito_descubierto': true,
    });
  });

  tearDown(() {
    HabitoDetalleScreen.cargarDetalle = detalleOriginal;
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

  Future<void> abrir(WidgetTester tester, Map<String, dynamic> registro) async {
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
        {
          'registroId': 1,
          'fecha': '2026-12-01',
          'completado': true,
          'nota': null,
          ...registro,
        },
      ],
    };
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(const HabitoDetalleScreen(habitoId: 1, usuarioId: 7, nombre: 'Leer')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('monedas y XP: «+20», la moneda y «· +10 XP», en la línea de las '
      'estrellas y a su derecha, sin la palabra', (tester) async {
    await abrir(tester, {'valoracion': 4, 'monedas': 20, 'xp': 10});
    expect(ganado, findsOneWidget);
    final dentro = find.descendant(of: ganado, matching: find.byType(Text));
    final textos = tester
        .widgetList<Text>(dentro)
        .map((t) => t.data ?? '')
        .toList();
    expect(textos, ['+20', '· +10 XP']);
    expect(
      find.descendant(of: ganado, matching: find.byType(IconoMoneda)),
      findsOneWidget,
    );
    expect(textos.any((t) => t.contains('monedas')), isFalse);

    final estrellas = tester.getCenter(find.byType(EstrellasRegistro));
    final linea = tester.getCenter(ganado);
    // La misma línea (centros a menos de 8 px) y a la derecha.
    expect((linea.dy - estrellas.dy).abs(), lessThan(8));
    expect(linea.dx, greaterThan(estrellas.dx));
  });

  testWidgets('solo monedas y sin estrellas: a la derecha, sin XP', (
    tester,
  ) async {
    await abrir(tester, {'monedas': 20, 'xp': 0});
    expect(ganado, findsOneWidget);
    expect(find.textContaining('XP'), findsNothing);
    expect(find.byType(EstrellasRegistro), findsNothing);
    final ancho = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(tester.getCenter(ganado).dx, greaterThan(ancho / 2));
  });

  testWidgets('los logros, con su nombre; un código sin nombre no sale', (
    tester,
  ) async {
    await abrir(tester, {
      'monedas': 70,
      'xp': 10,
      'logros': ['RACHA_3', 'MASCOTA_CRIA', 'NO_EXISTE'],
    });
    expect(logros, findsOneWidget);
    expect(
      tester.widget<Text>(logros).data,
      'Logros: A la tercera, Ha salido del cascarón',
    );
    expect(find.textContaining('NO_EXISTE'), findsNothing);
  });

  testWidgets('un logro: en singular', (tester) async {
    await abrir(tester, {
      'monedas': 0,
      'xp': 0,
      'logros': ['RACHA_3'],
    });
    expect(tester.widget<Text>(logros).data, 'Logro: A la tercera');
    expect(ganado, findsNothing);
  });

  for (final caso in <String, Map<String, dynamic>>{
    'sin las claves (backend sin el cambio)': {'valoracion': 3},
    'con null': {'valoracion': 3, 'monedas': null, 'xp': null, 'logros': null},
    'con todo a 0': {'valoracion': 3, 'monedas': 0, 'xp': 0, 'logros': []},
    'con tipos raros': {'valoracion': 3, 'monedas': 'x', 'xp': [], 'logros': 3},
  }.entries) {
    testWidgets('${caso.key}: nada de lo ganado, las estrellas como hoy', (
      tester,
    ) async {
      await abrir(tester, caso.value);
      expect(tester.takeException(), isNull);
      expect(ganado, findsNothing);
      expect(logros, findsNothing);
      expect(find.byType(EstrellasRegistro), findsOneWidget);
    });
  }
}
