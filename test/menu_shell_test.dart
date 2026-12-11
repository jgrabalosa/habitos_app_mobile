import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El panel del Menú (T-188): entradas de 48, iconos neutros, separador con el
/// borde del tema, forma de la identidad y «Cerrar sesión» con confirmación.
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

  testWidgets('cada entrada mide al menos 48 de alto', (tester) async {
    await abrirMenu(tester, invitado: true);
    expect(entradas, findsWidgets);
    for (final e in entradas.evaluate()) {
      expect(
        tester.getSize(find.byWidget(e.widget)).height,
        greaterThanOrEqualTo(48),
      );
    }
  });

  testWidgets('iconos neutros; solo «Guarda a Nori» en acento', (tester) async {
    await abrirMenu(tester, invitado: true);
    final t = tokens(tester.element(panel));
    for (final e in entradas.evaluate()) {
      final icono = tester.widget<Icon>(
        find.descendant(
          of: find.byWidget(e.widget),
          matching: find.byType(Icon),
        ),
      );
      final esGuarda = icono.icon == LucideIcons.cloudUpload;
      expect(icono.color, esGuarda ? t.primaryTrazo : t.textMuted);
    }
  });

  testWidgets('separadores: Divider, sin degradados', (tester) async {
    await abrirMenu(tester, invitado: true);
    expect(
      find.descendant(of: panel, matching: find.byType(Divider)),
      findsNWidgets(2),
    );
    final degradados = find.descendant(
      of: panel,
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).gradient is LinearGradient,
      ),
    );
    expect(degradados, findsNothing);
  });

  testWidgets('sin invitado, un solo separador', (tester) async {
    await abrirMenu(tester, invitado: false);
    expect(
      find.descendant(of: panel, matching: find.byType(Divider)),
      findsOneWidget,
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
