import 'dart:async';

import 'package:habitos_app_mobile/screens/home_shell.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// Lo que vale para todos los tests (`flutter test` lo carga antes de cada
/// fichero de esta carpeta).
///
/// «¿Cómo nos conociste?» (D-132) sale al abrir la app una vez por móvil y,
/// como cada test empieza con las preferencias vacías, taparía la app en
/// todos: aquí se apaga, y `home_shell_como_nos_conociste_test.dart` pone la
/// de verdad. La tarjeta de valorar de Google Play no existe en los tests:
/// tampoco (`valoracion_play_test.dart` la cuenta).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  HomeShell.preguntarComoNosConociste = (_) async => false;
  ComoNosConociste.enviarAlBackend = (_) async {};
  ValoracionPlay.solicitar = () async {};
  await testMain();
}
