import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El panel del Menú (T-188, H37): entradas de 44, iconos en el color de las
/// monedas, filo en degradado, forma de la identidad y «Cerrar sesión» con
/// confirmación.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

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

  final panel = find.byKey(const ValueKey('menu_panel'));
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

  group('«Cerrar sesión» con confirmación', () {
    testWidgets('cancelar no cierra; confirmar cierra una vez', (tester) async {
      final l = lookupAppLocalizations(const Locale('es'));
      await abrirMenu(tester, invitado: false);
      await tester.tap(find.text(l.shellCerrarSesion));
      await tester.pumpAndSettle();
      expect(find.text(l.shellCerrarSesionTitulo), findsOneWidget);
      await tester.tap(find.text(l.cancelar));
      await tester.pumpAndSettle();
      expect(cierres, 0);

      await tester.tap(find.text('menú'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.shellCerrarSesion));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(l.shellCerrarSesion),
        ),
      );
      await tester.pumpAndSettle();
      expect(cierres, 1);
    });
  });
}
