import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_app_mobile/l10n/app_localizations.dart';

/// T-113b: la moneda se llama «monedas» (coins, moedas), con la palabra
/// entera. Ningún texto de Habits vuelve a decir «puntos».
void main() {
  const esperado = {
    'es': (
      titulo: 'Monedas y tienda',
      pista: '¡Semana completa! Un 20 % más de monedas.',
      extra:
          'Si completas el objetivo de la semana, te llevas un 20 % más de '
          'monedas.',
    ),
    'en': (
      titulo: 'Coins and shop',
      pista: 'Week complete! 20% more coins.',
      extra: "Reach the week's goal and you get 20% more coins.",
    ),
    'pt': (
      titulo: 'Moedas e loja',
      pista: 'Semana completa! Mais 20 % de moedas.',
      extra: 'Se cumprires o objetivo da semana, ganhas mais 20 % de moedas.',
    ),
  };

  for (final e in esperado.entries) {
    test('${e.key}: los textos de la moneda dicen monedas', () async {
      final l = await AppLocalizations.delegate.load(Locale(e.key));
      expect(l.comoFuncionaPuntosTitulo, e.value.titulo);
      expect(l.pistaExtraSemana, e.value.pista);
      expect(l.habExtraSemanal, e.value.extra);
    });

    test('${e.key}: ningún valor del .arb dice puntos', () {
      final json =
          jsonDecode(File('lib/l10n/app_${e.key}.arb').readAsStringSync())
              as Map<String, dynamic>;
      final palabra = RegExp(
        r'\b(puntos?|points?|pontos?)\b',
        caseSensitive: false,
      );
      final malos = [
        for (final c in json.entries)
          if (!c.key.startsWith('@') &&
              c.value is String &&
              palabra.hasMatch(c.value as String))
            c.key,
      ];
      expect(malos, isEmpty);
    });
  }
}
