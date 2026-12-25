import 'package:flutter/material.dart';
// Dependencia del core, no de la app: sólo se usa para simular el token.
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/habito_screen.dart';
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:habitos_app_mobile/services/fase_nori.dart';
import 'package:habitos_app_mobile/services/recorrido_onboarding.dart';
import 'package:habitos_app_mobile/widgets/permiso_avisos.dart';
import 'package:habitos_app_mobile/widgets/regalo_gorro.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// «¿Cómo nos conociste?» en Habits (D-132), con la pantalla del core de
/// verdad y sin backend: en el alta nueva, tras la presentación de Nori y
/// antes del primer hábito; a quien ya usaba la app, una vez al abrirla, y
/// esa apertura sin más tarjetas. Una vez por móvil.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final llamadaOriginal = HomeShell.comprobarActualizacion;
  final categoriasOriginal = HabitoScreen.cargarCategorias;
  final crearOriginal = HabitoScreen.crearHabito;
  final identidadInicial = identidadEquipadaNotifier.value;

  late int comprobaciones;
  late List<String> enviadas;

  setUp(() {
    comprobaciones = 0;
    enviadas = [];
    // `flutter_test_config.dart` la apaga en el resto de tests: aquí, la de
    // verdad.
    HomeShell.preguntarComoNosConociste =
        ComoNosConociste.preguntarDesdeElSegundoDia;
    ComoNosConociste.enviarAlBackend = (opcion) async => enviadas.add(opcion);
    // Ya es otro día que el de la llegada.
    SharedPreferences.setMockInitialValues({
      'usuarioId': 7,
      ComoNosConociste.clavePrimerDia: '2026-01-01',
    });
    FlutterSecureStorage.setMockInitialValues({'token': 'token-de-prueba'});
    HomeShell.comprobarActualizacion = (_) async {
      comprobaciones++;
    };
    FaseNori.leerMascota = (_) async => {'fase': 'HUEVO'};
    PermisoAvisos.concedido = () async => false;
    PermisoAvisos.bloqueadoEnAjustes = () async => false;
    PermisoAvisos.pedirYRegistrar = (_) async => true;
    // Sin red ni gorro por defecto.
    RegaloGorro.obtenerCatalogo = () async => [];
    RegaloGorro.obtenerInventario = (_) async => [];
    HabitoScreen.cargarCategorias = (_) async => [
      {'categoriaId': 2, 'codigo': 'CAT_ESTUDIO', 'nombre': 'Estudio'},
    ];
    HabitoScreen.crearHabito =
        (
          nombre,
          descripcion,
          frecuencia,
          meta,
          usuarioId,
          categoriaId, {
          diasSemana,
          recordatorioActivo = false,
          recordatorioHora,
          unidad,
          minutosObjetivo,
          icono,
        }) async {
          return <String>[];
        };
  });

  tearDown(() {
    HomeShell.preguntarComoNosConociste = (_) async => false;
    ComoNosConociste.enviarAlBackend = (_) async {};
    RecorridoOnboarding.instancia.terminar();
    HomeShell.comprobarActualizacion = llamadaOriginal;
    HabitoScreen.cargarCategorias = categoriasOriginal;
    HabitoScreen.crearHabito = crearOriginal;
    PermisoAvisos.reiniciarParaTest();
    RegaloGorro.reiniciarParaTest();
    FaseNori.reiniciarParaTest();
    faseMascotaNotifier.value = null;
    aplicarIdentidadEquipada(identidadInicial.codigo);
  });

  Future<void> asentar(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> montar(WidgetTester tester, {required bool onboarding}) async {
    // Alta y formulario caben sin desplazarse.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          NordayCoreLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: HomeShell(mostrarOnboarding: onboarding),
      ),
    );
    await asentar(tester);
    await asentar(tester);
  }

  /// Desmonta y deja pasar los timers de la burbuja flotante del core, que no
  /// cancela al desmontarse: el test no termina con ninguno pendiente.
  Future<void> desmontar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  }

  Future<AppLocalizations> textos() =>
      AppLocalizations.delegate.load(const Locale('es'));

  final pregunta = find.byType(ComoNosConocisteScreen);

  testWidgets('alta nueva: tras la presentación de Nori, el primer hábito, '
      'sin preguntar nada (P9, D-157)', (tester) async {
    SharedPreferences.setMockInitialValues({'usuarioId': 7});
    final l = await textos();
    await montar(tester, onboarding: true);
    expect(find.text(l.presentacionTitulo), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, l.bienvenidaCrear));
    await asentar(tester);
    await asentar(tester);
    expect(pregunta, findsNothing);
    expect(enviadas, isEmpty);
    expect(find.text(l.ideasDesdeCero), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ComoNosConociste.clavePrimerDia), isNotNull);
    await desmontar(tester);
  });

  testWidgets('el primer día, al volver a abrir tampoco: la tarjeta de '
      'siempre', (tester) async {
    SharedPreferences.setMockInitialValues({'usuarioId': 7});
    final l = await textos();
    await montar(tester, onboarding: false);
    expect(pregunta, findsNothing);
    expect(find.text(l.permisoAvisosTitulo), findsOneWidget);
    await desmontar(tester);
  });

  testWidgets('apertura normal sin preguntar aún: la pregunta y, esa '
      'apertura, sin la tarjeta del permiso', (tester) async {
    final l = await textos();
    final c = await NordayCoreLocalizations.delegate.load(const Locale('es'));
    await montar(tester, onboarding: false);
    // Que acabe de entrar la pantalla antes de tocarla.
    await asentar(tester);
    expect(pregunta, findsOneWidget);
    expect(find.text(l.permisoAvisosTitulo), findsNothing);

    await tester.tap(find.text(c.comoNosConocisteSaltar));
    await asentar(tester);
    await asentar(tester);
    expect(pregunta, findsNothing);
    expect(enviadas, [ComoNosConociste.saltado]);
    expect(find.text(l.permisoAvisosTitulo), findsNothing);
    // El aviso de versión nueva sí: no es una tarjeta.
    expect(comprobaciones, 1);

    // La siguiente apertura, ya sin pregunta, la tarjeta de siempre.
    await desmontar(tester);
    await montar(tester, onboarding: false);
    expect(pregunta, findsNothing);
    expect(find.text(l.permisoAvisosTitulo), findsOneWidget);
    await desmontar(tester);
  });

  testWidgets('ya preguntada en este móvil: ni pregunta ni envío', (
    tester,
  ) async {
    final l = await textos();
    SharedPreferences.setMockInitialValues({
      'usuarioId': 7,
      ComoNosConociste.claveHecho: true,
    });
    await montar(tester, onboarding: false);
    expect(pregunta, findsNothing);
    expect(enviadas, isEmpty);
    expect(find.text(l.permisoAvisosTitulo), findsOneWidget);
    await desmontar(tester);
  });
}
