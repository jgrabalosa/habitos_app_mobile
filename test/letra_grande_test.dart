import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/models/habito.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:habitos_app_mobile/screens/habito_detalle_screen.dart';
import 'package:habitos_app_mobile/screens/habito_screen.dart';
import 'package:habitos_app_mobile/screens/habitos_screen.dart';
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:habitos_app_mobile/widgets/cabecera_otro_dia.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-197 (D-107, regla 10): con la letra del sistema al máximo (2,0) ninguna
/// pantalla de Habits se desborda ni se pisa. Lo que no cabe baja de línea o se
/// corta con «…»; la letra no se encoge.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  const nombreLargo = 'Meditar veinte minutos cada mañana antes de desayunar';
  const identidades = ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE'];

  final identidadInicial = identidadEquipadaNotifier.value;
  final usuarioOriginal = DashboardScreen.cargarUsuario;
  final hoyOriginal = DashboardScreen.cargarHoy;
  final resumenOriginal = HabitosScreen.cargarResumen;
  final categoriasOriginal = HabitosScreen.cargarCategorias;
  final detalleOriginal = HabitoDetalleScreen.cargarDetalle;
  final categoriasFormOriginal = HabitoScreen.cargarCategorias;
  final programadoOriginal = HabitoScreen.cargarObjetivoProgramado;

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
    aplicarIdentidadEquipada(identidadInicial.codigo);
    DashboardScreen.cargarUsuario = usuarioOriginal;
    DashboardScreen.cargarHoy = hoyOriginal;
    HabitosScreen.cargarResumen = resumenOriginal;
    HabitosScreen.cargarCategorias = categoriasOriginal;
    HabitoDetalleScreen.cargarDetalle = detalleOriginal;
    HabitoScreen.cargarCategorias = categoriasFormOriginal;
    HabitoScreen.cargarObjetivoProgramado = programadoOriginal;
  });

  Widget app(Widget home) => MaterialApp(
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    locale: const Locale('es'),
    localizationsDelegates: [
      ...AppLocalizations.localizationsDelegates,
      ...NordayCoreLocalizations.localizationsDelegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(2.0)),
      child: child!,
    ),
    home: home,
  );

  void pantalla360(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> esperar(WidgetTester tester, [int n = 8]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Map<String, dynamic> habitoJson(
    int id,
    String frecuencia, {
    bool activo = true,
    int meta = 1,
    String? diasSemana,
    int? categoriaId,
  }) => {
    'habitoId': id,
    'nombre': nombreLargo,
    'frecuencia': frecuencia,
    'meta': meta,
    'activo': activo,
    'diasSemana': ?diasSemana,
    'categoriaId': ?categoriaId,
  };

  Map<String, dynamic> filaHoy(int id, String frecuencia, int meta) => {
    'habito': habitoJson(id, frecuencia, meta: meta),
    'completados': 0,
    'meta': meta,
    'hecho': false,
    'completadoEnFecha': false,
    'ritmoNivel': 2,
    'fechasCompletadas': <String>[],
  };

  Map<String, dynamic> hoyJson(String fecha) => {
    'fecha': fecha,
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
      'habitos': [filaHoy(1, 'DIARIO', 1)],
    },
    'deLaSemana': {
      'hechos': 0,
      'total': 1,
      'habitos': [filaHoy(2, 'SEMANAL', 3)],
    },
    'logrosOtorgados': <String>[],
  };

  final categorias = [
    {
      'categoriaId': 1,
      'codigo': 'CAT_SALUD',
      'nombre': 'Salud y bienestar personal',
    },
    {
      'categoriaId': 2,
      'codigo': 'CAT_ESTUDIO',
      'nombre': 'Estudio y aprendizaje',
    },
  ];

  for (final tema in identidades) {
    group('a 2,0 en 360×800, $tema', () {
      setUp(() => aplicarIdentidadEquipada(tema));

      testWidgets('Hoy: sin desbordes y, en otro día, el mes no pisa «Hoy»', (
        tester,
      ) async {
        pantalla360(tester);
        DashboardScreen.cargarUsuario = () async => {'usuarioId': 7};
        DashboardScreen.cargarHoy = (int usuarioId, {String? fecha}) async =>
            hoyJson(fecha ?? '2026-11-15');
        await tester.pumpWidget(app(const Scaffold(body: DashboardScreen())));
        await esperar(tester);
        expect(tester.takeException(), isNull, reason: 'Hoy mirando hoy');

        await tester.tap(find.text('10').first);
        await esperar(tester);
        expect(tester.takeException(), isNull, reason: 'Hoy mirando otro día');

        final mes = tester.getRect(
          find.descendant(
            of: find.byType(CabeceraOtroDia),
            matching: find.textContaining('Noviembre'),
          ),
        );
        final boton = tester.getRect(
          find.descendant(
            of: find.byType(CabeceraOtroDia),
            matching: find.byType(FilledButton),
          ),
        );
        expect(
          mes.overlaps(boton),
          isFalse,
          reason: 'mes $mes, botón Hoy $boton',
        );
      });

      testWidgets('Hábitos: sin desbordes', (tester) async {
        pantalla360(tester);
        HabitosScreen.cargarResumen = (_) async => [
          {
            'habito': Habito.fromJson(habitoJson(1, 'DIARIO', categoriaId: 1)),
            'totalCompletados': 12,
          },
          {
            'habito': Habito.fromJson(
              habitoJson(
                2,
                'SEMANAL',
                activo: false,
                meta: 3,
                categoriaId: 2,
                diasSemana: '1,3,5',
              ),
            ),
            'totalCompletados': 4,
          },
        ];
        HabitosScreen.cargarCategorias = (_) async => categorias;
        await tester.pumpWidget(
          app(const Scaffold(body: HabitosScreen(usuarioId: 7))),
        );
        await esperar(tester);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Detalle: sin desbordes', (tester) async {
        pantalla360(tester);
        HabitoDetalleScreen.cargarDetalle = (id, {String? mes}) async => {
          'nombre': nombreLargo,
          'frecuencia': 'SEMANAL',
          'meta': 3,
          'totalCompletados': 1234,
          'completadosMesActual': 12,
          'ritmoNivel': 3,
          'ritmoTendencia': 'IGUAL',
          'heatmap': [
            {'fecha': '2026-12-01', 'veces': 0, 'completado': false},
          ],
          // Un registro con todo (D-126): estrellas, lo ganado en grande, dos
          // logros y una nota larga.
          'ultimosRegistros': <dynamic>[
            {
              'registroId': 1,
              'fecha': '2026-12-01',
              'completado': true,
              'valoracion': 5,
              'nota': nombreLargo,
              'monedas': 999,
              'xp': 99,
              'logros': ['MASCOTA_CRIA', 'RACHA_3'],
            },
          ],
        };
        await tester.pumpWidget(
          app(
            const HabitoDetalleScreen(
              habitoId: 1,
              usuarioId: 7,
              nombre: nombreLargo,
            ),
          ),
        );
        await tester.pump();
        await esperar(tester, 4);
        expect(tester.takeException(), isNull);
      });

      for (final edicion in [false, true]) {
        testWidgets('Formulario (${edicion ? 'edición' : 'alta'}): sin '
            'desbordes', (tester) async {
          pantalla360(tester);
          HabitoScreen.cargarCategorias = (_) async => categorias;
          HabitoScreen.cargarObjetivoProgramado = (_) async => null;
          await tester.pumpWidget(
            app(
              HabitoScreen(
                usuarioId: 7,
                habito: edicion
                    ? Habito.fromJson(
                        habitoJson(
                          1,
                          'SEMANAL',
                          meta: 3,
                          diasSemana: '1,3,5',
                          categoriaId: 1,
                        ),
                      )
                    : null,
              ),
            ),
          );
          await esperar(tester, 4);
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('Menú: sin desbordes y el panel cabe en la pantalla', (
        tester,
      ) async {
        pantalla360(tester);
        await tester.pumpWidget(
          app(
            Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => mostrarMenuShell(
                      context,
                      usuarioId: 1,
                      alCerrarSesion: () {},
                      esInvitado: true,
                    ),
                    child: const Text('menú'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('menú'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final panel = tester.getRect(
          find.byKey(const Key('panel_menu_norday')),
        );
        expect(panel.left, greaterThanOrEqualTo(0));
        expect(panel.right, lessThanOrEqualTo(360));
      });
    });
  }
}
