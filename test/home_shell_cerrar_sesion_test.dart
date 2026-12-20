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
import 'package:habitos_app_mobile/widgets/permiso_avisos.dart';
import 'package:habitos_app_mobile/widgets/regalo_gorro.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cerrar sesión (desde el Perfil, T-266; antes en el Menú) lleva a la
/// bienvenida, no al login (T-170), y sin nada debajo.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final llamadaOriginal = HomeShell.comprobarActualizacion;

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

  setUp(() {
    SharedPreferences.setMockInitialValues({'usuarioId': 7});
    FlutterSecureStorage.setMockInitialValues({'token': 'token-de-prueba'});
    HomeShell.comprobarActualizacion = (_) async {};
    PermisoAvisos.concedido = () async => true;
    RegaloGorro.obtenerCatalogo = () async => [];
    RegaloGorro.obtenerInventario = (_) async => [];
  });

  tearDown(() {
    HomeShell.comprobarActualizacion = llamadaOriginal;
    PermisoAvisos.reiniciarParaTest();
    RegaloGorro.reiniciarParaTest();
  });

  Future<void> asentar(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('«Cerrar sesión» del Perfil abre la bienvenida, sin nada debajo', (
    tester,
  ) async {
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

    final l = lookupAppLocalizations(const Locale('es'));
    await tester.tap(find.text(l.navMenu));
    // Hoy tiene animaciones sin fin: pumpAndSettle no acabaría.
    await asentar(tester);
    // T-266: «Cerrar sesión» está en el Perfil, no en el Menú.
    expect(find.text('Cerrar sesión'), findsNothing);
    await tester.tap(find.text(l.perfilTitulo));
    await asentar(tester);
    await asentar(tester);
    await tester.tap(find.byKey(const Key('perfil_cerrar_sesion')));
    await asentar(tester);
    // Se confirma en el diálogo del core.
    await tester.tap(find.byKey(const Key('cerrar_sesion_confirmar')));
    await asentar(tester);
    await asentar(tester);

    expect(find.byType(BienvenidaScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    // Sin nada debajo: ni el Perfil ni la ruta del HomeShell, tampoco fuera de
    // escena (con `pushReplacement` solo se iba el Perfil).
    expect(find.byType(PerfilScreen, skipOffstage: false), findsNothing);
    expect(find.byType(HomeShell, skipOffstage: false), findsNothing);

    // La burbuja del core deja un temporizador: se desmonta y se avanza.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  });
}
