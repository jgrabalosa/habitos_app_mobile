import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// Dependencia del core, no de la app: sólo se usa para simular el token.
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
// Dependencia del core, no de la app: sólo se usa para el cliente falso.
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:http/testing.dart';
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

  // Sin red real: la pantalla de Nori pide su mascota y sus listas. El cliente
  // del core se crea la primera vez que se toca, dentro de la zona con el falso.
  final falso = MockClient((p) async {
    final cuerpo = p.url.path.contains('mascota')
        ? {'nombre': 'Nori', 'fase': 'HUEVO'}
        : [];
    return http.Response(
      jsonEncode(cuerpo),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  final hoyOriginal = DashboardScreen.cargarHoy;

  setUp(() {
    // Un `/hoy` válido y vacío: con una lista, Hoy avisa de un error, y ese
    // aviso, abajo, tapa los botones del cuarto con el core nuevo.
    DashboardScreen.cargarHoy = (usuarioId, {fecha}) async => {
      'fecha': '2026-11-15',
      'hoy': '2026-11-15',
      'dias': <dynamic>[],
      'avance': 0.0,
      'ritmoNivel': null,
      'delDia': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
      'deLaSemana': {'hechos': 0, 'total': 0, 'habitos': <dynamic>[]},
      'logrosOtorgados': <String>[],
    };
    SharedPreferences.setMockInitialValues({'usuarioId': 7});
    FlutterSecureStorage.setMockInitialValues({'token': 'token-de-prueba'});
    HomeShell.comprobarActualizacion = (_) async {};
    // Con permiso y sin gorro, ninguna tarjeta tapa la pantalla.
    PermisoAvisos.concedido = () async => true;
    RegaloGorro.obtenerCatalogo = () async => [];
    RegaloGorro.obtenerInventario = (_) async => [];
  });

  tearDown(() {
    DashboardScreen.cargarHoy = hoyOriginal;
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

  /// Deja acabar la animación de la barra: el aviso del core llega al acabar el
  /// fotograma y la animación empieza en el siguiente.
  Future<void> asentarBarra(WidgetTester tester) async {
    await asentar(tester);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Va a Nori y espera, con tiempo real, a que el cuarto (sus casillas se
  /// leen de los assets) enseñe los botones.
  Future<void> irANoriConCuarto(WidgetTester tester, AppLocalizations l) async {
    await irANori(tester, l);
    final comer = lookupNordayCoreLocalizations(const Locale('es')).casaComer;
    for (var i = 0; i < 50 && find.text(comer).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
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

    testWidgets('T-198: la franja del techo tapa la barra de estado en el '
        'cuarto, con iconos oscuros, y no está en Hoy', (tester) async {
      final l = await textos();
      tester.view.padding = const FakeViewPadding(top: 24);
      tester.view.viewPadding = const FakeViewPadding(top: 24);
      await montar(tester);
      final franja = find.byKey(const ValueKey('franja_cuarto'));
      expect(franja, findsNothing);

      await irANori(tester, l);
      expect(franja, findsOneWidget);
      expect(tester.getSize(franja).height, 24);
      final caja = tester.widget<ColoredBox>(
        find.descendant(of: franja, matching: find.byType(ColoredBox)),
      );
      expect(caja.color, PaletaCuarto.techo);
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.descendant(
          of: franja,
          matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
        ),
      );
      expect(region.value.statusBarIconBrightness, Brightness.dark);
      await desmontar(tester);
    });

    testWidgets('en Hoy, la constelación sigue', (tester) async {
      await montar(tester);
      expect(find.byType(CapaProgresoIdentidad), findsOneWidget);
      await desmontar(tester);
    });

    testWidgets('T-193b: la constelación va detrás de las páginas con el día '
        'abierto y delante con el día cerrado, sin remontarse', (tester) async {
      final identidadInicial = identidadEquipadaNotifier.value;
      addTearDown(() {
        marcarDiaCerrado(false);
        aplicarIdentidadEquipada(identidadInicial.codigo);
      });
      aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
      marcarDiaCerrado(false);
      await montar(tester);

      // Posición de cada capa entre los hijos del Stack del body.
      List<Key?> claves() {
        final stack = tester.widget<Stack>(
          find
              .ancestor(
                of: find.byKey(const ValueKey('paginas')),
                matching: find.byType(Stack),
              )
              .first,
        );
        return [for (final h in stack.children) h.key];
      }

      int pos(List<Key?> ks, String k) => ks.indexOf(ValueKey(k));

      var ks = claves();
      expect(pos(ks, 'constelacion'), greaterThanOrEqualTo(0));
      expect(pos(ks, 'constelacion'), lessThan(pos(ks, 'paginas')));
      // `CapaProgresoIdentidad` es un widget sin estado propio: el `State` es
      // el del primer widget con estado que lleva dentro.
      final dentro = find
          .descendant(
            of: find.byType(CapaProgresoIdentidad),
            matching: find.byWidgetPredicate((w) => w is StatefulWidget),
          )
          .first;
      final estado = tester.state(dentro);

      marcarDiaCerrado(true);
      await tester.pump();
      ks = claves();
      expect(pos(ks, 'constelacion'), greaterThan(pos(ks, 'cierre')));
      expect(pos(ks, 'cierre'), greaterThan(pos(ks, 'paginas')));
      expect(
        identical(tester.state(dentro), estado),
        isTrue,
        reason: 'la constelación no debe remontarse al cambiar de sitio',
      );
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

  /// Con una hoja abierta en la pantalla de Nori, las pestañas se esconden
  /// (T-161).
  group('hoja de Nori abierta: sin pestañas', () {
    setUp(() => HomeShell.pantallaNoriZona = true);

    final hojas = <String, String Function(NordayCoreLocalizations)>{
      'Comer': (c) => c.casaComer,
      'Vestir': (c) => c.casaVestir,
      'Decorar': (c) => c.casaDecorar,
    };

    for (final hoja in hojas.entries) {
      testWidgets('${hoja.key}: la barra se va y vuelve al cerrar', (
        tester,
      ) async {
        final l = await textos();
        final core = lookupNordayCoreLocalizations(const Locale('es'));
        await montar(tester);
        await irANoriConCuarto(tester, l);
        expect(find.byType(NavigationBar), findsOneWidget);

        await tester.tap(find.text(hoja.value(core)));
        await asentarBarra(tester);
        expect(find.byType(NavigationBar), findsNothing);

        await tester.tap(find.byKey(const ValueKey('hoja_cerrar')));
        await asentarBarra(tester);
        expect(find.byType(NavigationBar), findsOneWidget);
        await desmontar(tester);
      });
    }

    // H26 + T-177: la hoja es una tarjeta flotante, a 12 dp por encima del
    // margen del sistema.
    for (final reducir in [false, true]) {
      testWidgets('la hoja flota encima de la barra del sistema'
          '${reducir ? ' (reducir movimiento)' : ''}', (tester) async {
        final l = await textos();
        final core = lookupNordayCoreLocalizations(const Locale('es'));
        if (reducir) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        tester.view.padding = const FakeViewPadding(bottom: 48);
        tester.view.viewPadding = const FakeViewPadding(bottom: 48);
        await montar(tester);
        await irANoriConCuarto(tester, l);

        await tester.tap(find.text(core.casaComer));
        await asentarBarra(tester);
        expect(find.byType(NavigationBar), findsNothing);

        final altoPantalla = tester.view.physicalSize.height;
        final hoja = tester.getRect(find.byKey(const ValueKey('hoja_nori')));
        expect(hoja.bottom, closeTo(altoPantalla - 48 - 12, 0.5));
        final cerrar = tester.getRect(
          find.byKey(const ValueKey('hoja_cerrar')),
        );
        expect(hoja.contains(cerrar.center), isTrue);
        await desmontar(tester);
      });
    }

    testWidgets('H29: atrás con la hoja abierta solo la cierra', (
      tester,
    ) async {
      final l = await textos();
      final core = lookupNordayCoreLocalizations(const Locale('es'));
      await montar(tester);
      await irANoriConCuarto(tester, l);
      await tester.tap(find.text(core.casaComer));
      await asentarBarra(tester);
      expect(find.byKey(const ValueKey('hoja_nori')), findsOneWidget);

      await tester.binding.handlePopRoute();
      await asentarBarra(tester);

      expect(find.byKey(const ValueKey('hoja_nori')), findsNothing);
      final paginas = tester.widget<PageView>(find.byType(PageView));
      expect(paginas.controller!.page, 1);
      final barra = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(barra.selectedIndex, 1);
      await desmontar(tester);
    });

    testWidgets('atrás en Nori sin hoja sigue yendo a Hoy', (tester) async {
      final l = await textos();
      await montar(tester);
      await irANoriConCuarto(tester, l);

      await tester.binding.handlePopRoute();
      await asentarBarra(tester);

      final barra = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(barra.selectedIndex, 0);
      await desmontar(tester);
    });

    testWidgets('el Menú se apoya a AppSpacing.sm de la barra real', (
      tester,
    ) async {
      final l = await textos();
      tester.view.padding = const FakeViewPadding(bottom: 48);
      tester.view.viewPadding = const FakeViewPadding(bottom: 48);
      await montar(tester);

      await tester.tap(find.text(l.navMenu));
      await asentar(tester);

      final panel = tester.getRect(find.byKey(const Key('panel_menu_norday')));
      final barra = tester.getRect(find.byType(NavigationBar));
      expect(barra.top - panel.bottom, closeTo(AppSpacing.sm, 1));
      await desmontar(tester);
    });

    testWidgets('deslizar de lado no cambia de pestaña', (tester) async {
      final l = await textos();
      final core = lookupNordayCoreLocalizations(const Locale('es'));
      await montar(tester);
      await irANoriConCuarto(tester, l);
      await tester.tap(find.text(core.casaComer));
      await asentarBarra(tester);

      await tester.drag(find.byType(PageView), const Offset(-500, 0));
      await asentarBarra(tester);
      final paginas = tester.widget<PageView>(find.byType(PageView));
      expect(paginas.controller!.page, 1);

      await tester.tap(find.byKey(const ValueKey('hoja_cerrar')));
      await asentarBarra(tester);
      final barra = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(barra.selectedIndex, 1);
      await desmontar(tester);
    });

    testWidgets('con «reducir movimiento», la barra se va en el primer pump', (
      tester,
    ) async {
      final l = await textos();
      final core = lookupNordayCoreLocalizations(const Locale('es'));
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await montar(tester);
      await irANoriConCuarto(tester, l);

      await tester.tap(find.text(core.casaComer));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      // El aviso del core llega al acabar el fotograma: uno para él y otro
      // para el setState de la app.
      await tester.pump();
      await tester.pump();
      expect(find.byType(NavigationBar), findsNothing);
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
        expect(find.text('Colección'), findsNothing);

        await tester.tap(find.text(apariencia));
        await asentar(tester);
        expect(find.byType(AparienciaScreen), findsOneWidget);
        await desmontar(tester);
      });
    });

    group('interruptor apagado', () {
      setUp(() => HomeShell.pantallaNoriZona = false);

      testWidgets('tiene «Apariencia» también con el interruptor apagado; '
          'tocarla abre AparienciaScreen', (tester) async {
        final l = await textos();
        await montar(tester);
        await abrirMenu(tester, l);

        final apariencia = lookupNordayCoreLocalizations(
          const Locale('es'),
        ).aparienciaTitulo;
        expect(find.text(apariencia), findsOneWidget);
        expect(find.text('Colección'), findsNothing);

        await tester.tap(find.text(apariencia));
        await asentar(tester);
        expect(find.byType(AparienciaScreen), findsOneWidget);
        await desmontar(tester);
      });
    });
  });
}
