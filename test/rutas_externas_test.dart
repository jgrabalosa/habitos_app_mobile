import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/services/rutas_externas.dart';

const _uriExterna = 'glance-action://x?id=1';

Future<void> _mandarRuta(WidgetTester tester, String uri) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(
      MethodCall('pushRouteInformation', {'location': uri, 'state': null}),
    ),
    (_) {},
  );
  await tester.pump();
}

void main() {
  testWidgets('sin el observer, una ruta externa lanza (el fallo de hoy)', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Text('casa')));
    await _mandarRuta(tester, _uriExterna);
    expect(tester.takeException(), isNotNull);
  });

  testWidgets('con el observer se ignora y se apunta la URI', (tester) async {
    final apuntadas = <Uri>[];
    final o = RutasExternasIgnoradas(apuntadas.add);
    WidgetsBinding.instance.addObserver(o);
    addTearDown(() => WidgetsBinding.instance.removeObserver(o));

    await tester.pumpWidget(const MaterialApp(home: Text('casa')));
    await _mandarRuta(tester, _uriExterna);

    expect(tester.takeException(), isNull);
    expect(find.text('casa'), findsOneWidget);
    expect(Navigator.of(tester.element(find.text('casa'))).canPop(), isFalse);
    expect(apuntadas.map((u) => u.toString()), [_uriExterna]);
  });

  test('didPushRouteInformation devuelve true', () async {
    final o = RutasExternasIgnoradas((_) {});
    expect(
      await o.didPushRouteInformation(
        RouteInformation(uri: Uri.parse('x://y')),
      ),
      isTrue,
    );
  });

  test('RutaExternaIgnorada recorta la URI a 300 caracteres', () {
    final e = RutaExternaIgnorada('a' * 1000);
    expect(e.uri.length, 300);
    expect(e.toString(), startsWith('RutaExternaIgnorada: '));
  });

  test('apuntarRutaExterna no lanza sin Firebase', () async {
    expect(() => apuntarRutaExterna(Uri.parse('x://y')), returnsNormally);
    await Future<void>.delayed(Duration.zero);
  });

  testWidgets('registrarRutasExternas apunta el arranque con datos', (
    tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        'nordayhabitos://algo';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    final apuntadas = <Uri>[];
    registrarRutasExternas(alIgnorar: apuntadas.add);
    expect(apuntadas.map((u) => u.toString()), ['nordayhabitos://algo']);
  });

  testWidgets('registrarRutasExternas con "/" no apunta nada', (tester) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    final apuntadas = <Uri>[];
    registrarRutasExternas(alIgnorar: apuntadas.add);
    expect(apuntadas, isEmpty);
  });
}
