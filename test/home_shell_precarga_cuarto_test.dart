import 'package:flutter/material.dart';
// Dependencia del core, no de la app: sólo se usa para simular el token.
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:habitos_app_mobile/widgets/permiso_avisos.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El cuarto de Nori se precarga una vez, tras el primer fotograma, y sólo con
/// la pantalla de Nori nueva (H39).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final actualizacionOriginal = HomeShell.comprobarActualizacion;
  final precargaOriginal = HomeShell.precargarElCuarto;
  final zonaOriginal = HomeShell.pantallaNoriZona;
  final ids = <int>[];

  setUp(() {
    ids.clear();
    SharedPreferences.setMockInitialValues({'usuarioId': 7});
    FlutterSecureStorage.setMockInitialValues({'token': 'token-de-prueba'});
    HomeShell.comprobarActualizacion = (_) async {};
    HomeShell.precargarElCuarto = (_, usuarioId) async {
      ids.add(usuarioId);
    };
    PermisoAvisos.concedido = () async => true;
  });

  tearDown(() {
    HomeShell.comprobarActualizacion = actualizacionOriginal;
    HomeShell.precargarElCuarto = precargaOriginal;
    HomeShell.pantallaNoriZona = zonaOriginal;
    PermisoAvisos.reiniciarParaTest();
  });

  Future<void> montar(WidgetTester tester) async {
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
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }

  testWidgets('con la pantalla de Nori nueva se precarga una vez', (
    tester,
  ) async {
    HomeShell.pantallaNoriZona = true;
    await montar(tester);
    await tester.pump();
    expect(ids, [7]);
  });

  testWidgets('sin la pantalla de Nori nueva no se precarga', (tester) async {
    HomeShell.pantallaNoriZona = false;
    await montar(tester);
    await tester.pump();
    expect(ids, isEmpty);
  });
}
