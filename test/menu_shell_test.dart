import 'dart:convert';

import 'package:flutter/material.dart';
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
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El panel del Menú (T-188, H37; desde T-266 es `PanelMenuNorday`, del core):
/// entradas de 44, iconos en el color de las monedas, filo en degradado y
/// forma de la identidad. «Cerrar sesión» ya no está: va en el Perfil.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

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

  setUp(() => SharedPreferences.setMockInitialValues({}));

  var cierres = 0;

  Future<void> abrirMenu(WidgetTester tester, {required bool invitado}) async {
    cierres = 0;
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
                  alCerrarSesion: () => cierres++,
                  esInvitado: invitado,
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

  final panel = find.byKey(const Key('panel_menu_norday'));
  final entradas = find.descendant(of: panel, matching: find.byType(InkWell));

  testWidgets('el panel es una SuperficieIdentidad', (tester) async {
    await abrirMenu(tester, invitado: false);
    expect(tester.widget(panel), isA<SuperficieIdentidad>());
  });

  testWidgets('cada entrada mide al menos 44 de alto (y menos de 48)', (
    tester,
  ) async {
    await abrirMenu(tester, invitado: true);
    expect(entradas, findsWidgets);
    for (final e in entradas.evaluate()) {
      final alto = tester.getSize(find.byWidget(e.widget)).height;
      expect(alto, greaterThanOrEqualTo(44));
      expect(alto, lessThan(48));
    }
  });

  testWidgets('iconos en t.points; solo «Guarda a Nori» en t.primaryTrazo', (
    tester,
  ) async {
    await abrirMenu(tester, invitado: true);
    final t = tokens(tester.element(panel));
    final iconos = [
      for (final e in entradas.evaluate())
        tester.widget<Icon>(
          find.descendant(
            of: find.byWidget(e.widget),
            matching: find.byType(Icon),
          ),
        ),
    ];
    expect(iconos.length, greaterThan(1));
    for (final icono in iconos) {
      final esGuarda = icono.icon == LucideIcons.cloudUpload;
      expect(icono.color, esGuarda ? t.primaryTrazo : t.points);
    }
    expect(iconos.map((i) => i.size), everyElement(18));
  });

  Finder filos() => find.descendant(
    of: panel,
    matching: find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).gradient is LinearGradient,
    ),
  );

  testWidgets('separadores: sin Divider; con invitado, 2 filos en degradado', (
    tester,
  ) async {
    await abrirMenu(tester, invitado: true);
    expect(
      find.descendant(of: panel, matching: find.byType(Divider)),
      findsNothing,
    );
    expect(filos(), findsNWidgets(2));
    final t = tokens(tester.element(panel));
    final c = tester.widget<Container>(filos().first);
    final g = (c.decoration as BoxDecoration).gradient as LinearGradient;
    expect(g.colors[1], t.points.withValues(alpha: 0.6));
  });

  testWidgets('sin invitado, un solo filo en degradado y ningún Divider', (
    tester,
  ) async {
    await abrirMenu(tester, invitado: false);
    expect(filos(), findsOneWidget);
    expect(
      find.descendant(of: panel, matching: find.byType(Divider)),
      findsNothing,
    );
  });

  group('«Cerrar sesión» no está en el Menú: está en el Perfil (T-266)', () {
    testWidgets('el panel no lo enseña', (tester) async {
      await abrirMenu(tester, invitado: false);
      // El texto de hoy del Menú y el icono de salir.
      expect(find.text('Cerrar sesión'), findsNothing);
      expect(find.byIcon(LucideIcons.logOut), findsNothing);
      expect(cierres, 0);
    });

    Future<void> abrirPerfil(
      WidgetTester tester, {
      required String proveedor,
    }) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'usuarioId': 1,
        'proveedorAuth': proveedor,
      });
      FlutterSecureStorage.setMockInitialValues({'token': 'token-de-prueba'});
      await abrirMenu(tester, invitado: proveedor == 'INVITADO');
      final l = lookupAppLocalizations(const Locale('es'));
      await tester.tap(find.text(l.perfilTitulo));
      // El Perfil lleva el fondo de la identidad: sin pumpAndSettle.
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> desmontar(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
    }

    testWidgets('con cuenta, el Perfil lo enseña; cancelar no cierra', (
      tester,
    ) async {
      await abrirPerfil(tester, proveedor: 'LOCAL');
      expect(find.byKey(const Key('perfil_cerrar_sesion')), findsOneWidget);

      await tester.tap(find.byKey(const Key('perfil_cerrar_sesion')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('cerrar_sesion_confirmar')), findsOneWidget);
      await tester.tap(find.byKey(const Key('cerrar_sesion_cancelar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(cierres, 0);
      await desmontar(tester);
    });

    testWidgets('con cuenta, confirmar llama a alCerrarSesion una vez', (
      tester,
    ) async {
      await abrirPerfil(tester, proveedor: 'LOCAL');
      await tester.tap(find.byKey(const Key('perfil_cerrar_sesion')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const Key('cerrar_sesion_confirmar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(cierres, 1);
      await desmontar(tester);
    });

    testWidgets('el invitado no lo tiene en el Perfil', (tester) async {
      await abrirPerfil(tester, proveedor: 'INVITADO');
      expect(find.byType(PerfilScreen), findsOneWidget);
      expect(find.byKey(const Key('perfil_cerrar_sesion')), findsNothing);
      await desmontar(tester);
    });
  });
}
