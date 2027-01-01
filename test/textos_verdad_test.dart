import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';

/// Textos que decían algo que la app no hace (repaso del 1-ene-2027).
void main() {
  Future<AppLocalizations> en(String idioma) =>
      AppLocalizations.delegate.load(Locale(idioma));

  Future<void> ninguno(
    Map<String, String> malos,
    String Function(AppLocalizations l) texto,
  ) async {
    for (final MapEntry(key: idioma, value: malo) in malos.entries) {
      expect(
        texto(await en(idioma)).toLowerCase(),
        isNot(contains(malo)),
        reason: idioma,
      );
    }
  }

  Future<void> todos(
    Map<String, String> buenos,
    String Function(AppLocalizations l) texto,
  ) async {
    for (final MapEntry(key: idioma, value: bueno) in buenos.entries) {
      expect(texto(await en(idioma)), contains(bueno), reason: idioma);
    }
  }

  test('borrar la cuenta avisa de que se va lo de todas las apps', () async {
    await todos({
      'es': 'en cada una de sus apps',
      'en': 'in each of its apps',
      'pt': 'em cada uma das suas apps',
    }, (l) => l.eliminarCuentaCuerpo);
    await ninguno({
      'es': 'rachas',
      'en': 'streaks',
      'pt': 'sequências',
    }, (l) => l.eliminarCuentaCuerpo);
  });

  test('«Pausar» está solo en el detalle del hábito', () async {
    const malos = {
      'es': 'en hábitos o',
      'en': 'in habits or',
      'pt': 'em hábitos ou',
    };
    await ninguno(malos, (l) => l.pausaProductoDesc);
    await ninguno(malos, (l) => l.pausaProductoUso);
  });

  test('en «Esta semana», el domingo también vale', () async {
    const malos = {
      'es': 'antes del domingo',
      'en': 'before sunday',
      'pt': 'antes de domingo',
    };
    await ninguno(malos, (l) => l.dashAyudaFlexibles);
    await ninguno(malos, (l) => l.pistaEstaSemana);
  });

  test('la bienvenida no promete música: solo hay efectos', () async {
    await ninguno({
      'es': 'música',
      'en': 'music',
      'pt': 'música',
    }, (l) => l.bienvenidaSonido);
  });

  test('el objetivo se llama siempre objetivo, nunca meta', () async {
    for (final idioma in ['es', 'pt']) {
      final l = await en(idioma);
      for (final texto in [
        l.minPanelHecho,
        l.minPanelHechoExceso('5 min'),
        l.minCompletarA11y('5 min'),
        l.habAplicaMinutosManana('5 min'),
        l.habAplicaManana,
        l.habAplicaLunes,
      ]) {
        expect(
          texto.toLowerCase(),
          isNot(matches(RegExp(r'\bmeta\b'))),
          reason: '$idioma: $texto',
        );
      }
    }
  });

  test('en inglés, el ritmo es «pace» y las series no son rachas', () async {
    final l = await en('en');
    for (final texto in [
      l.pistaSemanaCerrada,
      l.pausaProductoDesc,
      l.pausaCuerpo,
      l.semanaRitmo('Good pace'),
      l.comoFuncionaRitmoTitulo,
      l.comoFuncionaRitmoCuerpo,
      l.comoFuncionaPuntosCuerpo,
      l.pistaLogros,
      l.comoFuncionaLogrosCuerpo,
    ]) {
      expect(texto.toLowerCase(), isNot(contains('rhythm')));
      expect(texto.toLowerCase(), isNot(contains('streak')));
    }
  });

  test('TalkBack dice «1 día completado», en singular', () async {
    await todos({
      'es': '1 día completado ',
      'en': '1 day completed ',
      'pt': '1 dia concluído ',
    }, (l) => l.a11yResumenHeatmap(1));
    await todos({
      'es': '3 días completados ',
      'en': '3 days completed ',
      'pt': '3 dias concluídos ',
    }, (l) => l.a11yResumenHeatmap(3));
  });

  test('ningún texto lleva el apóstrofo doble, que se ve tal cual', () {
    for (final idioma in ['es', 'en', 'pt']) {
      final arb = File('lib/l10n/app_$idioma.arb').readAsStringSync();
      expect(arb, isNot(contains("''")), reason: idioma);
    }
  });
}
