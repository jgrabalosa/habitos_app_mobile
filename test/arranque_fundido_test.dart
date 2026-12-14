import 'package:flutter/material.dart';
// Dependencia del core, no de la app: sólo se usa para simular el almacén.
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/main.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Del arranque a la app, con un fundido (T-195b): la ruta que sustituye al
/// splash es un `PageRouteBuilder` de `AppMovimiento.medio`, y con «reducir
/// movimiento» el corte de siempre.
class _Observador extends NavigatorObserver {
  Route<dynamic>? nueva;

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    nueva = newRoute;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final minimaOriginal = VersionMinimaService.pedirVersionMinima;
  final instaladaOriginal = VersionMinimaService.leerVersionInstalada;

  setUp(() {
    ApiServiceCore.appId = 'habitos';
    VersionMinimaService.pedirVersionMinima = (_) async => 0;
    VersionMinimaService.leerVersionInstalada = () async => 1;
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    VersionMinimaService.pedirVersionMinima = minimaOriginal;
    VersionMinimaService.leerVersionInstalada = instaladaOriginal;
  });

  Future<_Observador> arrancar(
    WidgetTester tester, {
    required bool reducir,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final observador = _Observador();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        locale: const Locale('es'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...NordayCoreLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorObservers: [observador],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reducir),
          child: child!,
        ),
        home: const SplashScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
    return observador;
  }

  testWidgets('tras onListo, la ruta es un PageRouteBuilder de AppMovimiento.'
      'medio', (tester) async {
    final obs = await arrancar(tester, reducir: false);
    final ruta = obs.nueva;
    expect(ruta, isA<PageRouteBuilder<void>>());
    final r = ruta! as PageRouteBuilder<void>;
    expect(r.transitionDuration, AppMovimiento.medio);
    expect(r.reverseTransitionDuration, AppMovimiento.medio);
  });

  testWidgets('con «reducir movimiento», las duraciones son cero y el destino '
      'sale ya', (tester) async {
    final obs = await arrancar(tester, reducir: true);
    final r = obs.nueva! as PageRouteBuilder<void>;
    expect(r.transitionDuration, Duration.zero);
    expect(r.reverseTransitionDuration, Duration.zero);
    expect(find.byType(BienvenidaScreen), findsOneWidget);
  });
}
