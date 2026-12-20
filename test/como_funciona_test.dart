import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/como_funciona_screen.dart';
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:norday_flutter_core/services/escribir_a_norday.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// «Cómo funciona»: la entrada del menú y la pantalla de ocho apartados.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;

  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  Widget app(Widget home, {Locale locale = const Locale('es')}) => MaterialApp(
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    locale: locale,
    localizationsDelegates: [
      ...AppLocalizations.localizationsDelegates,
      ...NordayCoreLocalizations.localizationsDelegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    // H38: el fondo de la identidad anima en bucle y `pumpAndSettle` no
    // terminaría; con «reducir movimiento» queda quieto.
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    ),
    home: home,
  );

  Future<void> pantalla(
    WidgetTester tester, {
    Locale locale = const Locale('es'),
    ApartadoComoFunciona? abierto,
    ValueChanged<bool>? alVerPista,
    Future<bool> Function(int)? hayHabitos,
    List<String>? medidos,
  }) async {
    // Alta, para que el ListView construya los ocho apartados y los botones.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        ComoFuncionaScreen(
          usuarioId: 1,
          abierto: abierto,
          alVerPista: alVerPista,
          cargarHayHabitos: hayHabitos ?? (_) async => true,
          medir: (id) async => medidos?.add(id),
        ),
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('el menú', () {
    Future<void> abrirMenu(WidgetTester tester) async {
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
    }

    testWidgets('«Cómo funciona» va tras «Mi cuenta», la última del Menú', (
      tester,
    ) async {
      await abrirMenu(tester);
      final entrada = find.text('Cómo funciona');
      expect(entrada, findsOneWidget);
      expect(
        find.descendant(
          of: find.ancestor(of: entrada, matching: find.byType(InkWell)),
          matching: find.byIcon(LucideIcons.circleQuestionMark),
        ),
        findsOneWidget,
      );
      const es = Locale('es');
      final perfil = lookupAppLocalizations(es).perfilTitulo;
      final y = tester.getTopLeft(entrada).dy;
      expect(tester.getTopLeft(find.text(perfil)).dy, lessThan(y));
      // T-266: «Cerrar sesión» ya no está en el Menú, así que nada va después.
      expect(find.text('Cerrar sesión'), findsNothing);
      final ultima = find.descendant(
        of: find.byKey(const Key('panel_menu_norday')),
        matching: find.byType(InkWell),
      );
      expect(
        tester.getTopLeft(ultima.last).dy,
        lessThanOrEqualTo(tester.getTopLeft(entrada).dy),
      );
    });

    testWidgets('pulsarla abre ComoFuncionaScreen', (tester) async {
      await abrirMenu(tester);
      await tester.tap(find.text('Cómo funciona'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ComoFuncionaScreen), findsOneWidget);
    });
  });

  group('la pantalla', () {
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('tiene los ocho apartados en ${locale.languageCode}', (
        tester,
      ) async {
        await pantalla(tester, locale: locale);
        final l = lookupAppLocalizations(locale);
        expect(ApartadoComoFunciona.values, hasLength(8));
        for (final a in ApartadoComoFunciona.values) {
          expect(find.text(a.titulo(l)), findsOneWidget);
          expect(a.titulo(l).trim(), isNotEmpty);
          expect(a.cuerpo(l).trim(), isNotEmpty);
        }
      });
    }

    testWidgets('los textos son distintos en cada idioma', (tester) async {
      final es = lookupAppLocalizations(const Locale('es'));
      final en = lookupAppLocalizations(const Locale('en'));
      final pt = lookupAppLocalizations(const Locale('pt'));
      for (final a in ApartadoComoFunciona.values) {
        expect(a.cuerpo(en), isNot(a.cuerpo(es)));
        expect(a.cuerpo(pt), isNot(a.cuerpo(es)));
        expect(a.cuerpo(pt), isNot(a.cuerpo(en)));
      }
    });

    testWidgets('sin apartado abierto, ningún cuerpo se ve', (tester) async {
      await pantalla(tester);
      final l = lookupAppLocalizations(const Locale('es'));
      for (final a in ApartadoComoFunciona.values) {
        expect(find.text(a.cuerpo(l)), findsNothing);
      }
    });

    testWidgets('abrir con un apartado lo despliega, y solo ese', (
      tester,
    ) async {
      await pantalla(tester, abierto: ApartadoComoFunciona.ritmo);
      final l = lookupAppLocalizations(const Locale('es'));
      expect(find.text(ApartadoComoFunciona.ritmo.cuerpo(l)), findsOneWidget);
      expect(find.text(ApartadoComoFunciona.hoy.cuerpo(l)), findsNothing);
    });

    testWidgets('desplegar otro cierra el anterior y se mide', (tester) async {
      final medidos = <String>[];
      await pantalla(
        tester,
        abierto: ApartadoComoFunciona.hoy,
        medidos: medidos,
      );
      final l = lookupAppLocalizations(const Locale('es'));
      await tester.tap(find.text(ApartadoComoFunciona.puntos.titulo(l)));
      await tester.pumpAndSettle();
      expect(find.text(ApartadoComoFunciona.puntos.cuerpo(l)), findsOneWidget);
      expect(find.text(ApartadoComoFunciona.hoy.cuerpo(l)), findsNothing);
      expect(medidos, ['como_funciona_puntos']);
    });

    testWidgets('hay ocho apartados, en el orden de la app', (tester) async {
      await pantalla(tester);
      final l = lookupAppLocalizations(const Locale('es'));
      expect(ApartadoComoFunciona.values.map((a) => a.titulo(l)), [
        'Hoy',
        'Tus hábitos',
        'Nori y su cuarto',
        'Monedas y tienda',
        'Logros',
        'El ritmo',
        'Nori en tu pantalla',
        'Tu cuenta',
      ]);
      final ys = [
        for (final a in ApartadoComoFunciona.values)
          tester.getTopLeft(find.text(a.titulo(l))).dy,
      ];
      expect(ys, orderedEquals([...ys]..sort()));
      expect(find.text('La tienda'), findsNothing);
    });

    for (final a in [
      ApartadoComoFunciona.logros,
      ApartadoComoFunciona.widget,
      ApartadoComoFunciona.cuenta,
    ]) {
      testWidgets('abrir «${a.id}» enseña su cuerpo', (tester) async {
        await pantalla(tester);
        final l = lookupAppLocalizations(const Locale('es'));
        expect(find.text(a.cuerpo(l)), findsNothing);
        await tester.ensureVisible(find.text(a.titulo(l)));
        await tester.pumpAndSettle();
        await tester.tap(find.text(a.titulo(l)));
        await tester.pumpAndSettle();
        expect(find.text(a.cuerpo(l)), findsOneWidget);
      });
    }

    test('ni «Nori» ni «Monedas» hablan de temas', () {
      const temas = {'es': 'temas', 'en': 'themes', 'pt': 'temas'};
      for (final MapEntry(key: idioma, value: palabra) in temas.entries) {
        final l = lookupAppLocalizations(Locale(idioma));
        for (final cuerpo in [
          ApartadoComoFunciona.nori.cuerpo(l),
          ApartadoComoFunciona.puntos.cuerpo(l),
        ]) {
          expect(
            cuerpo.toLowerCase(),
            isNot(contains(palabra)),
            reason: idioma,
          );
        }
      }
    });

    testWidgets('el id de medición de «Diarios y semanales»', (tester) async {
      expect(
        ApartadoComoFunciona.diarios.idMedicion,
        'como_funciona_diarios_semanales',
      );
    });
  });

  group('«Ver otra vez la guía»', () {
    testWidgets('sin quien la lance no sale', (tester) async {
      await pantalla(tester);
      expect(find.text('Ver otra vez la guía'), findsNothing);
    });

    /// Abre la pantalla, toca el botón y devuelve lo que recibió `alVerPista`.
    Future<List<bool>> tocarBoton(
      WidgetTester tester,
      Future<bool> Function(int) hayHabitos,
    ) async {
      final recibidos = <bool>[];
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ComoFuncionaScreen(
                      usuarioId: 1,
                      alVerPista: recibidos.add,
                      cargarHayHabitos: hayHabitos,
                      medir: (_) async {},
                    ),
                  ),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Ver otra vez la guía'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver otra vez la guía'));
      await tester.pumpAndSettle();
      expect(find.byType(ComoFuncionaScreen), findsNothing);
      return recibidos;
    }

    testWidgets('con hábitos sale, cierra y lanza la pista con true', (
      tester,
    ) async {
      expect(await tocarBoton(tester, (_) async => true), [true]);
    });

    testWidgets('sin hábitos sale y la pista recibe false', (tester) async {
      expect(await tocarBoton(tester, (_) async => false), [false]);
    });

    testWidgets('si falla saber si hay hábitos, sale y recibe true', (
      tester,
    ) async {
      expect(
        await tocarBoton(tester, (_) async => throw Exception('sin red')),
        [true],
      );
    });
  });

  testWidgets('en Dulce, el fondo es el papel de la identidad, no negro', (
    tester,
  ) async {
    // El fondo de Dulce solo dibuja las burbujas: el papel lo pone el
    // Scaffold. Transparente, debajo de la ruta no queda nada y se ve negro.
    aplicarIdentidadEquipada('TEMA_DULCE');
    await pantalla(tester);

    final scaffold = find.byType(Scaffold).first;
    final fondo =
        tester.widget<Scaffold>(scaffold).backgroundColor ??
        Theme.of(tester.element(scaffold)).scaffoldBackgroundColor;
    expect(fondo, temaEquipadoNotifier.value.bg);
  });

  testWidgets('cada apartado es una tarjeta de la identidad', (tester) async {
    // A mano, en Dulce eran cajas blancas sin el filo a lápiz: tapaban las
    // burbujas y parecían un corte. SuperficieIdentidad pone el lenguaje de
    // cada identidad (en Dulce, el filo rosa y la sombra a rayas).
    aplicarIdentidadEquipada('TEMA_DULCE');
    await pantalla(tester);

    expect(
      find.byType(SuperficieIdentidad),
      findsNWidgets(ApartadoComoFunciona.values.length),
    );
  });

  group('«Saber más» de un «?»', () {
    testWidgets('el del ritmo abre «Cómo funciona» con «El ritmo» desplegado', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: AyudaCampo(
                  texto: 'Texto de la ayuda',
                  etiquetaSemantica: 'Ayuda sobre el ritmo',
                  id: 'ritmo_habito',
                  alSaberMas: () =>
                      abrirComoFunciona(context, ApartadoComoFunciona.ritmo),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(LucideIcons.circleQuestionMark));
      await tester.pumpAndSettle();
      expect(find.byType(ComoFuncionaScreen), findsNothing);

      final l = lookupAppLocalizations(const Locale('es'));
      await tester.tap(
        find.text(
          NordayCoreLocalizations.of(
            tester.element(find.byType(Scaffold)),
          )!.ayudaSaberMas,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ComoFuncionaScreen), findsOneWidget);
      expect(find.text(ApartadoComoFunciona.ritmo.cuerpo(l)), findsOneWidget);
      expect(find.text(ApartadoComoFunciona.hoy.cuerpo(l)), findsNothing);
    });
  });

  group('«Escríbenos»', () {
    tearDown(reiniciarEscribirANordayParaTest);

    Future<void> pulsar(
      WidgetTester tester,
      List<Uri> lanzados,
      bool res,
    ) async {
      infoAppCorreo = () async => (app: 'Norday Habits', version: '1.0.0+1');
      sistemaCorreo = () => 'test';
      lanzarCorreo = (uri) async {
        lanzados.add(uri);
        return res;
      };
      await pantalla(tester);
      final boton = find.text('Escríbenos');
      await tester.ensureVisible(boton);
      await tester.pumpAndSettle();
      await tester.tap(boton);
      await tester.pumpAndSettle();
    }

    testWidgets('llama a escribirANorday con la dirección y el asunto', (
      tester,
    ) async {
      final lanzados = <Uri>[];
      await pulsar(tester, lanzados, true);

      expect(lanzados, hasLength(1));
      expect(lanzados.single.scheme, 'mailto');
      expect(lanzados.single.path, 'hola@norday.app');
      expect(lanzados.single.query, contains('subject=Norday%20Habits'));
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('si no hay app de correo, enseña la dirección', (tester) async {
      final lanzados = <Uri>[];
      await pulsar(tester, lanzados, false);

      expect(lanzados, hasLength(1));
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('hola@norday.app'), findsOneWidget);
    });
  });
}
