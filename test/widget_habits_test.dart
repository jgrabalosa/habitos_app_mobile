import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/services/widget_habits.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// El arranque del widget de Nori (T-009a, tres receptores en T-166): tras
/// [iniciarWidgetHabits], `WidgetNori` queda iniciado y repinta los tres
/// receptores con su nombre completo. Se usan los seams del core para no tocar
/// la plataforma.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    WidgetNori.reiniciarParaTest();
    WidgetNori.guardarClave = (clave, valor) async {};
  });

  tearDown(WidgetNori.reiniciarParaTest);

  test('antes de iniciarlo, WidgetNori no está iniciado', () {
    expect(WidgetNori.iniciado, isFalse);
  });

  test(
    'iniciarWidgetHabits arranca WidgetNori con los tres receptores',
    () async {
      final repintados = <String>[];
      WidgetNori.repintar = (nombre) async => repintados.add(nombre);

      iniciarWidgetHabits();
      await WidgetNori.pendiente;

      expect(WidgetNori.iniciado, isTrue);
      expect(repintados, [
        'com.norday.habitos.widget.NoriWidgetReceiver',
        'com.norday.habitos.widget.NoriWidgetPequenoReceiver',
        'com.norday.habitos.widget.NoriWidgetAnchoReceiver',
      ]);
    },
  );

  test('cada receptor queda en su tamaño', () async {
    WidgetNori.repintar = (nombre) async {};
    WidgetNori.esAndroid = () => true;
    WidgetNori.clasesInstaladas = () async => [receptorWidgetNoriAncho];
    iniciarWidgetHabits();
    await WidgetNori.pendiente;

    expect(WidgetNori.tamanosDisponibles, TamanoWidgetNori.values);
    expect(await WidgetNori.tamanosPuestos(), {TamanoWidgetNori.grande});

    WidgetNori.clasesInstaladas = () async => [receptorWidgetNoriPequeno];
    expect(await WidgetNori.tamanosPuestos(), {TamanoWidgetNori.pequeno});

    WidgetNori.clasesInstaladas = () async => [receptorWidgetNori];
    expect(await WidgetNori.tamanosPuestos(), {TamanoWidgetNori.mediano});
  });

  test('los receptores se pasan con su nombre completo, no el corto', () {
    expect(receptorWidgetNori, 'com.norday.habitos.widget.NoriWidgetReceiver');
    for (final nombre in receptoresWidgetNori) {
      expect(
        WidgetNori.parametroDeRepintado(nombre).qualifiedAndroidName,
        nombre,
      );
    }
  });
}
