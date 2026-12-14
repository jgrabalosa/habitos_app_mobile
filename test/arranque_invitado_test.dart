import 'dart:convert';

import 'package:flutter/material.dart';
// Dependencia del core, no de la app: sólo se usa para simular el almacén.
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
// Dependencias del core, no de la app: solo para simular el catálogo.
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:http/testing.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/main.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El arranque sin sesión (D-99, T-170): con un invitado guardado se entra con
/// él; sin él, la bienvenida; con la sesión caducada, el login.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final entrarOriginal = SplashScreen.entrarComoInvitado;
  final minimaOriginal = VersionMinimaService.pedirVersionMinima;
  final instaladaOriginal = VersionMinimaService.leerVersionInstalada;
  var llamadas = 0;

  // La elección de identidad pide el catálogo: sin él no pinta «Ya tengo
  // cuenta». El cliente del core se crea dentro de la zona con el falso.
  final falso = MockClient((p) async {
    final catalogo = [
      for (final c in ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE'])
        {'codigo': c, 'productoId': c.length, 'activo': true},
    ];
    return http.Response(jsonEncode(catalogo), 200);
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  void invitadoQueEntra({bool esNuevo = true, bool? posee = false}) {
    SplashScreen.entrarComoInvitado = () async {
      llamadas++;
      return (
        usuario: Usuario(
          usuarioId: 5,
          nombre: 'Invitado',
          username: 'invitado5',
          email: 'x@norday.invalid',
          token: 't',
          proveedorAuth: 'INVITADO',
        ),
        esNuevo: esNuevo,
        posee: posee,
      );
    };
  }

  setUp(() {
    llamadas = 0;
    ApiServiceCore.appId = 'habitos';
    VersionMinimaService.pedirVersionMinima = (_) async => 0;
    VersionMinimaService.leerVersionInstalada = () async => 1;
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    SplashScreen.entrarComoInvitado = entrarOriginal;
    VersionMinimaService.pedirVersionMinima = minimaOriginal;
    VersionMinimaService.leerVersionInstalada = instaladaOriginal;
  });

  Future<void> arrancar(WidgetTester tester) async {
    // Un móvil de verdad: la superficie por defecto de los tests es baja.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        locale: const Locale('es'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...NordayCoreLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SplashScreen(),
      ),
    );
    // La duración mínima del splash, y después la navegación.
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<bool?> marca() async => (await SharedPreferences.getInstance())
      .getBool('invitado_arranque_hecho');

  testWidgets('sin token y sin invitado guardado: la bienvenida, sin entrar '
      'como invitado y sin escribir la marca', (tester) async {
    invitadoQueEntra();
    await arrancar(tester);

    expect(llamadas, 0);
    expect(find.byType(BienvenidaScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(await marca(), isNull);
  });

  testWidgets('con resena_dias_uso y la marca de antes: la bienvenida', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'resena_dias_uso': 3,
      'invitado_arranque_hecho': true,
    });
    invitadoQueEntra();
    await arrancar(tester);

    expect(llamadas, 0);
    expect(find.byType(BienvenidaScreen), findsOneWidget);
  });

  testWidgets('con un invitado guardado entra con él, sin «Ya tengo cuenta»', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'invitado_secreto': 'a' * 43,
      'invitado_usuario_id': '5',
    });
    invitadoQueEntra(esNuevo: false);
    await arrancar(tester);

    expect(llamadas, 1);
    expect(find.byType(BienvenidaScreen), findsNothing);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(EleccionIdentidadScreen), findsOneWidget);
    expect(find.text('Ya tengo cuenta'), findsNothing);
    expect(await marca(), isNull);
  });

  testWidgets('si entrar con el invitado guardado lanza: la bienvenida', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'invitado_secreto': 'a' * 43,
      'invitado_usuario_id': '5',
    });
    SplashScreen.entrarComoInvitado = () async {
      llamadas++;
      throw Exception('sin red');
    };
    await arrancar(tester);

    expect(llamadas, 1);
    expect(find.byType(BienvenidaScreen), findsOneWidget);
  });

  testWidgets('con la sesión caducada: el login con el aviso', (tester) async {
    // Un token que no es un JWT legible cuenta como caducado.
    FlutterSecureStorage.setMockInitialValues({'token': 'caducado'});
    invitadoQueEntra();
    await arrancar(tester);

    expect(llamadas, 0);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(BienvenidaScreen), findsNothing);
  });
}
