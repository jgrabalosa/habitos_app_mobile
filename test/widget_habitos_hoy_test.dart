import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/models/hoy.dart';
import 'package:habitos_app_mobile/screens/dashboard_logica.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Los hábitos de hoy que Habits publica para el widget 4×2 de Nori (T-166):
/// nombre y si está hecho, en el orden de la pantalla de Hoy.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Map<String, dynamic> fila(int id, String nombre, {required bool hecho}) => {
    'habito': {
      'habitoId': id,
      'nombre': nombre,
      'frecuencia': 'DIARIO',
      'meta': 1,
      'activo': true,
    },
    'completados': hecho ? 1 : 0,
    'meta': 1,
    'hecho': hecho,
    'completadoEnFecha': hecho,
    'ritmoNivel': 2,
    'fechasCompletadas': hecho ? ['2026-11-15'] : <String>[],
  };

  test('habitosParaElWidget: pendientes primero, luego hechos', () {
    final filas = [
      FilaHoy.fromJson(fila(1, 'Beber agua', hecho: true)),
      FilaHoy.fromJson(fila(2, 'Leer', hecho: false)),
      FilaHoy.fromJson(fila(3, 'Correr', hecho: false)),
    ];
    expect(habitosParaElWidget(filas), const [
      HabitoDelDia(nombre: 'Leer', hecho: false),
      HabitoDelDia(nombre: 'Correr', hecho: false),
      HabitoDelDia(nombre: 'Beber agua', hecho: true),
    ]);
  });

  test('habitosParaElWidget: sin filas, lista vacía', () {
    expect(habitosParaElWidget(const []), isEmpty);
  });

  group('en la pantalla Hoy', () {
    final usuarioOriginal = DashboardScreen.cargarUsuario;
    final hoyOriginal = DashboardScreen.cargarHoy;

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
        'avance': 0.5,
        'ritmoNivel': null,
        'delDia': {
          'hechos': 1,
          'total': 2,
          'habitos': [
            fila(1, 'Beber agua', hecho: true),
            fila(2, 'Leer', hecho: false),
          ],
        },
        'deLaSemana': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
        'logrosOtorgados': <String>[],
      };
    });

    tearDown(() {
      DashboardScreen.cargarUsuario = usuarioOriginal;
      DashboardScreen.cargarHoy = hoyOriginal;
      limpiarProgresoDia();
    });

    testWidgets('publica los hábitos de hoy con su marca', (tester) async {
      tester.view.physicalSize = const Size(1080, 4000);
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
          home: const Scaffold(body: DashboardScreen()),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(progresoDiaNotifier.value.habitos, const [
        HabitoDelDia(nombre: 'Leer', hecho: false),
        HabitoDelDia(nombre: 'Beber agua', hecho: true),
      ]);
      expect(progresoDiaNotifier.value.hechos, 1);
      expect(progresoDiaNotifier.value.total, 2);
    });
  });
}
