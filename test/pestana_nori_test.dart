import 'package:flutter/material.dart';
// Dependencia del core, no de la app: sólo se usa para simular el token.
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:habitos_app_mobile/services/pistas_nori.dart';
import 'package:habitos_app_mobile/widgets/permiso_avisos.dart';
import 'package:habitos_app_mobile/widgets/regalo_gorro.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La pestaña de Nori (T-115c): dice el nombre de `nombreMascotaNotifier` o,
/// sin nombre, «Nori».
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final llamadaOriginal = HomeShell.comprobarActualizacion;

  setUp(() {
    SharedPreferences.setMockInitialValues({'usuarioId': 7});
    FlutterSecureStorage.setMockInitialValues({'token': 'token-de-prueba'});
    HomeShell.comprobarActualizacion = (_) async {};
    PermisoAvisos.concedido = () async => true;
    RegaloGorro.obtenerCatalogo = () async => [];
    RegaloGorro.obtenerInventario = (_) async => [];
  });

  tearDown(() {
    nombreMascotaNotifier.value = null;
    PistasNori.reiniciar();
    HomeShell.comprobarActualizacion = llamadaOriginal;
    PermisoAvisos.reiniciarParaTest();
    RegaloGorro.reiniciarParaTest();
  });

  Future<void> asentar(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> montar(WidgetTester tester) async {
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
        home: const HomeShell(),
      ),
    );
    await asentar(tester);
    await asentar(tester);
  }

  Future<void> desmontar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  }

  /// El texto de la barra de abajo (no el de otras pantallas).
  Finder enLaBarra(String texto) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(texto),
  );

  testWidgets('sin nombre, la pestaña dice Nori', (tester) async {
    nombreMascotaNotifier.value = null;
    await montar(tester);

    expect(enLaBarra('Nori'), findsOneWidget);
    await desmontar(tester);
  });

  testWidgets('el cuarto se monta con las pistas de la app (T-208)', (
    tester,
  ) async {
    await montar(tester);
    final l = AppLocalizations.of(tester.element(find.byType(HomeShell)))!;
    await tester.tap(find.text(l.navMascota));
    await asentar(tester);

    final mascota = tester.widget<MascotaScreen>(find.byType(MascotaScreen));
    expect(mascota.intentarPista, isNotNull);
    expect(mascota.cerrarPista, isNotNull);

    // Piden por id y valen las reglas de PistasNori: una vez por cuenta. Se
    // parte de cero: el cuarto pudo pedir la suya al abrirse.
    PistasNori.reiniciar();
    final p = await SharedPreferences.getInstance();
    await p.remove('pista_vista_7_${PistasCuarto.cuarto}');
    await p.remove('pista_ultima_fecha_7');
    PistasNori.registrarVista = (_) async {};
    expect(await mascota.intentarPista!(PistasCuarto.cuarto), isTrue);
    expect(PistasNori.hayAbierta, isTrue);
    mascota.cerrarPista!(PistasCuarto.cuarto);
    expect(PistasNori.hayAbierta, isFalse);
    expect(await mascota.intentarPista!(PistasCuarto.cuarto), isFalse);
    PistasNori.reiniciar();
    await desmontar(tester);
  });

  testWidgets('con nombre, dice el nombre y se repinta sin remontar', (
    tester,
  ) async {
    nombreMascotaNotifier.value = null;
    await montar(tester);
    expect(enLaBarra('Nori'), findsOneWidget);

    nombreMascotaNotifier.value = 'Bruma';
    await tester.pump();

    expect(enLaBarra('Bruma'), findsOneWidget);
    expect(enLaBarra('Nori'), findsNothing);

    nombreMascotaNotifier.value = null;
    await tester.pump();
    expect(enLaBarra('Nori'), findsOneWidget);
    await desmontar(tester);
  });

  testWidgets('un nombre en blanco no vale: dice Nori', (tester) async {
    nombreMascotaNotifier.value = '   ';
    await montar(tester);

    expect(enLaBarra('Nori'), findsOneWidget);
    await desmontar(tester);
  });

  testWidgets('un nombre de 12 caracteres cabe en la barra', (tester) async {
    nombreMascotaNotifier.value = 'Abcdefghijkl';
    await montar(tester);

    expect(enLaBarra('Abcdefghijkl'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await desmontar(tester);
  });
}
