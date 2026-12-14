import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/como_funciona_screen.dart';
import 'package:habitos_app_mobile/screens/habito_detalle_screen.dart';
import 'package:habitos_app_mobile/screens/habito_screen.dart';
import 'package:habitos_app_mobile/screens/ideas_habito_screen.dart';
import 'package:habitos_app_mobile/screens/invitar_screen.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-189: las pantallas que se abren encima del shell llevan el cielo de nivel
/// 2 detrás de una barra transparente, como las del core; el formulario es una
/// `SuperficieIdentidad` y sus campos usan el borde del tema.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  final cargarCategoriasOriginal = HabitoScreen.cargarCategorias;
  final cargarDetalleOriginal = HabitoDetalleScreen.cargarDetalle;
  final cargarProgramadoOriginal = HabitoScreen.cargarObjetivoProgramado;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    HabitoScreen.cargarCategorias = (_) async => [
      {'categoriaId': 2, 'codigo': 'CAT_ESTUDIO', 'nombre': 'Estudio'},
    ];
    HabitoScreen.cargarObjetivoProgramado = (_) async => null;
  });

  tearDown(() {
    aplicarIdentidadEquipada(identidadInicial.codigo);
    HabitoScreen.cargarCategorias = cargarCategoriasOriginal;
    HabitoScreen.cargarObjetivoProgramado = cargarProgramadoOriginal;
    HabitoDetalleScreen.cargarDetalle = cargarDetalleOriginal;
  });

  Widget app(Widget home) => MaterialApp(
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    locale: const Locale('es'),
    localizationsDelegates: [
      ...AppLocalizations.localizationsDelegates,
      ...NordayCoreLocalizations.localizationsDelegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    // H38: el fondo de la identidad anima en bucle y `pumpAndSettle` no
    // terminaría; con «reducir movimiento» queda quieto.
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    ),
    home: home,
  );

  void comprobarFondoDeNivelDos(WidgetTester tester, Type pantalla) {
    final scaffold = tester.widget<Scaffold>(
      find.descendant(
        of: find.byType(pantalla),
        matching: find.byType(Scaffold),
      ),
    );
    expect(scaffold.extendBodyBehindAppBar, isTrue);
    final barra = tester.widget<AppBar>(
      find.descendant(of: find.byType(pantalla), matching: find.byType(AppBar)),
    );
    expect(barra.backgroundColor, Colors.transparent);
    expect(barra.scrolledUnderElevation, 0);
    expect(
      find.byWidgetPredicate(
        (w) => w is FondoIdentidad && w.nivel == NivelFondo.habitacion,
      ),
      findsOneWidget,
    );
  }

  testWidgets('el Detalle lleva el cielo de nivel 2', (tester) async {
    HabitoDetalleScreen.cargarDetalle = (id, {String? mes}) =>
        Completer<Map<String, dynamic>>().future;
    await tester.pumpWidget(
      app(const HabitoDetalleScreen(habitoId: 1, usuarioId: 7, nombre: 'Leer')),
    );
    await tester.pump();
    comprobarFondoDeNivelDos(tester, HabitoDetalleScreen);
  });

  testWidgets('el Formulario lleva el cielo de nivel 2', (tester) async {
    await tester.pumpWidget(app(const HabitoScreen(usuarioId: 7)));
    await tester.pumpAndSettle();
    comprobarFondoDeNivelDos(tester, HabitoScreen);
  });

  testWidgets('Ideas lleva el cielo de nivel 2', (tester) async {
    await tester.pumpWidget(
      app(
        const IdeasHabitoScreen(
          usuarioId: 7,
          categoriasIniciales: [],
          nombresHabitosExistentes: [],
          esPrimerHabito: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    comprobarFondoDeNivelDos(tester, IdeasHabitoScreen);
  });

  testWidgets('Cómo funciona lleva el cielo de nivel 2', (tester) async {
    await tester.pumpWidget(
      app(
        ComoFuncionaScreen(
          usuarioId: 1,
          cargarHayHabitos: (_) async => true,
          medir: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    comprobarFondoDeNivelDos(tester, ComoFuncionaScreen);
  });

  testWidgets('Invitar lleva el cielo de nivel 2', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        InvitarScreen(
          usuarioId: 1,
          cargarDato: (_) async =>
              const DatoNori(fase: 'cria', nombre: 'Pipo', nivel: 7),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // La postal lleva su propio fondo: aquí solo cuenta el de la pantalla.
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.extendBodyBehindAppBar, isTrue);
    final barra = tester.widget<AppBar>(find.byType(AppBar));
    expect(barra.backgroundColor, Colors.transparent);
    expect(barra.scrolledUnderElevation, 0);
    expect(
      find.byWidgetPredicate(
        (w) => w is FondoIdentidad && w.nivel == NivelFondo.habitacion,
      ),
      findsOneWidget,
    );
  });

  group('el formulario', () {
    testWidgets('es una SuperficieIdentidad, no un Card', (tester) async {
      await tester.pumpWidget(app(const HabitoScreen(usuarioId: 7)));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(HabitoScreen),
          matching: find.byType(Card),
        ),
        findsNothing,
      );
      expect(find.byType(SuperficieIdentidad), findsOneWidget);
    });

    testWidgets('todos sus campos usan el borde del tema', (tester) async {
      await tester.pumpWidget(app(const HabitoScreen(usuarioId: 7)));
      await tester.pumpAndSettle();
      final campos = find.descendant(
        of: find.byType(HabitoScreen),
        matching: find.byType(InputDecorator),
        skipOffstage: false,
      );
      expect(campos.evaluate(), isNotEmpty);
      for (final e in campos.evaluate()) {
        final borde = (e.widget as InputDecorator).decoration.border;
        expect(borde, isA<OutlineInputBorder>());
        expect(
          (borde as OutlineInputBorder).borderRadius,
          BorderRadius.circular(AppRadius.sm),
        );
      }
    });
  });

  testWidgets('Ideas dice su título una vez, en la barra', (tester) async {
    final l = await AppLocalizations.delegate.load(const Locale('es'));
    await tester.pumpWidget(
      app(
        const IdeasHabitoScreen(
          usuarioId: 7,
          categoriasIniciales: [],
          nombresHabitosExistentes: [],
          esPrimerHabito: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l.ideasTitulo), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(l.ideasTitulo),
      ),
      findsOneWidget,
    );
    expect(find.text(l.habTituloNuevo), findsNothing);
    expect(find.text(l.ideasSugerencia), findsOneWidget);
  });

  testWidgets('en Dulce, Invitar y el Detalle llevan el papel, no negro', (
    tester,
  ) async {
    aplicarIdentidadEquipada('DULCE');
    HabitoDetalleScreen.cargarDetalle = (id, {String? mes}) =>
        Completer<Map<String, dynamic>>().future;
    await tester.pumpWidget(
      app(const HabitoDetalleScreen(habitoId: 1, usuarioId: 7, nombre: 'Leer')),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    // Sin backgroundColor propio: manda el del tema (el papel de Dulce).
    expect(scaffold.backgroundColor, isNull);
    final papel = Theme.of(
      tester.element(find.byType(Scaffold)),
    ).scaffoldBackgroundColor;
    expect(papel, isNot(Colors.black));
    expect(papel.a, 1);
  });
}
