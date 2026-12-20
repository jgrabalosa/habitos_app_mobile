import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El Menú de un invitado ofrece «Guarda a Nori» arriba del todo y no lleva
/// «Cerrar sesión» (que desde T-266 tampoco lleva el de una cuenta normal: está
/// en el Perfil).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> abrirMenu(WidgetTester tester, {required bool invitado}) async {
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
                  alCerrarSesion: () {},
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

  testWidgets('invitado: «Guarda a Nori» arriba y sin «Cerrar sesión»', (
    tester,
  ) async {
    await abrirMenu(tester, invitado: true);
    final guarda = find.text('Guarda a Nori');
    expect(guarda, findsOneWidget);
    expect(
      find.descendant(
        of: find.ancestor(of: guarda, matching: find.byType(InkWell)),
        matching: find.byIcon(LucideIcons.cloudUpload),
      ),
      findsOneWidget,
    );
    expect(find.text('Cerrar sesión'), findsNothing);
    final yLogros = tester
        .getTopLeft(
          // «Logros» está siempre en el menú y va después de «Guarda a Nori».
          find.text(lookupAppLocalizations(const Locale('es')).logrosTitulo),
        )
        .dy;
    expect(tester.getTopLeft(guarda).dy, lessThan(yLogros));
  });

  testWidgets('cuenta normal: sin «Guarda a Nori» y sin «Cerrar sesión»', (
    tester,
  ) async {
    await abrirMenu(tester, invitado: false);
    expect(find.text('Guarda a Nori'), findsNothing);
    // T-266: «Cerrar sesión» está en el Perfil, no en el Menú.
    expect(find.text('Cerrar sesión'), findsNothing);
  });
}
