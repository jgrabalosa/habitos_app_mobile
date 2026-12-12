import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:habitos_app_mobile/widgets/identidad_ui.dart';

/// Lo semanal se marca con el tercer color de la identidad; lo diario sigue
/// con el acento principal.
void main() {
  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  Color colorDelTexto(WidgetTester tester) =>
      tester.widget<Text>(find.byType(Text)).style!.color!;

  testWidgets('el chip de un semanal escribe en semanalText', (tester) async {
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      final t = temaEquipadoNotifier.value;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ChipIdentidad(texto: 'Semanal', semanal: true)),
        ),
      );
      expect(colorDelTexto(tester), t.semanalText, reason: codigo);
      // Profundidad y Dulce no cambian: `semanalText` sigue a `streakText`.
      if (codigo != 'TEMA_NEOTOKYO_PLUS') {
        expect(colorDelTexto(tester), t.streakText, reason: codigo);
      }
    }
  });

  testWidgets('Neotokyo+: el chip semanal, filo y texto en rosa', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(body: ChipIdentidad(texto: 'Semanal', semanal: true)),
      ),
    );
    await tester.pumpAndSettle();
    const rosa = Color(0xFFFF2E88);
    expect(colorDelTexto(tester), rosa);
    final deco =
        tester.widget<Container>(find.byType(Container).first).decoration!
            as ShapeDecoration;
    expect((deco.shape as OutlinedBorder).side.color, rosa);
  });

  testWidgets('el chip de un diario no cambia', (tester) async {
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      final id = identidadEquipadaNotifier.value;
      final t = id.tokens;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ChipIdentidad(texto: 'Diario')),
        ),
      );
      final esperado = id.forma == FormaIdentidad.pill
          ? t.successText
          : t.primary;
      expect(colorDelTexto(tester), esperado, reason: codigo);
    }
  });

  testWidgets(
    'el chip de Neotokyo+ usa el espaciado de etiqueta de la identidad',
    (tester) async {
      aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
      final id = identidadEquipadaNotifier.value;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ChipIdentidad(texto: 'Diario')),
        ),
      );
      final estilo = tester.widget<Text>(find.byType(Text)).style!;
      expect(estilo.letterSpacing, closeTo(id.espaciadoEtiquetaPara(11), 1e-9));
    },
  );
}
