import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/models/habito.dart';
import 'package:habitos_app_mobile/screens/habitos_screen.dart';
import 'package:habitos_app_mobile/services/app_refresh.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sin red, la pestaña Hábitos no dice «Aún no tienes hábitos» (auditoría del
/// 24-dic-2026): nunca se pinta un vacío por un error.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final resumenOriginal = HabitosScreen.cargarResumen;
  final categoriasOriginal = HabitosScreen.cargarCategorias;
  late AppLocalizations l;
  const sinRed = ApiException(TipoErrorApi.sinConexion);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    l = await AppLocalizations.delegate.load(const Locale('es'));
    HabitosScreen.cargarCategorias = (_) async => <dynamic>[];
  });

  tearDown(() {
    HabitosScreen.cargarResumen = resumenOriginal;
    HabitosScreen.cargarCategorias = categoriasOriginal;
  });

  Future<void> asentar(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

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
        home: const Scaffold(body: HabitosScreen(usuarioId: 7)),
      ),
    );
    await asentar(tester);
  }

  List<Map<String, dynamic>> leer() => [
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

  testWidgets('la primera carga falla: el error con «Reintentar», que lo '
      'arregla', (tester) async {
    HabitosScreen.cargarResumen = (_) async => throw sinRed;
    await montar(tester);
    expect(find.text(l.habitosVacioTitulo), findsNothing);
    expect(find.text(l.crearPrimerHabito), findsNothing);
    expect(find.textContaining(l.dashErrorTitulo), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    HabitosScreen.cargarResumen = (_) async => leer();
    await tester.tap(find.byKey(const ValueKey('estado_error_reintentar')));
    await asentar(tester);
    expect(find.byType(EstadoError), findsNothing);
    expect(find.text('Leer'), findsOneWidget);
  });

  testWidgets('con la lista ya cargada, un fallo la deja y avisa', (
    tester,
  ) async {
    HabitosScreen.cargarResumen = (_) async => leer();
    await montar(tester);
    HabitosScreen.cargarResumen = (_) async => throw sinRed;
    appRefreshNotifier.value++;
    await asentar(tester);
    expect(find.text('Leer'), findsOneWidget);
    expect(find.byType(EstadoError), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('quien no tiene ninguno sigue viendo el vacío, también si luego '
      'falla', (tester) async {
    HabitosScreen.cargarResumen = (_) async => [];
    await montar(tester);
    expect(find.text(l.habitosVacioTitulo), findsOneWidget);
    HabitosScreen.cargarResumen = (_) async => throw sinRed;
    appRefreshNotifier.value++;
    await asentar(tester);
    expect(find.text(l.habitosVacioTitulo), findsOneWidget);
    expect(find.byType(EstadoError), findsNothing);
  });
}
