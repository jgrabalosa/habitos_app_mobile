import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/models/habito.dart';
import 'package:habitos_app_mobile/models/hoy.dart';
import 'package:habitos_app_mobile/models/iconos_habito.dart';
import 'package:habitos_app_mobile/models/semana_pasada.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:habitos_app_mobile/screens/habito_detalle_screen.dart';
import 'package:habitos_app_mobile/screens/habitos_screen.dart';
import 'package:habitos_app_mobile/widgets/panel_ritmo.dart';
import 'package:habitos_app_mobile/widgets/tarjeta_semana.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-195a (D-107, reglas 3 y 9): el acento como texto va en su variante de
/// texto, cada estilo de letra en su papel, el orden sin oliva y un solo icono
/// de hábito.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  final usuarioOriginal = DashboardScreen.cargarUsuario;
  final hoyOriginal = DashboardScreen.cargarHoy;
  final resumenOriginal = HabitosScreen.cargarResumen;
  final categoriasOriginal = HabitosScreen.cargarCategorias;
  final detalleOriginal = HabitoDetalleScreen.cargarDetalle;

  late AppLocalizations l;

  setUpAll(() async {
    await initializeDateFormatting();
  });

  setUp(() async {
    l = await AppLocalizations.delegate.load(const Locale('es'));
    SharedPreferences.setMockInitialValues({
      'mini_mascota_oculta': true,
      'detalle_habito_descubierto': true,
      'pista_vista_7_esta_semana': true,
      'pista_ultima_fecha_7': '2026-11-10',
      'pista_semana_vista_7': '2026-11-16',
    });
    HabitosScreen.cargarCategorias = (_) async => <dynamic>[];
  });

  tearDown(() {
    aplicarIdentidadEquipada(identidadInicial.codigo);
    DashboardScreen.cargarUsuario = usuarioOriginal;
    DashboardScreen.cargarHoy = hoyOriginal;
    HabitosScreen.cargarResumen = resumenOriginal;
    HabitosScreen.cargarCategorias = categoriasOriginal;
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

  Future<void> esperar(WidgetTester tester, [int n = 8]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  TokensContextuales tokensDe(WidgetTester tester) =>
      tokens(tester.element(find.byType(Scaffold).first));

  TextTheme temaDe(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).first)).textTheme;

  /// El color con el que se pinta de verdad un texto (el estilo ya fusionado).
  Color? colorDe(WidgetTester tester, Finder texto) {
    final rich = find.descendant(
      of: texto.first,
      matching: find.byType(RichText),
    );
    return tester.widget<RichText>(rich.first).text.style?.color;
  }

  /// El estilo de un `Text` tal como lo pidió el widget.
  TextStyle estiloDe(WidgetTester tester, Finder texto) =>
      tester.widget<Text>(texto.first).style!;

  void mismoRol(TextStyle? real, TextStyle? rol) {
    expect(real?.fontFamily, rol?.fontFamily);
    expect(real?.fontSize, rol?.fontSize);
    expect(real?.letterSpacing, rol?.letterSpacing);
  }

  Map<String, dynamic> filaJson() => {
    'habito': {
      'habitoId': 1,
      'nombre': 'Leer',
      'frecuencia': 'DIARIO',
      'meta': 1,
      'activo': true,
    },
    'completados': 0,
    'meta': 1,
    'hecho': false,
    'completadoEnFecha': false,
    'ritmoNivel': 3,
    'fechasCompletadas': <dynamic>[],
  };

  Map<String, dynamic> hoyJson() => {
    'fecha': '2026-11-16',
    'hoy': '2026-11-16',
    'dias': [
      for (var d = 16; d <= 22; d++) {'fecha': '2026-11-$d', 'avance': 0.0},
    ],
    'avance': 0.0,
    'ritmoNivel': 3,
    'ritmoTendencia': 'IGUAL',
    'delDia': {
      'hechos': 0,
      'total': 1,
      'habitos': [filaJson()],
    },
    'deLaSemana': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
    'logrosOtorgados': <String>[],
  };

  Future<void> montarHoy(WidgetTester tester) async {
    DashboardScreen.cargarUsuario = () async => {'usuarioId': 7};
    DashboardScreen.cargarHoy = (int usuarioId, {String? fecha}) async =>
        hoyJson();
    tester.view.physicalSize = const Size(1080, 4000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(const Scaffold(body: DashboardScreen())));
    await esperar(tester);
  }

  Future<void> abrirPanel(WidgetTester tester) async {
    final hoy = leerHoy(hoyJson());
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => mostrarPanelRitmo(context, hoy),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> filaHabitos(
    int id,
    String nombre, {
    required bool activo,
  }) => {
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
    HabitosScreen.cargarResumen = (_) async => [
      filaHabitos(1, 'Leer', activo: true),
      filaHabitos(2, 'Correr', activo: false),
    ];
    await tester.pumpWidget(app(const HabitosScreen(usuarioId: 7)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> montarDetalle(WidgetTester tester) async {
    HabitoDetalleScreen.cargarDetalle = (id, {String? mes}) async => {
      'nombre': 'Leer',
      'frecuencia': 'DIARIO',
      'meta': 1,
      'totalCompletados': 0,
      'completadosMesActual': 0,
      'ritmoNivel': 3,
      'ritmoTendencia': 'IGUAL',
      'heatmap': [
        {'fecha': '2026-12-01', 'veces': 0, 'completado': false},
      ],
      'ultimosRegistros': <dynamic>[],
    };
    await tester.pumpWidget(
      app(const HabitoDetalleScreen(habitoId: 1, usuarioId: 7, nombre: 'Leer')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  final semana = SemanaPasada.fromJson({
    'desde': '2026-11-16',
    'hasta': '2026-11-22',
    'hayActividad': true,
    'hechos': 9,
    'total': 12,
    'diasCompletos': 3,
    'semanales': [
      {
        'habitoId': 1,
        'nombre': 'Correr',
        'icono': 'dumbbell',
        'hechos': 3,
        'meta': 3,
        'completo': true,
      },
    ],
    'ritmoNivel': 4,
    'ritmoTendencia': 'SUBE',
  });

  Future<void> montarSemana(WidgetTester tester) async {
    await tester.pumpWidget(
      app(
        Scaffold(
          body: SingleChildScrollView(child: TarjetaSemanaContenido(semana)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  // ── a. El acento como texto ──────────────────────────────────────────────
  group('el acento como texto, en Dulce', () {
    setUp(() => aplicarIdentidadEquipada('TEMA_DULCE'));

    testWidgets('Hoy: la palabra del ritmo va en pointsText', (tester) async {
      await montarHoy(tester);
      final t = tokensDe(tester);
      expect(t.pointsText, isNot(t.points));
      final palabra = find.text(palabraRitmo(l, 3));
      expect(palabra, findsOneWidget);
      expect(colorDe(tester, palabra), t.pointsText);
    });

    testWidgets('el panel del ritmo: la palabra va en pointsText', (
      tester,
    ) async {
      await abrirPanel(tester);
      final t = tokensDe(tester);
      // La cabecera va primero; la de cada fila es de texto secundario.
      expect(colorDe(tester, find.text(palabraRitmo(l, 3))), t.pointsText);
    });

    testWidgets('la semana: «hiciste» y el ritmo van en pointsText', (
      tester,
    ) async {
      await montarSemana(tester);
      final t = tokensDe(tester);
      expect(colorDe(tester, find.text(l.semanaHiciste(9, 12))), t.pointsText);
      expect(
        colorDe(tester, find.text(l.semanaRitmo(palabraRitmo(l, 4)))),
        t.pointsText,
      );
    });

    testWidgets('el ritmo del Detalle va en pointsText', (tester) async {
      await montarDetalle(tester);
      final t = tokensDe(tester);
      expect(colorDe(tester, find.text(palabraRitmo(l, 3))), t.pointsText);
    });

    testWidgets('Hábitos: el chip elegido y «En pausa» van en successText', (
      tester,
    ) async {
      await montarHabitos(tester);
      final t = tokensDe(tester);
      expect(t.successText, isNot(t.primary));
      expect(colorDe(tester, find.text(l.habitosTodas)), t.successText);
      expect(colorDe(tester, find.text(l.pausaEnPausa)), t.successText);
    });
  });

  // T-252: lo semanal, con `semanal` (en Neotokyo+, rosa; el cian es de lo hecho).
  testWidgets('Neotokyo+: «Esta semana» de Hoy lleva el acento rosa', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
    final semanal = filaJson();
    (semanal['habito'] as Map<String, dynamic>)['frecuencia'] = 'SEMANAL';
    final json = hoyJson();
    json['deLaSemana'] = {
      'hechos': 0,
      'total': 1,
      'habitos': [semanal],
    };
    DashboardScreen.cargarUsuario = () async => {'usuarioId': 7};
    DashboardScreen.cargarHoy = (int usuarioId, {String? fecha}) async => json;
    tester.view.physicalSize = const Size(1080, 4000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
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
    await esperar(tester);
    final titulo = find.text(l.dashFlexiblesTitulo.toUpperCase());
    expect(titulo, findsOneWidget);
    expect(colorDe(tester, titulo), const Color(0xFFFF2E88));
    expect(colorDe(tester, titulo), tokensDe(tester).semanalText);
  });

  // ── b. La letra en su papel ──────────────────────────────────────────────
  group('la letra en su papel', () {
    testWidgets('Detalle: el título del AppBar es headlineSmall', (
      tester,
    ) async {
      await montarDetalle(tester);
      mismoRol(
        estiloDe(tester, find.text('Leer')),
        temaDe(tester).headlineSmall,
      );
    });

    testWidgets('Detalle: «Ritmo de este hábito» es un Antetitulo', (
      tester,
    ) async {
      await montarDetalle(tester);
      final antetitulo = find.text(l.detRitmoTitulo.toUpperCase());
      expect(antetitulo, findsOneWidget);
      // H38: el rol, con la firma de la identidad equipada encima.
      mismoRol(
        estiloDe(tester, antetitulo),
        estiloTituloFirma(
          tester.element(find.byType(Scaffold).first),
          temaDe(tester).titleSmall,
        ),
      );
    });

    testWidgets('el panel del ritmo: antetítulo en titleSmall y los nombres '
        'en titleMedium', (tester) async {
      await abrirPanel(tester);
      final antetitulo = find.text(l.ritmoDeDondeSale.toUpperCase());
      expect(antetitulo, findsOneWidget);
      mismoRol(
        estiloDe(tester, antetitulo),
        estiloTituloFirma(
          tester.element(find.byType(Scaffold).first),
          temaDe(tester).titleSmall,
        ),
      );
      mismoRol(estiloDe(tester, find.text('Leer')), temaDe(tester).titleMedium);
    });

    testWidgets('la semana: antetítulo en titleSmall y nombre en titleMedium', (
      tester,
    ) async {
      await montarSemana(tester);
      final antetitulo = find.text(l.semanaSemanalesTitulo.toUpperCase());
      expect(antetitulo, findsOneWidget);
      mismoRol(estiloDe(tester, antetitulo), temaDe(tester).titleSmall);
      mismoRol(
        estiloDe(tester, find.text('Correr')),
        temaDe(tester).titleMedium,
      );
    });

    test(
      'los antetítulos de los .arb van en texto normal, no en mayúsculas',
      () {
        for (final idioma in ['es', 'en', 'pt']) {
          final arb = File('lib/l10n/app_$idioma.arb').readAsStringSync();
          for (final clave in ['detRitmoTitulo', 'ritmoDeDondeSale']) {
            final valor = RegExp(
              '"$clave": "([^"]*)"',
            ).firstMatch(arb)!.group(1)!;
            expect(
              valor,
              isNot(valor.toUpperCase()),
              reason: '$clave en $idioma',
            );
          }
        }
      },
    );
  });

  // ── c. El orden, sin el oliva ────────────────────────────────────────────
  for (final codigo in [
    'TEMA_PROFUNDIDAD',
    'TEMA_NEOTOKYO_PLUS',
    'TEMA_DULCE',
  ]) {
    testWidgets('Hábitos, $codigo: el orden elegido no es el oliva de Material '
        'y su texto va en successText', (tester) async {
      aplicarIdentidadEquipada(codigo);
      await montarHabitos(tester);
      final t = tokensDe(tester);
      final elegido = find.text(l.habitosOrdenRecientes);
      final oliva = Theme.of(
        tester.element(elegido),
      ).colorScheme.secondaryContainer;

      expect(colorDe(tester, elegido), t.successText);
      final fondos = find
          .ancestor(of: elegido, matching: find.byType(Material))
          .evaluate()
          .map((e) => (e.widget as Material).color);
      expect(fondos, isNot(contains(oliva)));
    });
  }

  // ── d. Un solo icono de hábito ───────────────────────────────────────────
  group('el icono del hábito mide 20 y va en textMuted', () {
    void comprobar(WidgetTester tester, IconData icono) {
      final iconos = find.byWidgetPredicate(
        (w) => w is Icon && w.icon == icono,
      );
      expect(iconos, findsWidgets);
      final i = tester.widget<Icon>(iconos.first);
      expect(i.size, 20);
      expect(i.color, tokensDe(tester).textMuted);
    }

    testWidgets('Hoy', (tester) async {
      await montarHoy(tester);
      comprobar(tester, iconoDeHabito(null));
    });

    testWidgets('Hábitos', (tester) async {
      await montarHabitos(tester);
      comprobar(tester, iconoDeHabito(null));
    });

    testWidgets('el AppBar del Detalle', (tester) async {
      await montarDetalle(tester);
      comprobar(tester, iconoDeHabito(null));
    });

    testWidgets('la semana', (tester) async {
      await montarSemana(tester);
      comprobar(tester, iconoDeHabito('dumbbell'));
    });
  });

  // ── e. Nada de tamaños a mano ────────────────────────────────────────────
  test('lib/ no tiene tamanoLectura( y el único fontSize: es el del emoji', () {
    // `hoja_categoria.dart` pinta un emoji a 24: es un emoji, no un texto.
    const listaBlanca = {'lib/widgets/hoja_categoria.dart'};
    final dart = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.contains('app_localizations'));
    for (final f in dart) {
      final texto = f.readAsStringSync();
      expect(texto, isNot(contains('tamanoLectura(')), reason: f.path);
      if (!listaBlanca.contains(f.path)) {
        expect(texto, isNot(contains('fontSize:')), reason: f.path);
      }
    }
    expect(
      'fontSize:'
          .allMatches(
            File('lib/widgets/hoja_categoria.dart').readAsStringSync(),
          )
          .length,
      1,
    );
  });
}
