import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';
import 'package:habitos_app_mobile/widgets/hoja_meta_minutos.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

void main() {
  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  testWidgets('la hoja de la meta es la de Habits: forma, fondo y barrita del '
      'tema (T-190)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...NordayCoreLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => mostrarHojaMetaMinutos(context, inicial: 45),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    final hoja = tester.widget<BottomSheet>(find.byType(BottomSheet));
    expect(hoja.shape, isNull);
    // El fondo lo resuelve el tema, no la hoja.
    expect(
      hoja.backgroundColor,
      Theme.of(
        tester.element(find.byType(BottomSheet)),
      ).bottomSheetTheme.modalBackgroundColor,
    );
    expect(hoja.showDragHandle, isTrue);
  });
}
