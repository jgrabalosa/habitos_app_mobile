import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';

/// T-048: los textos de los «?» cuentan lo que pasa de verdad (el ritmo se
/// pone al día al cerrar el periodo, la semana va de lunes a domingo, cuánto
/// crece Nori), y las claves de rachas que ya no se usan no vuelven.
void main() {
  const textos = {
    'es': (
      ritmo:
          'Tu ritmo junta el de todos tus hábitos. Se pone al día al acabar '
          'cada día, y en los semanales al acabar la semana: sube deprisa '
          'cuando cumples y baja despacio si fallas.',
      ritmoHabito:
          'Se pone al día al acabar cada día (cada semana, si es semanal). '
          'Sube deprisa cuando cumples y baja despacio si fallas.',
      flexibles:
          'Tus semanales fuera de su día. Hazlos cuando quieras antes del '
          'domingo: cuenta llegar al objetivo de la semana, y si llegas, '
          '+20 % de monedas. No hace falta para terminar el día.',
      xp:
          'La experiencia de Nori. Sube 5 por cada hábito que cumples, '
          '15 por cada comida, hasta 3 al día, y también con tus '
          'sesiones de Norday Focus. Nori es cría en el nivel 3 y adulto '
          'en el 11.',
      animo:
          'Nori se alegra en cuanto das un paso y está radiante cuando '
          'cumples todo lo de hoy: tus hábitos y, si usas Norday Focus, '
          '50 minutos de concentración. Si no has empezado, se duerme; '
          'tras tres días sin nada, se pone triste.',
      frecuencia:
          'Diario: cada día. Semanal: unas veces por semana, de lunes a '
          'domingo, los días que mejor te vengan.',
    ),
    'en': (
      ritmo:
          'Your pace brings all your habits together. It updates when each '
          'day ends, and for weekly habits when the week ends: it rises fast '
          "when you follow through and dips slowly when you don't.",
      ritmoHabito:
          'It updates when each day ends (each week, if it\'s weekly). It '
          "rises fast when you follow through and dips slowly when you don't.",
      flexibles:
          'Your weekly habits on their off days. Do them whenever you like '
          "before Sunday: reaching the week's goal counts, and if you get "
          "there, +20% coins. You don't need them to finish the day.",
      xp:
          "Nori's experience. It goes up 5 for each habit you complete, "
          "15 for each meal, up to 3 a day, and with your Norday Focus "
          "sessions too. Nori is a hatchling at level 3 and an adult at "
          "level 11.",
      animo:
          "Nori cheers up as soon as you take a step and is beaming when "
          "you finish everything for today: your habits and, if you use "
          "Norday Focus, 50 minutes of focus. If you haven't started, he "
          "dozes off; after three days with nothing, he gets sad.",
      frecuencia:
          'Daily: every day. Weekly: a few times a week, Monday to Sunday, on '
          'whichever days suit you.',
    ),
    'pt': (
      ritmo:
          'O teu ritmo junta o de todos os teus hábitos. Atualiza-se no fim '
          'de cada dia e, nos semanais, no fim da semana: sobe depressa '
          'quando cumpres e desce devagar se falhares.',
      ritmoHabito:
          'Atualiza-se no fim de cada dia (de cada semana, se for semanal). '
          'Sobe depressa quando cumpres e desce devagar se falhares.',
      flexibles:
          'Os teus semanais fora do dia deles. Faz quando quiseres antes de '
          'domingo: conta chegar ao objetivo da semana e, se chegares, '
          '+20 % de moedas. Não é preciso para terminar o dia.',
      xp:
          'A experiência do Nori. Sobe 5 por cada hábito que cumpres, 15 '
          'por cada refeição, até 3 por dia, e também com as tuas '
          'sessões do Norday Focus. O Nori é cria no nível 3 e adulto no '
          '11.',
      animo:
          'O Nori anima-se assim que dás um passo e fica radiante quando '
          'cumpres tudo o que é de hoje: os teus hábitos e, se usas o '
          'Norday Focus, 50 minutos de concentração. Se ainda não '
          'começaste, adormece; ao fim de três dias sem nada, fica '
          'triste.',
      frecuencia:
          'Diário: todos os dias. Semanal: algumas vezes por semana, de '
          'segunda a domingo, nos dias que te derem mais jeito.',
    ),
  };

  test(
    'los textos de las ayudas cuentan lo que pasa, en los tres idiomas',
    () async {
      const topes = {
        'es': 'hasta 3 al día',
        'en': 'up to 3 a day',
        'pt': 'até 3 por dia',
      };
      for (final MapEntry(key: idioma, value: tope) in topes.entries) {
        final l = await AppLocalizations.delegate.load(Locale(idioma));
        expect(l.comoFuncionaNoriCuerpo, contains(tope), reason: idioma);
      }
      for (final MapEntry(key: idioma, value: t) in textos.entries) {
        final l = await AppLocalizations.delegate.load(Locale(idioma));
        expect(l.ritmoExplicacion, t.ritmo, reason: idioma);
        expect(l.ritmoExplicacionHabito, t.ritmoHabito, reason: idioma);
        expect(l.dashAyudaFlexibles, t.flexibles, reason: idioma);
        expect(l.mascotaAyudaXp, t.xp, reason: idioma);
        expect(l.mascotaAyudaAnimo, t.animo, reason: idioma);
        expect(l.habAyudaFrecuencia, t.frecuencia, reason: idioma);
      }
    },
  );

  test('los premios por días no piden que sean seguidos', () async {
    // Los hitos cuentan los días hechos en total (HITO_DIAS_HECHOS).
    const seguidos = {
      'es': 'seguidos o no',
      'en': 'in a row or not',
      'pt': 'seguidos ou não',
    };
    for (final MapEntry(key: idioma, value: texto) in seguidos.entries) {
      final l = await AppLocalizations.delegate.load(Locale(idioma));
      expect(l.comoFuncionaPuntosCuerpo, contains(texto), reason: idioma);
      expect(l.comoFuncionaPuntosCuerpo, contains('365'), reason: idioma);
    }
  });

  test('T-203: las ayudas ya no hablan de «al marcar» ni de «temas»', () async {
    const marcar = {
      'es': 'al marcar',
      'en': 'when you check',
      'pt': 'ao marcar',
    };
    const temas = {'es': 'temas', 'en': 'themes', 'pt': 'temas'};
    for (final idioma in marcar.keys) {
      final l = await AppLocalizations.delegate.load(Locale(idioma));
      expect(
        l.detAyudaSatisfaccion.toLowerCase(),
        isNot(contains(marcar[idioma])),
        reason: idioma,
      );
      expect(
        l.comoFuncionaPuntosCuerpo.toLowerCase(),
        isNot(contains(temas[idioma])),
        reason: idioma,
      );
    }
  });

  test('las claves de rachas sin uso ya no están en ningún ARB', () {
    const quitadas = [
      'detAyudaRacha',
      'detAyudaRachaEtiqueta',
      'detRachaActual',
      'detMejorRacha',
    ];
    for (final idioma in textos.keys) {
      final arb =
          jsonDecode(File('lib/l10n/app_$idioma.arb').readAsStringSync())
              as Map<String, dynamic>;
      for (final clave in quitadas) {
        expect(arb.containsKey(clave), isFalse, reason: '$clave en $idioma');
      }
      // No se toca: la usa registrarTextosHabits como `eliminarCuenta`.
      expect(arb.containsKey('eliminarCuentaCuerpo'), isTrue, reason: idioma);
    }
  });
}
