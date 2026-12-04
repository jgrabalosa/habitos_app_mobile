import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:habitos_app_mobile/models/habito.dart';
import 'package:habitos_app_mobile/screens/habitos_screen.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

Map<String, dynamic> _cat(int id, String nombre, String icono) => {
  'categoriaId': id,
  'codigo': null,
  'nombre': nombre,
  'icono': icono,
  'esGlobal': true,
};

Map<String, dynamic> _fila(
  int id,
  String nombre,
  int categoriaId, {
  bool activo = true,
}) => {
  'habito': Habito(
    habitoId: id,
    nombre: nombre,
    frecuencia: 'DIARIA',
    meta: 1,
    activo: activo,
    categoriaId: categoriaId,
  ),
  'totalCompletados': 0,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final salud = _cat(1, 'Salud', '💪');
  final casa = _cat(2, 'Casa', '🏠');
  final estudio = _cat(3, 'Estudio', '📚');
  final animo = _cat(4, 'Ánimo', '🙂');
  final deporte = _cat(5, 'Deporte', '🏃');
  // Llegan en un orden que no es el bueno.
  final categorias = <dynamic>[estudio, casa, deporte, salud, animo];
  final resumen = [
    _fila(1, 'Correr', 1),
    _fila(2, 'Dormir', 1),
    _fila(3, 'Beber agua', 1, activo: false), // pausado: cuenta
    _fila(4, 'Barrer', 2),
    _fila(5, 'Meditar', 4),
  ];

  group('ordenarCategorias', () {
    test('de más a menos hábitos, empate por nombre sin tilde, 0 al final', () {
      final r = ordenarCategorias(
        categorias,
        resumen,
        (c) => c['nombre'] as String,
      );
      expect(r.map((e) => e.c['nombre']), [
        'Salud',
        'Ánimo',
        'Casa',
        'Deporte',
        'Estudio',
      ]);
      expect(r.map((e) => e.n), [3, 1, 1, 0, 0]);
    });
  });

  group('Hábitos: fila de categorías', () {
    final resumenOriginal = HabitosScreen.cargarResumen;
    final categoriasOriginal = HabitosScreen.cargarCategorias;

    setUp(() {
      HabitosScreen.cargarResumen = (_) async => resumen;
      HabitosScreen.cargarCategorias = (_) async => categorias;
    });

    tearDown(() {
      HabitosScreen.cargarResumen = resumenOriginal;
      HabitosScreen.cargarCategorias = categoriasOriginal;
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
          home: const HabitosScreen(usuarioId: 7),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('orden, «Todas» primera, «+» última y número en la etiqueta', (
      tester,
    ) async {
      await montar(tester);
      final l = await AppLocalizations.delegate.load(const Locale('es'));

      final etiquetas = [
        find.text(l.habitosTodas),
        find.text('💪 Salud · 3'),
        find.text('🙂 Ánimo · 1'),
        find.text('🏠 Casa · 1'),
        find.text('🏃 Deporte'),
        find.text('📚 Estudio'),
        find.descendant(
          of: find.byType(ActionChip),
          matching: find.byIcon(LucideIcons.plus),
        ),
      ];
      for (final f in etiquetas) {
        expect(f, findsOneWidget);
      }
      final xs = [for (final f in etiquetas) tester.getTopLeft(f).dx];
      for (var i = 1; i < xs.length; i++) {
        expect(xs[i], greaterThan(xs[i - 1]));
      }
      expect(find.textContaining('Deporte ·'), findsNothing);
      expect(find.textContaining('Estudio ·'), findsNothing);
    });

    testWidgets('pulsar «💪 Salud · 3» filtra a los hábitos de Salud', (
      tester,
    ) async {
      await montar(tester);
      expect(find.text('Barrer'), findsOneWidget);

      await tester.tap(find.text('💪 Salud · 3'));
      await tester.pumpAndSettle();

      expect(find.text('Correr'), findsOneWidget);
      expect(find.text('Dormir'), findsOneWidget);
      expect(find.text('Beber agua'), findsOneWidget);
      expect(find.text('Barrer'), findsNothing);
      expect(find.text('Meditar'), findsNothing);
    });
  });
}
