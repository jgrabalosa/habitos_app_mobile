import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/widgets/identidad_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// H38: la firma de cada identidad en los títulos de sección y en la pestaña
/// activa de la barra de abajo.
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

  Widget barra(IdentidadPaleta id, {int seleccionada = 0}) {
    final t = id.tokens;
    return app(
      NavigationBarTheme(
        data: barraNavegacionIdentidad(id, t, null),
        child: NavigationBar(
          selectedIndex: seleccionada,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home),
              selectedIcon: iconoPestanaActiva(id, t, Icons.home),
              label: 'Hoy',
            ),
            NavigationDestination(
              icon: const Icon(Icons.pets),
              selectedIcon: iconoPestanaActiva(id, t, Icons.pets),
              label: 'Nori',
            ),
          ],
        ),
      ),
    );
  }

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

  test('sin píldora en Profundidad y Neotokyo+; en Dulce, como antes', () {
    for (final codigo in catalogoIdentidades.keys) {
      final id = catalogoIdentidades[codigo]!;
      final b = barraNavegacionIdentidad(id, id.tokens, null);
      if (id.forma == FormaIdentidad.pill) {
        expect(b.indicatorShape, isA<BordeLapiz>(), reason: codigo);
      } else {
        expect(b.indicatorColor, Colors.transparent, reason: codigo);
        expect(
          (b.indicatorShape as OutlinedBorder).side,
          BorderSide.none,
          reason: codigo,
        );
      }
    }
  });

  testWidgets('Profundidad: icono en points y punto con resplandor', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    final id = identidadEquipadaNotifier.value;
    await tester.pumpWidget(barra(id));
    final marca = tester.widget<Container>(
      find.byKey(const ValueKey('pestanaMarca')),
    );
    final deco = marca.decoration! as BoxDecoration;
    expect(deco.color, id.tokens.points);
    expect(deco.boxShadow, isNotEmpty);
    expect(deco.boxShadow!.first.blurRadius, pestanaPuntoDifuminado);
    expect(tester.getSize(find.byKey(const ValueKey('pestanaMarca'))).width, 5);
    final icono = tester.widget<Icon>(find.byIcon(Icons.home));
    expect(icono.color, id.tokens.points);
  });

  testWidgets(
    'Neotokyo+: icono en el cian de lo hecho, con sombra y sin punto',
    (tester) async {
      aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
      final id = identidadEquipadaNotifier.value;
      await tester.pumpWidget(barra(id));
      final icono = tester.widget<Icon>(find.byIcon(Icons.home));
      expect(icono.color, const Color(0xFF00E5FF));
      expect(icono.color, id.tokens.successText);
      expect(icono.shadows!.first.color.toARGB32() & 0xFFFFFF, 0x00E5FF);
      expect(icono.shadows, isNotEmpty);
      expect(find.byKey(const ValueKey('pestanaMarca')), findsNothing);
    },
  );

  testWidgets('Dulce: icono en primaryTrazo, trazo corto y la píldora sigue', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_DULCE');
    final id = identidadEquipadaNotifier.value;
    await tester.pumpWidget(barra(id));
    final icono = tester.widget<Icon>(find.byIcon(Icons.home));
    expect(icono.color, id.tokens.primaryTrazo);
    final trazo = tester.getSize(find.byKey(const ValueKey('pestanaMarca')));
    expect(trazo.width, pestanaTrazoAncho);
    expect(trazo.height, pestanaTrazoAlto);
    expect(find.byType(NavigationIndicator), findsWidgets);
    expect(
      barraNavegacionIdentidad(id, id.tokens, null).indicatorShape,
      isA<BordeLapiz>(),
    );
  });

  testWidgets('la marca solo sale en la pestaña activa', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    await tester.pumpWidget(barra(identidadEquipadaNotifier.value));
    expect(find.byKey(const ValueKey('pestanaMarca')), findsOneWidget);
  });

  testWidgets('a letra 2,0 la barra y el título no desbordan', (tester) async {
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      final id = identidadEquipadaNotifier.value;
      await tester.pumpWidget(
        Column(textDirection: TextDirection.ltr, children: const []),
      );
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: TituloSeccion(
              titulo: 'Completados esta semana',
              contador: '12 de 14',
              tooltip: 'Plegar',
              plegada: false,
              alPlegar: () {},
            ),
            bottomNavigationBar: NavigationBarTheme(
              data: barraNavegacionIdentidad(id, id.tokens, null),
              child: NavigationBar(
                selectedIndex: 0,
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home),
                    selectedIcon: iconoPestanaActiva(id, id.tokens, Icons.home),
                    label: 'Hoy',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.pets),
                    label: 'Nori',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: codigo);
    }
  });
}
