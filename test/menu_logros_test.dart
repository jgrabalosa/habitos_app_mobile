import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// D-93: en el Menú de la barra, «Mis logros» baja un puesto: Apariencia (o
/// Colección), Tienda, Mis logros, y después el filo.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> abrirMenu(WidgetTester tester) async {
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

  testWidgets('«Mis logros» va después de «Tienda» y antes del filo', (
    tester,
  ) async {
    await abrirMenu(tester);
    const es = Locale('es');
    final app = lookupAppLocalizations(es);
    final core = lookupNordayCoreLocalizations(es);

    double y(String texto) {
      final f = find.text(texto);
      expect(f, findsOneWidget, reason: texto);
      return tester.getTopLeft(f).dy;
    }

    final yTienda = y(core.tiendaTitulo);
    final yLogros = y(app.logrosTitulo);
    // Primera entrada tras el filo.
    final yDespuesDelFilo = y(app.invitarMenu);
    final primera = find.text(core.aparienciaTitulo).evaluate().isNotEmpty
        ? core.aparienciaTitulo
        : app.navColeccion;
    final yPrimera = y(primera);

    expect(yPrimera, lessThan(yTienda));
    expect(yTienda, lessThan(yLogros));
    expect(yLogros, lessThan(yDespuesDelFilo));
  });
}
