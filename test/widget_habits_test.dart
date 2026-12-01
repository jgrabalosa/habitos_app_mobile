import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/services/widget_habits.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// El arranque del widget de Nori (T-009a): tras [iniciarWidgetHabits],
/// `WidgetNori` queda iniciado y con el nombre completo del receptor. Se usan
/// los seams del core para no tocar la plataforma.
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

  test('iniciarWidgetHabits arranca WidgetNori', () async {
    final repintados = <String>[];
    WidgetNori.repintar = (nombre) async => repintados.add(nombre);

    iniciarWidgetHabits();
    await WidgetNori.pendiente;

    expect(WidgetNori.iniciado, isTrue);
    expect(repintados, [receptorWidgetNori]);
  });

  test('el receptor se pasa con su nombre completo, no el corto', () async {
    final repintados = <String>[];
    WidgetNori.repintar = (nombre) async => repintados.add(nombre);

    iniciarWidgetHabits();
    await WidgetNori.pendiente;

    expect(receptorWidgetNori, 'com.norday.habitos.widget.NoriWidgetReceiver');
    expect(
      WidgetNori.parametroDeRepintado(receptorWidgetNori).qualifiedAndroidName,
      receptorWidgetNori,
    );
  });
}
