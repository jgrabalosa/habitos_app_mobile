import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/widgets/pausa_habito.dart';
import 'package:norday_flutter_core/models/escaparate_tienda.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final inventarioOriginal = PausaHabito.inventario;
  final desactivarOriginal = PausaHabito.desactivar;
  tearDown(() {
    PausaHabito.inventario = inventarioOriginal;
    PausaHabito.desactivar = desactivarOriginal;
  });

  List<dynamic> conPausas(int cantidad) => [
    {
      'producto': {'codigo': 'PAUSA_HABITO'},
      'cantidad': cantidad,
    },
  ];

  Future<AppLocalizations> cargarL() =>
      AppLocalizations.delegate.load(const Locale('es'));

  /// Abre la ventana de pausa desde un botón y deja el resultado en [resultado].
  Future<void> abrir(
    WidgetTester tester,
    List<bool?> resultado, {
    VoidCallback? alIrANori,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...NordayCoreLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                resultado.add(
                  await pausarHabito(
                    context,
                    usuarioId: 7,
                    habitoId: 3,
                    nombre: 'Leer',
                    alIrANori: alIrANori,
                  ),
                );
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'con pausas ofrece «Pausar (usa 1)»; al aceptar desactiva y devuelve true',
    (tester) async {
      final l = await cargarL();
      PausaHabito.inventario = (_) async => conPausas(1);
      final desactivados = <int>[];
      PausaHabito.desactivar = (id) async {
        desactivados.add(id);
      };
      final resultado = <bool?>[];

      await abrir(tester, resultado);
      expect(find.text(l.pausaBotonPausar), findsOneWidget);

      await tester.tap(find.text(l.pausaBotonPausar));
      await tester.pumpAndSettle();

      expect(desactivados, [3]);
      expect(resultado, [true]);
    },
  );

  testWidgets('sin pausas ofrece «Ir a la tienda» y no desactiva', (
    tester,
  ) async {
    final l = await cargarL();
    PausaHabito.inventario = (_) async => [];
    final desactivados = <int>[];
    PausaHabito.desactivar = (id) async {
      desactivados.add(id);
    };
    final resultado = <bool?>[];

    await abrir(tester, resultado);
    expect(find.text(l.pausaBotonTienda), findsOneWidget);
    expect(find.text(l.pausaBotonPausar), findsNothing);

    await tester.tap(find.text(l.cancelar));
    await tester.pumpAndSettle();
    expect(desactivados, isEmpty);
  });

  testWidgets('cancelar devuelve false y no desactiva', (tester) async {
    final l = await cargarL();
    PausaHabito.inventario = (_) async => conPausas(2);
    final desactivados = <int>[];
    PausaHabito.desactivar = (id) async {
      desactivados.add(id);
    };
    final resultado = <bool?>[];

    await abrir(tester, resultado);
    await tester.tap(find.text(l.cancelar));
    await tester.pumpAndSettle();

    expect(desactivados, isEmpty);
    expect(resultado, [false]);
  });

  /// «Ir a la tienda» sin pausas (T-147). Los datos de la tienda se sustituyen
  /// para no tocar la red.
  group('«Ir a la tienda»', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      TiendaScreen.obtenerSaldo = (_) async => 0;
      TiendaScreen.obtenerCatalogo = () async => [];
      TiendaScreen.obtenerInventario = (_) async => [];
    });

    tearDown(() => TiendaScreen.reiniciarParaTest());

    Future<TiendaScreen> irALaTienda(
      WidgetTester tester, {
      VoidCallback? alIrANori,
    }) async {
      final l = await cargarL();
      PausaHabito.inventario = (_) async => [];
      final resultado = <bool?>[];

      await abrir(tester, resultado, alIrANori: alIrANori);
      await tester.tap(find.text(l.pausaBotonTienda));
      // Como en `home_shell_nori_zona_test.dart`: deja llegar los datos
      // falsos de la tienda (y sus letras) sin esperar a que se asiente.
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      return tester.widget<TiendaScreen>(find.byType(TiendaScreen));
    }

    /// Deja acabar la carga de las letras del escaparate, que avisa al motor
    /// de un cambio de fuentes y deja un frame pendiente, y desmonta.
    Future<void> desmontar(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
    }

    testWidgets('con la pantalla de Nori nueva, el escaparate en «Comida y '
        'pausas», con la vuelta a Nori', (tester) async {
      void alIrANori() {}
      final tienda = await irALaTienda(tester, alIrANori: alIrANori);

      expect(tienda.escaparate, isTrue);
      expect(tienda.pestanaInicial, PestanaTienda.comida);
      expect(tienda.alIrANori, same(alIrANori));
      await desmontar(tester);
    });

    testWidgets('sin ella, la tienda de siempre', (tester) async {
      final tienda = await irALaTienda(tester);

      expect(tienda.escaparate, isFalse);
      expect(tienda.alIrANori, isNull);
      await desmontar(tester);
    });
  });
}
