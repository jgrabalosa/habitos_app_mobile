import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/widgets/identidad_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// H38: la firma de cada identidad en los títulos de sección. (La pestaña
/// elegida de la barra de abajo está en el core desde la D-158.)
void main() {
  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  Widget app(Widget hijo, {double letra = 1}) => MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(letra)),
      child: child!,
    ),
    home: Scaffold(body: hijo),
  );

  testWidgets('Antetitulo va dentro de TituloConFirma', (tester) async {
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(app(const Antetitulo('Hoy')));
      expect(find.byType(TituloConFirma), findsOneWidget, reason: codigo);
      expect(find.text('HOY'), findsOneWidget, reason: codigo);
    }
  });

  testWidgets('Antetitulo centrado va sin firma', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    await tester.pumpWidget(
      app(const Antetitulo('Semana', textAlign: TextAlign.center)),
    );
    expect(find.byType(TituloConFirma), findsNothing);
    expect(find.byIcon(LucideIcons.sparkle), findsNothing);
  });

  testWidgets('el título de una sección lleva la firma y no mueve el resto', (
    tester,
  ) async {
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        app(
          TituloSeccion(
            titulo: 'Hoy',
            contador: '1 de 4',
            tooltip: 'Plegar',
            plegada: false,
            alPlegar: () {},
          ),
        ),
      );
      expect(find.byType(TituloConFirma), findsOneWidget, reason: codigo);
      // Sin línea: a la derecha ya van el contador y el botón.
      expect(
        find.byKey(const ValueKey('tituloFirmaLinea')),
        findsNothing,
        reason: codigo,
      );
      final nombre = tester.getTopRight(find.text('HOY'));
      final contador = tester.getTopLeft(find.text('1 de 4'));
      // El contador sigue pegado al nombre (8 de separación).
      expect(
        contador.dx - nombre.dx,
        closeTo(AppSpacing.sm, 0.5),
        reason: codigo,
      );
      // Y el botón, en el borde derecho.
      expect(
        tester.getTopRight(find.byType(IconButton)).dx,
        lessThanOrEqualTo(800),
      );
    }
  });

  testWidgets('Nori, a la derecha del título y antes del botón', (
    tester,
  ) async {
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        app(
          TituloSeccion(
            titulo: 'Hoy',
            contador: '0 de 5',
            tooltip: 'Plegar',
            plegada: false,
            alPlegar: () {},
            acompanante: const SizedBox(key: ValueKey('nori'), width: 56),
          ),
        ),
      );
      final nori = tester.getRect(find.byKey(const ValueKey('nori')));
      expect(
        nori.left,
        greaterThan(tester.getRect(find.text('0 de 5')).right),
        reason: codigo,
      );
      expect(
        nori.right,
        lessThanOrEqualTo(tester.getRect(find.byType(IconButton)).left),
        reason: codigo,
      );
    }
  });

  testWidgets('a letra 2,0 el título no desborda, tampoco a 320 y con Nori', (
    tester,
  ) async {
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      for (final ancho in [320.0, 800.0]) {
        tester.view.physicalSize = Size(ancho, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          app(
            TituloSeccion(
              titulo: 'Completados esta semana',
              contador: '12 de 14',
              tooltip: 'Plegar',
              plegada: false,
              alPlegar: () {},
              acompanante: const SizedBox.square(dimension: 56),
            ),
            letra: 2,
          ),
        );
        expect(tester.takeException(), isNull, reason: '$codigo $ancho');
      }
    }
  });
}
