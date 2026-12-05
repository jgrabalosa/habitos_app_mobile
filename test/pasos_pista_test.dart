import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/services/anclas_recorrido.dart';
import 'package:habitos_app_mobile/services/analytics_service.dart';
import 'package:habitos_app_mobile/services/pasos_pista.dart';
import 'package:habitos_app_mobile/services/recorrido_onboarding.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-125a: la pista del alta son tres pasos (check, pestaña de Nori y Menú),
/// con «Saltar» en todos.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppLocalizations l;
  late Future<void> Function(String, Map<String, Object>) original;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    original = AnalyticsHabitos.enviarEvento;
    AnalyticsHabitos.enviarEvento = (_, _) async {};
    l = await AppLocalizations.delegate.load(const Locale('es'));
  });
  tearDown(() {
    RecorridoOnboarding.instancia.terminar();
    AnalyticsHabitos.enviarEvento = original;
  });

  test('pasosPista da tres pasos con sus anclas y botones', () {
    final pasos = pasosPista(l);
    expect(pasos, hasLength(3));
    expect(pasos[0].ancla, same(AnclasRecorrido.checkHabito));
    expect(pasos[1].ancla, same(AnclasRecorrido.pestanaNori));
    expect(pasos[2].ancla, same(AnclasRecorrido.menu));
    expect(pasos.map((p) => p.textoBoton), [
      l.recSiguiente,
      l.recSiguiente,
      l.recListo,
    ]);
    expect(pasos[0].titulo, l.pistaCheckTitulo);
    expect(pasos[1].titulo, l.pistaNoriTitulo);
    expect(pasos[2].titulo, l.pistaMenuTitulo);
  });

  test('con hayHabitos en false, el paso 1 señala la pestaña Hábitos', () {
    final pasos = pasosPista(l, hayHabitos: false);
    expect(pasos, hasLength(3));
    expect(pasos[0].ancla, same(AnclasRecorrido.pestanaHabitos));
    expect(pasos[0].titulo, l.pistaCrearTitulo);
    expect(pasos[0].cuerpo, l.pistaCrearCuerpo);
    expect(pasos[0].textoBoton, l.recSiguiente);
    expect(pasos[1].ancla, same(AnclasRecorrido.pestanaNori));
    expect(pasos[2].ancla, same(AnclasRecorrido.menu));
  });

  test('con hayHabitos en true, o sin decirlo, el paso 1 es el círculo', () {
    expect(
      pasosPista(l, hayHabitos: true)[0].ancla,
      same(AnclasRecorrido.checkHabito),
    );
    expect(pasosPista(l)[0].ancla, same(AnclasRecorrido.checkHabito));
  });

  Future<void> abrir(WidgetTester tester) async {
    late BuildContext contexto;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            contexto = c;
            return Scaffold(
              body: Column(
                children: [
                  SizedBox(key: AnclasRecorrido.checkHabito, height: 40),
                  SizedBox(key: AnclasRecorrido.pestanaNori, height: 40),
                  SizedBox(key: AnclasRecorrido.menu, height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
    RecorridoOnboarding.instancia.iniciar(
      contexto,
      pasos: pasosPista(l),
      textoSaltar: l.recSaltar,
      textoContinuar: l.recSiguiente,
    );
    await tester.pump();
  }

  testWidgets('Siguiente, Siguiente y Listo terminan el recorrido', (
    tester,
  ) async {
    await abrir(tester);
    expect(find.text(l.recSaltar), findsOneWidget);
    await tester.tap(find.text(l.recSiguiente));
    await tester.pump();
    await tester.tap(find.text(l.recSiguiente));
    await tester.pump();
    expect(RecorridoOnboarding.instancia.activo, isTrue);
    await tester.tap(find.text(l.recListo));
    await tester.pump();
    expect(RecorridoOnboarding.instancia.activo, isFalse);
  });

  testWidgets('Saltar en el paso 2 termina el recorrido', (tester) async {
    await abrir(tester);
    await tester.tap(find.text(l.recSiguiente));
    await tester.pump();
    expect(find.text(l.pistaNoriTitulo), findsOneWidget);
    await tester.tap(find.text(l.recSaltar));
    await tester.pump();
    expect(RecorridoOnboarding.instancia.activo, isFalse);
  });
}
