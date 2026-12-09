import 'package:flutter/material.dart';
// Dependencia del core, no de la app: sólo se usa para simular el token.
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/dashboard_screen.dart';
import 'package:habitos_app_mobile/screens/habitos_screen.dart';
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

    testWidgets('Hoy y Hábitos no reciben la vuelta a Nori', (tester) async {
      final l = await textos();
      await montar(tester);
      // El PageView solo monta Hábitos al llegar a ella.
      await tester.tap(find.text(l.navHabitos));
      await asentar(tester);

      final hoy = tester.widget<DashboardScreen>(
        find.byType(DashboardScreen, skipOffstage: false),
      );
      final habitos = tester.widget<HabitosScreen>(
        find.byType(HabitosScreen, skipOffstage: false),
      );
      expect(hoy.alIrANori, isNull);
      expect(habitos.alIrANori, isNull);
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
      expect(find.byType(CapaProgresoIdentidad), findsNothing);
      await desmontar(tester);
    });

    testWidgets('en Hoy, la constelación sigue', (tester) async {
      await montar(tester);
      expect(find.byType(CapaProgresoIdentidad), findsOneWidget);
      await desmontar(tester);
    });

    testWidgets('Hoy y Hábitos reciben la vuelta a Nori, para la tienda de '
        'la pausa', (tester) async {
      final l = await textos();
      await montar(tester);
      // El PageView solo monta Hábitos al llegar a ella.
      await tester.tap(find.text(l.navHabitos));
      await asentar(tester);

      final hoy = tester.widget<DashboardScreen>(
        find.byType(DashboardScreen, skipOffstage: false),
      );
      final habitos = tester.widget<HabitosScreen>(
        find.byType(HabitosScreen, skipOffstage: false),
      );
      expect(hoy.alIrANori, isNotNull);
      expect(habitos.alIrANori, isNotNull);
      await desmontar(tester);
    });
  });

  /// La tienda desde el Menú de la barra (T-069b). Los datos de la tienda se
  /// sustituyen para no tocar la red.
  group('la tienda desde el Menú', () {
    setUp(() {
      TiendaScreen.obtenerSaldo = (_) async => 0;
      TiendaScreen.obtenerCatalogo = () async => [];
      TiendaScreen.obtenerInventario = (_) async => [];
    });

    tearDown(() => TiendaScreen.reiniciarParaTest());

    /// Abre el Menú de la barra y toca «Tienda» en el panel.
    Future<void> abrirTiendaDelMenu(
      WidgetTester tester,
      AppLocalizations l,
    ) async {
      await tester.tap(find.text(l.navMenu));
      await asentar(tester);
      final tienda = lookupNordayCoreLocalizations(
        const Locale('es'),
      ).tiendaTitulo;
      await tester.tap(find.text(tienda));
      await asentar(tester);
    }

    group('interruptor encendido', () {
      setUp(() => HomeShell.pantallaNoriZona = true);

      testWidgets('abre el escaparate, y su vuelta lleva a Nori', (
        tester,
      ) async {
        final l = await textos();
        await montar(tester);
        await abrirTiendaDelMenu(tester, l);

        final tienda = tester.widget<TiendaScreen>(find.byType(TiendaScreen));
        expect(tienda.escaparate, isTrue);
        expect(tienda.alIrANori, isNotNull);

        tienda.alIrANori!();
        await asentar(tester);
        // La vuelta a la raíz (salir de la tienda) y la animación de la pestaña.
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(find.byType(TiendaScreen), findsNothing);
        final paginas = tester.widget<PageView>(find.byType(PageView));
        expect(paginas.controller!.page, 1);
        await desmontar(tester);
      });
    });

    group('interruptor apagado', () {
      setUp(() => HomeShell.pantallaNoriZona = false);

      testWidgets('la tienda de hoy: sin escaparate y sin vuelta', (
        tester,
      ) async {
        final l = await textos();
        await montar(tester);
        await abrirTiendaDelMenu(tester, l);

        final tienda = tester.widget<TiendaScreen>(find.byType(TiendaScreen));
        expect(tienda.escaparate, isFalse);
        expect(tienda.alIrANori, isNull);
        await desmontar(tester);
      });
    });
  });

  /// El Menú de la barra: con el interruptor encendido, «Apariencia» ocupa el
  /// sitio de «Colección» (T-070b).
  group('el Menú: Apariencia o Colección', () {
    setUp(() {
      AparienciaScreen.obtenerCatalogo = () async => [];
      AparienciaScreen.obtenerInventario = (_) async => [];
    });

    tearDown(() => AparienciaScreen.reiniciarParaTest());

    /// Abre el Menú de la barra.
    Future<void> abrirMenu(WidgetTester tester, AppLocalizations l) async {
      await tester.tap(find.text(l.navMenu));
      await asentar(tester);
    }

    group('interruptor encendido', () {
      setUp(() => HomeShell.pantallaNoriZona = true);

      testWidgets('tiene «Apariencia» y no «Colección»; tocarla abre '
          'AparienciaScreen', (tester) async {
        final l = await textos();
        await montar(tester);
        await abrirMenu(tester, l);

        final apariencia = lookupNordayCoreLocalizations(
          const Locale('es'),
        ).aparienciaTitulo;
        expect(find.text(apariencia), findsOneWidget);
        expect(find.text(l.navColeccion), findsNothing);

        await tester.tap(find.text(apariencia));
        await asentar(tester);
        expect(find.byType(AparienciaScreen), findsOneWidget);
        await desmontar(tester);
      });
    });

    group('interruptor apagado', () {
      setUp(() => HomeShell.pantallaNoriZona = false);

      testWidgets('tiene «Colección» y no «Apariencia»', (tester) async {
        final l = await textos();
        await montar(tester);
        await abrirMenu(tester, l);

        final apariencia = lookupNordayCoreLocalizations(
          const Locale('es'),
        ).aparienciaTitulo;
        expect(find.text(l.navColeccion), findsOneWidget);
        expect(find.text(apariencia), findsNothing);
        await desmontar(tester);
      });
    });
  });
}
