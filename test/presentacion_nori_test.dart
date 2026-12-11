import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/services/fase_nori.dart';
import 'package:habitos_app_mobile/widgets/presentacion_nori.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La presentación de tu Nori en el alta nueva (T-194): una `TarjetaNovedad`
/// con Nori en el huevo, el sonido y el botón que lleva al primer hábito. No
/// vuelve a presentar a Nori: eso lo hizo la bienvenida del core.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() {
    aplicarIdentidadEquipada(identidadInicial.codigo);
    FaseNori.reiniciarParaTest();
    faseMascotaNotifier.value = null;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FaseNori.leerMascota = (_) async => throw Exception('sin red');
  });

  /// Un botón que abre la presentación, como la abre el shell.
  Widget montar() => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: [
      ...AppLocalizations.localizationsDelegates,
      NordayCoreLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: ElevatedButton(
            onPressed: () => PresentacionNori.mostrar(context, usuarioId: 5),
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  );

  Future<void> abrir(WidgetTester tester) async {
    await tester.pumpWidget(montar());
    await tester.tap(find.text('abrir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets(
    'es una TarjetaNovedad con el título nuevo, el sonido y el botón',
    (tester) async {
      aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
      final l = await AppLocalizations.delegate.load(const Locale('es'));
      await abrir(tester);

      expect(find.byType(TarjetaNovedad), findsOneWidget);
      expect(find.text(l.presentacionTitulo), findsOneWidget);
      expect(find.text('Te presento a Nori'), findsNothing);
      expect(find.byType(SwitchListTile), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, l.bienvenidaCrear),
        findsOneWidget,
      );
    },
  );

  testWidgets('sin fase conocida, Nori va en el huevo', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    await abrir(tester);

    expect(tester.widget<NoriVestida>(find.byType(NoriVestida)).fase, 'HUEVO');
  });

  testWidgets('con la fase conocida, Nori va en esa fase', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    faseMascotaNotifier.value = 'CRIA';
    await abrir(tester);

    expect(tester.widget<NoriVestida>(find.byType(NoriVestida)).fase, 'CRIA');
  });

  testWidgets('el botón cierra la presentación', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    final l = await AppLocalizations.delegate.load(const Locale('es'));
    await abrir(tester);

    await tester.tap(find.widgetWithText(FilledButton, l.bienvenidaCrear));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(l.presentacionTitulo), findsNothing);
  });

  testWidgets('no tiene «Ahora no» y atrás no la cierra', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    final l = await AppLocalizations.delegate.load(const Locale('es'));
    await abrir(tester);

    expect(find.byKey(const ValueKey('novedad_ahora_no')), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(l.presentacionTitulo), findsOneWidget);
  });

  testWidgets('sin emojis en el título ni en el cuerpo', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    final l = await AppLocalizations.delegate.load(const Locale('es'));
    await abrir(tester);

    for (final texto in [l.presentacionTitulo, l.bienvenidaCuerpo]) {
      expect(texto.contains('🎉'), isFalse, reason: texto);
      expect(texto.contains('🐣'), isFalse, reason: texto);
    }
  });
}
