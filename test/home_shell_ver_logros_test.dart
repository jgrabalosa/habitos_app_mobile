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

/// «Ver mis logros» de la celebración (T-123e): `HomeShell` pone
/// `CelebracionService.alVerLogros` al conocer al usuario y lo quita al irse.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final llamadaOriginal = HomeShell.comprobarActualizacion;

  setUp(() {
    SharedPreferences.setMockInitialValues({'usuarioId': 7});
    FlutterSecureStorage.setMockInitialValues({'token': 'token-de-prueba'});
    HomeShell.comprobarActualizacion = (_) async {};
    PermisoAvisos.concedido = () async => true;
    RegaloGorro.obtenerCatalogo = () async => [];
    RegaloGorro.obtenerInventario = (_) async => [];
    CelebracionService.alVerLogros = null;
  });

  tearDown(() {
    CelebracionService.alVerLogros = null;
    HomeShell.comprobarActualizacion = llamadaOriginal;
    PermisoAvisos.reiniciarParaTest();
    RegaloGorro.reiniciarParaTest();
  });

  Future<void> asentar(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('con usuario, alVerLogros queda puesto y al desmontar se quita', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    expect(CelebracionService.alVerLogros, isNull);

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

    expect(CelebracionService.alVerLogros, isNotNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));

    expect(CelebracionService.alVerLogros, isNull);
  });
}
