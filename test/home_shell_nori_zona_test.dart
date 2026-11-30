import 'package:flutter/material.dart';
// Dependencia del core, no de la app: sólo se usa para simular el token.
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:habitos_app_mobile/widgets/permiso_avisos.dart';
import 'package:habitos_app_mobile/widgets/regalo_gorro.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El interruptor `HomeShell.pantallaNoriZona` (T-065b): la pantalla de Nori
/// nueva se enciende sólo con él. Apagado, la pestaña de Nori es la de antes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final llamadaOriginal = HomeShell.comprobarActualizacion;

  setUp(() {
    SharedPreferences.setMockInitialValues({'usuarioId': 7});
    FlutterSecureStorage.setMockInitialValues({'token': 'token-de-prueba'});
    HomeShell.comprobarActualizacion = (_) async {};
    // Con permiso y sin gorro, ninguna tarjeta tapa la pantalla.
    PermisoAvisos.concedido = () async => true;
    RegaloGorro.obtenerCatalogo = () async => [];
    RegaloGorro.obtenerInventario = (_) async => [];
  });

  tearDown(() {
    HomeShell.pantallaNoriZona = false;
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

  /// Va a la pestaña de Nori tocando su destino de la barra.
  Future<void> irANori(WidgetTester tester, AppLocalizations l) async {
    await tester.tap(find.text(l.navMascota));
    await asentar(tester);
  }

  /// Desmonta y deja pasar los timers pendientes del core.
  Future<void> desmontar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  }

  Future<AppLocalizations> textos() =>
      AppLocalizations.delegate.load(const Locale('es'));

  group('interruptor apagado', () {
    setUp(() => HomeShell.pantallaNoriZona = false);

    testWidgets('en la pestaña de Nori, la pantalla de antes', (tester) async {
      final l = await textos();
      await montar(tester);
      await irANori(tester, l);

      final mascota = tester.widget<MascotaScreen>(find.byType(MascotaScreen));
      expect(mascota.disenoZona, isFalse);
      expect(find.byType(CapaProgresoIdentidad), findsOneWidget);
      await desmontar(tester);
    });
  });

  group('interruptor encendido', () {
    setUp(() => HomeShell.pantallaNoriZona = true);

    testWidgets('en la pestaña de Nori, la pantalla nueva y sin constelación', (
      tester,
    ) async {
      final l = await textos();
      await montar(tester);
      await irANori(tester, l);

      final mascota = tester.widget<MascotaScreen>(find.byType(MascotaScreen));
      expect(mascota.disenoZona, isTrue);
      expect(mascota.alVerHabitos, isNotNull);
      expect(find.byType(CapaProgresoIdentidad), findsNothing);
      await desmontar(tester);
    });

    testWidgets('en Hoy, la constelación sigue', (tester) async {
      await montar(tester);
      expect(find.byType(CapaProgresoIdentidad), findsOneWidget);
      await desmontar(tester);
    });

    testWidgets('alVerHabitos lleva a la pestaña Hoy', (tester) async {
      final l = await textos();
      await montar(tester);
      await irANori(tester, l);

      final mascota = tester.widget<MascotaScreen>(find.byType(MascotaScreen));
      mascota.alVerHabitos!();
      await asentar(tester);

      final paginas = tester.widget<PageView>(find.byType(PageView));
      expect(paginas.controller!.page, 0);
      await desmontar(tester);
    });
  });
}
