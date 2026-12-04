import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/models/hoy.dart';
import 'package:habitos_app_mobile/widgets/identidad_ui.dart';
import 'package:habitos_app_mobile/widgets/tira_semana.dart';

/// La tira de siete días, con sus flechas de semana en los extremos. A 360 de
/// ancho, con el mismo relleno lateral de Hoy, no puede desbordar en ninguna
/// identidad.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  final dias = [
    for (var i = 0; i < 7; i++)
      DiaTira(fecha: '2026-10-${12 + i}', avance: i.isEven ? 0.5 : null),
  ];

  TiraSemana tira({VoidCallback? anterior, VoidCallback? siguiente}) =>
      TiraSemana(
        dias: dias,
        diaSeleccionado: 2,
        indiceHoy: 2,
        onSeleccionar: (_) {},
        onSemanaAnterior: anterior ?? () {},
        onSemanaSiguiente: siguiente ?? () {},
      );

  Widget montar(Widget child) => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: child,
      ),
    ),
  );

  testWidgets('hay una flecha a cada lado, y cada una llama a su callback', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    var anterior = 0;
    var siguiente = 0;

    await tester.pumpWidget(
      montar(tira(anterior: () => anterior++, siguiente: () => siguiente++)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Semana anterior'));
    expect(anterior, 1);
    expect(siguiente, 0);

    await tester.tap(find.byTooltip('Semana siguiente'));
    expect(siguiente, 1);
    expect(anterior, 1);
  });

  testWidgets('a 360 de ancho no desborda en ninguna identidad', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(montar(tira()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: codigo);

      // Un texto que no cabe se parte o se recorta sin dar error: se mide.
      // La columna de cada día mide (360 - 32 de relleno - 96 de flechas) / 7.
      const columna = (360 - 32 - 96) / 7;
      final textos = find.descendant(
        of: find.byType(TiraSemana),
        matching: find.byType(Text),
      );
      for (var i = 0; i < textos.evaluate().length; i++) {
        expect(
          tester.getSize(textos.at(i)).width,
          lessThanOrEqualTo(columna + 0.5),
          reason: '$codigo, texto $i',
        );
      }
    }
  });

  group('número del día con letra del sistema (T-122b)', () {
    Widget conEscala(double escala) => montar(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(escala)),
          child: tira(),
        ),
      ),
    );

    testWidgets('con letra a 2,5 el número cabe en su cuadro, en las tres', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      for (final codigo in catalogoIdentidades.keys) {
        aplicarIdentidadEquipada(codigo);
        await tester.pumpWidget(conEscala(2.5));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: codigo);

        for (var d = 12; d < 19; d++) {
          // El cuadro recorta el tamaño que informa el texto, así que se
          // exige el FittedBox y se mide con las esquinas ya transformadas.
          expect(
            find.ancestor(
              of: find.text('$d'),
              matching: find.byWidgetPredicate(
                (w) => w is FittedBox && w.fit == BoxFit.scaleDown,
              ),
            ),
            findsOneWidget,
            reason: '$codigo, $d FittedBox',
          );
          final texto = Rect.fromPoints(
            tester.getTopLeft(find.text('$d')),
            tester.getBottomRight(find.text('$d')),
          );
          final cuadro = tester.getRect(
            find.ancestor(
              of: find.text('$d'),
              matching: find.byType(AnimatedContainer),
            ),
          );
          expect(cuadro.width, closeTo(32, 0.01), reason: '$codigo, $d');
          // El desvío de la cifra (Dulce) la corre una fracción de em.
          expect(
            texto.left,
            greaterThanOrEqualTo(cuadro.left - 3),
            reason: '$codigo, $d izquierda',
          );
          expect(
            texto.right,
            lessThanOrEqualTo(cuadro.right + 3),
            reason: '$codigo, $d derecha',
          );
          expect(texto.height, lessThanOrEqualTo(cuadro.height + 0.5));
        }
      }
    });

    testWidgets('con letra normal el número mide lo que un Text sin ajuste', (
      tester,
    ) async {
      aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
      await tester.pumpWidget(montar(tira()));
      await tester.pumpAndSettle();

      final estilo = tester.widget<Text>(find.text('12')).style;
      final medido = tester.getSize(find.text('12'));

      final p = TextPainter(
        text: TextSpan(text: '12', style: estilo),
        textDirection: TextDirection.ltr,
      )..layout();
      expect(medido.width, closeTo(p.width, 0.01));
      expect(medido.height, closeTo(p.height, 0.01));
    });
  });

  group('cifra del día centrada', () {
    /// Lo que la cifra «12» se corre en x, según el Transform que la envuelve.
    /// Sin Transform, 0.
    double desplazamientoDe(WidgetTester tester, String cifra) {
      final transforms = find.ancestor(
        of: find.text(cifra),
        matching: find.byType(Transform),
      );
      if (transforms.evaluate().isEmpty) return 0;
      return tester
          .widget<Transform>(transforms.first)
          .transform
          .getTranslation()
          .x;
    }

    testWidgets('en Dulce, el número se corre 0,12 em a la izquierda', (
      tester,
    ) async {
      aplicarIdentidadEquipada('TEMA_DULCE');
      final tamano = AppTheme.deTema(
        temaEquipadoNotifier.value,
      ).textTheme.titleMedium!.fontSize!;

      await tester.pumpWidget(montar(tira()));
      await tester.pumpAndSettle();

      expect(desplazamientoDe(tester, '12'), closeTo(-0.12 * tamano, 0.01));
    });

    testWidgets('en Profundidad y Neotokyo+, el número no se mueve', (
      tester,
    ) async {
      for (final codigo in ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS']) {
        aplicarIdentidadEquipada(codigo);
        await tester.pumpWidget(montar(tira()));
        await tester.pumpAndSettle();

        expect(desplazamientoDe(tester, '12'), 0, reason: codigo);
      }
    });

    test(
      'desvioCifra: Caveat corre 0,12 em a la izquierda; las demás, nada',
      () {
        final dulce = catalogoIdentidades['TEMA_DULCE']!;
        expect(desvioCifra(dulce, 20), closeTo(-2.4, 1e-9));

        for (final codigo in ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS']) {
          expect(desvioCifra(catalogoIdentidades[codigo]!, 20), 0);
        }
      },
    );
  });
}
