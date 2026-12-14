import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:habitos_app_mobile/widgets/panel_minutos.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:habitos_app_mobile/services/postal_cierre.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> hoyConUnHabito(int minutosHechos) {
  final hecho = minutosHechos >= 30;
  return {
    'fecha': '2026-11-15',
    'hoy': '2026-11-15',
    'dias': [
      for (var d = 9; d <= 15; d++)
        {'fecha': '2026-11-${d.toString().padLeft(2, '0')}', 'avance': 0.0},
    ],
    'avance': 0.66,
    'ritmoNivel': null,
    'delDia': {
      'hechos': hecho ? 1 : 0,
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
          'completados': hecho ? 1 : 0,
          'meta': 1,
          'hecho': hecho,
          'completadoEnFecha': true,
          'ritmoNivel': 2,
          'fechasCompletadas': <String>[],
          'unidad': 'MINUTOS',
          'minutosHechos': minutosHechos,
          'minutosObjetivo': 30,
        },
      ],
    },
    'deLaSemana': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
    'logrosOtorgados': <String>[],
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final usuarioOriginal = DashboardScreen.cargarUsuario;
  final hoyOriginal = DashboardScreen.cargarHoy;
  final resenaOriginal = DashboardScreen.solicitarResena;
  final eventoOriginal = DashboardScreen.registrarResenaPedida;
  final invitadoOriginal = DashboardScreen.esInvitado;
  final hojaOriginal = DashboardScreen.mostrarGuardaANori;
  final completarOriginal = PanelMinutos.completar;
  final registrosOriginal = PanelMinutos.registros;

  late int peticionesResena;
  late int minutosEnviados;
  late bool invitado;
  late List<String> hojas;
  late ResultadoGuardaANori? resultadoHoja;
  late AppLocalizations l;

  String hoyMovil() {
    final a = DateTime.now();
    return '${a.year.toString().padLeft(4, '0')}-'
        '${a.month.toString().padLeft(2, '0')}-'
        '${a.day.toString().padLeft(2, '0')}';
  }

  setUpAll(() async {
    await initializeDateFormatting();
    l = await AppLocalizations.delegate.load(const Locale('es'));
  });

  void prefs({
    int diasUso = 0,
    bool pendiente = false,
    Map<String, Object> extra = const {},
  }) {
    SharedPreferences.setMockInitialValues({
      'mini_mascota_oculta': true,
      'detalle_habito_descubierto': true,
      'resena_dias_uso': diasUso,
      'resena_ultima_fecha': '2000-01-01',
      if (pendiente) 'resena_pendiente': true,
      ...extra,
    });
  }

  setUp(() {
    peticionesResena = 0;
    minutosEnviados = 0;
    invitado = true;
    hojas = [];
    resultadoHoja = ResultadoGuardaANori.masTarde;
    faseMascotaNotifier.value = null;
    DashboardScreen.cargarUsuario = () async => {'usuarioId': 7};
    DashboardScreen.cargarHoy = (int usuarioId, {String? fecha}) async =>
        hoyConUnHabito(20 + minutosEnviados);
    DashboardScreen.solicitarResena = () async {
      peticionesResena++;
    };
    DashboardScreen.registrarResenaPedida = (_) async {};
    DashboardScreen.esInvitado = () async => invitado;
    DashboardScreen.mostrarGuardaANori = (context, origen) async {
      hojas.add(origen);
      return resultadoHoja;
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
  });

  tearDown(() {
    faseMascotaNotifier.value = null;
    DashboardScreen.cargarUsuario = usuarioOriginal;
    DashboardScreen.cargarHoy = hoyOriginal;
    DashboardScreen.solicitarResena = resenaOriginal;
    DashboardScreen.registrarResenaPedida = eventoOriginal;
    DashboardScreen.esInvitado = invitadoOriginal;
    DashboardScreen.mostrarGuardaANori = hojaOriginal;
    PanelMinutos.completar = completarOriginal;
    PanelMinutos.registros = registrosOriginal;
  });

  /// [conCapa]: con la capa de la ceremonia del core montada; sin ella
  /// `mostrarCierreDelDia` vuelve al instante.
  Future<void> montar(WidgetTester tester, {bool conCapa = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        locale: const Locale('es'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...NordayCoreLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: conCapa
            ? const Stack(
                children: [
                  Scaffold(body: DashboardScreen()),
                  CapaCierreDelDia(),
                ],
              )
            : const Scaffold(body: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> avanzar(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> completarElDia(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(RegExp('Sumar minutos a Leer')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Completar ·'));
    await avanzar(tester);
  }

  testWidgets('invitado, primer cierre: sale primer_dia, sin reseña, con '
      'marca', (tester) async {
    prefs(diasUso: 0, pendiente: true);
    await montar(tester);
    await completarElDia(tester);

    final sp = await SharedPreferences.getInstance();
    expect(hojas, ['primer_dia']);
    expect(peticionesResena, 0);
    expect(sp.getBool('resena_pendiente'), isTrue);
    expect(sp.getBool('muro_primer_dia_visto'), isTrue);
    expect(sp.getString('muro_primer_dia_fecha'), hoyMovil());
  });

  testWidgets('invitado, segundo cierre (con la marca): sin hoja y con '
      'reseña', (tester) async {
    prefs(
      diasUso: 5,
      pendiente: true,
      extra: {'muro_primer_dia_visto': true, 'muro_huevo_visto': true},
    );
    await montar(tester);
    await completarElDia(tester);

    expect(hojas, isEmpty);
    expect(peticionesResena, 1);
  });

  testWidgets('invitado que comparte en el cierre: no sale la hoja', (
    tester,
  ) async {
    prefs(diasUso: 0);
    final menuOriginal = PostalCierre.menu;
    PostalCierre.menu = (params) async =>
        const ShareResult('', ShareResultStatus.dismissed);
    addTearDown(() => PostalCierre.menu = menuOriginal);
    await montar(tester, conCapa: true);
    await tester.tap(find.bySemanticsLabel(RegExp('Sumar minutos a Leer')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Completar ·'));
    // La ceremonia ofrece «Compartir» al final.
    for (
      var i = 0;
      i < 40 && find.text(l.cierreCompartir).evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.text(l.cierreCompartir), findsOneWidget);
    await tester.tap(find.text(l.cierreCompartir));
    await avanzar(tester);

    final sp = await SharedPreferences.getInstance();
    expect(hojas, isEmpty);
    expect(sp.containsKey('muro_primer_dia_visto'), isFalse);
  });

  testWidgets('cuenta normal: sin hoja, reseña como hoy y sin marcas', (
    tester,
  ) async {
    invitado = false;
    prefs(diasUso: 5, pendiente: true);
    await montar(tester);
    await completarElDia(tester);

    final sp = await SharedPreferences.getInstance();
    expect(hojas, isEmpty);
    expect(peticionesResena, 1);
    expect(sp.containsKey('muro_primer_dia_visto'), isFalse);
    expect(sp.containsKey('muro_primer_dia_fecha'), isFalse);
    expect(sp.containsKey('muro_huevo_visto'), isFalse);
  });

  testWidgets('invitado con Nori en CRIA al cargar Hoy: huevo, una vez', (
    tester,
  ) async {
    faseMascotaNotifier.value = 'CRIA';
    prefs();
    await montar(tester);
    expect(hojas, ['huevo']);

    await tester.pumpWidget(const SizedBox());
    await montar(tester);
    expect(hojas, ['huevo']);
    final sp = await SharedPreferences.getInstance();
    expect(sp.getBool('muro_huevo_visto'), isTrue);
  });

  testWidgets('invitado con HUEVO y 3 días de uso: tres_dias', (tester) async {
    faseMascotaNotifier.value = 'HUEVO';
    prefs(diasUso: 3);
    await montar(tester);
    expect(hojas, ['tres_dias']);
  });

  testWidgets('invitado con HUEVO y 1 día de uso: no sale', (tester) async {
    faseMascotaNotifier.value = 'HUEVO';
    prefs(diasUso: 1);
    await montar(tester);
    expect(hojas, isEmpty);
  });

  testWidgets('cuenta normal con Nori en CRIA: no sale ni se marca', (
    tester,
  ) async {
    invitado = false;
    faseMascotaNotifier.value = 'CRIA';
    prefs();
    await montar(tester);
    final sp = await SharedPreferences.getInstance();
    expect(hojas, isEmpty);
    expect(sp.containsKey('muro_huevo_visto'), isFalse);
  });

  testWidgets('el día del aviso del primer día, el del huevo no sale', (
    tester,
  ) async {
    faseMascotaNotifier.value = 'CRIA';
    prefs(
      extra: {
        'muro_primer_dia_visto': true,
        'muro_primer_dia_fecha': hoyMovil(),
      },
    );
    await montar(tester);
    expect(hojas, isEmpty);
    final sp = await SharedPreferences.getInstance();
    expect(sp.containsKey('muro_huevo_visto'), isFalse);
  });
}
