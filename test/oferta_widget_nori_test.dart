import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:habitos_app_mobile/models/semana_pasada.dart';
import 'package:habitos_app_mobile/services/fase_nori.dart';
import 'package:habitos_app_mobile/services/oferta_widget_nori.dart';
import 'package:habitos_app_mobile/widgets/panel_minutos.dart';
import 'package:habitos_app_mobile/widgets/tarjeta_semana.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La oferta del widget de Nori (T-009g): el Menú siempre; tras el primer
/// cierre del día una vez y con una sola hoja por cierre; y el enlace de la
/// tarjeta de la semana, una vez. A quien ya tiene el widget, no.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final usuarioOriginal = DashboardScreen.cargarUsuario;
  final hoyOriginal = DashboardScreen.cargarHoy;
  final eventoOriginal = DashboardScreen.registrarResenaPedida;
  final invitadoOriginal = DashboardScreen.esInvitado;
  final guardaOriginal = DashboardScreen.mostrarGuardaANori;
  final completarOriginal = PanelMinutos.completar;
  final registrosOriginal = PanelMinutos.registros;
  final medirOriginal = TarjetaSemana.medir;
  final obtenerSemanaOriginal = TarjetaSemana.obtener;
  final ahoraOriginal = TarjetaSemana.ahora;

  late NordayCoreLocalizations c;
  late List<({String origen, bool conAhoraNo})> hojas;
  late List<String> guardas;
  late bool tieneWidget;
  var minutosEnviados = 0;

  /// Hoja falsa: anota el origen y vuelve al instante, como si la cerraran.
  Future<ResultadoHojaWidget> hojaFalsa(
    BuildContext context, {
    required String origen,
    bool conAhoraNo = false,
  }) async {
    hojas.add((origen: origen, conAhoraNo: conAhoraNo));
    return ResultadoHojaWidget.cerrada;
  }

  setUpAll(() async {
    await initializeDateFormatting();
    c = await NordayCoreLocalizations.delegate.load(const Locale('es'));
  });

  setUp(() {
    hojas = [];
    guardas = [];
    tieneWidget = false;
    minutosEnviados = 0;
    OfertaWidgetNori.tieneWidget = () async => tieneWidget;
    OfertaWidgetNori.mostrarHoja = hojaFalsa;
    DashboardScreen.cargarUsuario = () async => {'usuarioId': 7};
    DashboardScreen.cargarHoy = _hoyDelServidor(() => minutosEnviados);
    ValoracionPlay.solicitar = () async {};
    DashboardScreen.registrarResenaPedida = (_) async {};
    DashboardScreen.esInvitado = () async => false;
    DashboardScreen.mostrarGuardaANori = (context, origen) async {
      guardas.add(origen);
      return null;
    };
    PanelMinutos.registros = (_) async => const [];
    PanelMinutos.completar =
        (
          int habitoId, {
          String? fecha,
          int? minutos,
          String? clave,
          String? origen,
        }) async {
          minutosEnviados += minutos ?? 0;
          return {'logros': <String>[], 'puntosGanados': 0};
        };
    FaseNori.leerMascota = (_) async => {'fase': 'CRIA'};
    TarjetaSemana.medir = () async {};
    TarjetaSemana.obtener = (_) async => _semanaPasada;
    TarjetaSemana.ahora = () => DateTime(2026, 11, 23);
    SharedPreferences.setMockInitialValues({
      'mini_mascota_oculta': true,
      'detalle_habito_descubierto': true,
    });
  });

  tearDown(() {
    FaseNori.reiniciarParaTest();
    faseMascotaNotifier.value = null;
    OfertaWidgetNori.reiniciarParaTest();
    DashboardScreen.cargarUsuario = usuarioOriginal;
    DashboardScreen.cargarHoy = hoyOriginal;
    ValoracionPlay.solicitar = () async {};
    DashboardScreen.registrarResenaPedida = eventoOriginal;
    DashboardScreen.esInvitado = invitadoOriginal;
    DashboardScreen.mostrarGuardaANori = guardaOriginal;
    PanelMinutos.completar = completarOriginal;
    PanelMinutos.registros = registrosOriginal;
    TarjetaSemana.medir = medirOriginal;
    TarjetaSemana.obtener = obtenerSemanaOriginal;
    TarjetaSemana.ahora = ahoraOriginal;
  });

  // ── El Menú ─────────────────────────────────────────────

  testWidgets('el Menú tiene «Nori en tu pantalla de inicio» y abre la hoja '
      'con origen menu, sin «Ahora no»', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        locale: const Locale('es'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...NordayCoreLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => mostrarMenuShell(
                  context,
                  usuarioId: 1,
                  alCerrarSesion: () {},
                  esInvitado: false,
                ),
                child: const Text('menú'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('menú'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Widget de Nori'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(hojas, [(origen: 'menu', conAhoraNo: false)]);
  });

  testWidgets('el Menú dice «Widget de Nori», no el título largo de la hoja', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        locale: const Locale('es'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...NordayCoreLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => mostrarMenuShell(
                  context,
                  usuarioId: 1,
                  alCerrarSesion: () {},
                  esInvitado: false,
                ),
                child: const Text('menú'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('menú'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Widget de Nori'), findsOneWidget);
    expect(find.text(c.hojaWidgetTitulo), findsNothing);
  });

  test('menuWidgetNori en los tres idiomas', () async {
    final es = await AppLocalizations.delegate.load(const Locale('es'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final pt = await AppLocalizations.delegate.load(const Locale('pt'));
    expect(es.menuWidgetNori, 'Widget de Nori');
    expect(en.menuWidgetNori, 'Nori widget');
    expect(pt.menuWidgetNori, 'Widget do Nori');
  });

  // ── Tras el primer cierre del día ───────────────────────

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
        home: const Scaffold(body: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// La ceremonia del cierre no se asienta: se avanza el reloj a pasos.
  Future<void> avanzar(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  /// Deja el día hecho y corre la secuencia del cierre.
  Future<void> completarElDia(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(RegExp('Sumar minutos a Leer')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Completar ·'));
    await avanzar(tester);
  }

  /// [diasUso] ya contados antes de hoy.
  void prefs({
    required int diasUso,
    bool pendienteResena = false,
    Map<String, Object> extra = const {},
  }) {
    SharedPreferences.setMockInitialValues({
      'mini_mascota_oculta': true,
      'detalle_habito_descubierto': true,
      'resena_dias_uso': diasUso,
      'resena_ultima_fecha': '2000-01-01',
      if (pendienteResena) 'resena_pendiente': true,
      ...extra,
    });
  }

  testWidgets('primer cierre sin otra hoja: sale la del widget con cierre_dia '
      'y ahora no, y se marca', (tester) async {
    // Sin otra hoja: la valoración de Play ya se pidió en este móvil (si no,
    // saldría ella en este cierre, D-132).
    prefs(diasUso: 5, extra: {ValoracionPlay.claveHecha: true});
    await montar(tester);
    await completarElDia(tester);

    expect(hojas, [(origen: 'cierre_dia', conAhoraNo: true)]);
    final sp = await SharedPreferences.getInstance();
    expect(sp.getBool(OfertaWidgetNori.claveCierre), isTrue);
  });

  testWidgets('con la marca puesta, en el cierre no sale nada', (tester) async {
    prefs(diasUso: 5, extra: {OfertaWidgetNori.claveCierre: true});
    await montar(tester);
    await completarElDia(tester);

    expect(hojas, isEmpty);
  });

  testWidgets('si en ese cierre ya sale la reseña, la del widget espera y no '
      'se marca', (tester) async {
    prefs(diasUso: 5, pendienteResena: true);
    await montar(tester);
    await completarElDia(tester);

    expect(hojas, isEmpty);
    final sp = await SharedPreferences.getInstance();
    expect(sp.containsKey(OfertaWidgetNori.claveCierre), isFalse);
  });

  testWidgets('si en ese cierre sale la del primer día de un invitado, la del '
      'widget espera y no se marca', (tester) async {
    DashboardScreen.esInvitado = () async => true;
    prefs(diasUso: 5, extra: {'muro_huevo_visto': true});
    await montar(tester);
    await completarElDia(tester);

    expect(guardas, ['primer_dia']);
    expect(hojas, isEmpty);
    final sp = await SharedPreferences.getInstance();
    expect(sp.containsKey(OfertaWidgetNori.claveCierre), isFalse);
  });

  testWidgets('con el widget ya añadido, el cierre no ofrece nada', (
    tester,
  ) async {
    tieneWidget = true;
    prefs(diasUso: 5);
    await montar(tester);
    await completarElDia(tester);

    expect(hojas, isEmpty);
    final sp = await SharedPreferences.getInstance();
    expect(sp.containsKey(OfertaWidgetNori.claveCierre), isFalse);
  });

  // ── El enlace de la tarjeta de la semana ────────────────

  testWidgets('la tarjeta del lunes enseña el enlace una vez y abre la hoja '
      'con origen semana, con ahora no', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...NordayCoreLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    TarjetaSemana.mostrarSiToca(context, usuarioId: 7),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final enlace = find.text(c.hojaWidgetTitulo);
    expect(enlace, findsOneWidget);
    await tester.tap(enlace);
    await tester.pump(const Duration(milliseconds: 300));

    expect(hojas, [(origen: 'semana', conAhoraNo: true)]);
    final sp = await SharedPreferences.getInstance();
    expect(sp.getBool(OfertaWidgetNori.claveSemana), isTrue);
    expect(find.text(c.hojaWidgetTitulo), findsNothing);
  });

  testWidgets('con el enlace ya abierto antes, la tarjeta no lo enseña', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      OfertaWidgetNori.claveSemana: true,
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...NordayCoreLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: TarjetaSemanaContenido(_semanaPasadaModelo)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(c.hojaWidgetTitulo), findsNothing);
  });
}

// ── Datos de prueba ───────────────────────────────────────

final Map<String, dynamic> _semanaPasada = {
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
    {
      'habitoId': 2,
      'nombre': 'Leer',
      'icono': 'book-open',
      'hechos': 1,
      'meta': 4,
      'completo': false,
    },
  ],
  'ritmoNivel': 4,
  'ritmoTendencia': 'SUBE',
  'masSube': {
    'habitoId': 1,
    'nombre': 'Correr',
    'nivelAntes': 2,
    'nivelAhora': 4,
  },
};

final SemanaPasada _semanaPasadaModelo = SemanaPasada.fromJson(_semanaPasada);

/// `/hoy` con un hábito de minutos a 20 de 30, como en el test del cierre.
Future<Map<String, dynamic>> Function(int, {String? fecha}) _hoyDelServidor(
  int Function() minutosEnviados,
) {
  return (int usuarioId, {String? fecha}) async {
    final hechos = 20 + minutosEnviados();
    final completo = hechos >= 30;
    return {
      'fecha': '2026-11-15',
      'hoy': '2026-11-15',
      'dias': [
        for (var d = 9; d <= 15; d++)
          {'fecha': '2026-11-${d.toString().padLeft(2, '0')}', 'avance': 0.0},
      ],
      'avance': completo ? 1.0 : 0.66,
      'ritmoNivel': null,
      'delDia': {
        'hechos': completo ? 1 : 0,
        'total': 1,
        'habitos': [
          {
            'habito': {
              'habitoId': 1,
              'nombre': 'Leer',
              'frecuencia': 'DIARIO',
              'meta': 1,
              'activo': true,
              'unidad': 'MINUTOS',
              'minutosObjetivo': 30,
            },
            'completados': completo ? 1 : 0,
            'meta': 1,
            'hecho': completo,
            'completadoEnFecha': true,
            'ritmoNivel': 2,
            'fechasCompletadas': <String>[],
            'unidad': 'MINUTOS',
            'minutosHechos': hechos,
            'minutosObjetivo': 30,
          },
        ],
      },
      'deLaSemana': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
      'logrosOtorgados': <String>[],
    };
  };
}
