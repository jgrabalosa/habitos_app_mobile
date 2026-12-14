import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _res = 'android/app/src/main/res';

String _leer(String ruta) => File(ruta).readAsStringSync();

void main() {
  group('NoriWidget.kt (T-196)', () {
    late String kotlin;

    setUpAll(() {
      kotlin = _leer(
        'android/app/src/main/kotlin/com/norday/habitos/widget/NoriWidget.kt',
      );
    });

    test('los tamaños de letra salen de EstiloWidget, ninguno a mano', () {
      expect(RegExp(r'\d+(\.\d+)?\.sp\b').hasMatch(kotlin), isFalse);
      final tamanos = RegExp(r'fontSize = ([^,\n]+)').allMatches(kotlin);
      expect(tamanos, isNotEmpty);
      for (final m in tamanos) {
        expect(m.group(1), startsWith('EstiloWidget.LETRA_'));
      }
    });

    test('la casilla es dibujada y lo hecho usa el color de éxito', () {
      expect(kotlin, isNot(contains('"✓"')));
      // Desde T-249 la casilla es un Bitmap de `Casilla`, no drawables.
      expect(kotlin, contains('Casilla.dibujar'));
      expect(kotlin, isNot(contains('widget_casilla_')));
      expect(kotlin, contains('TextDecoration.LineThrough'));
      expect(kotlin, contains('nori_color_exito'));
    });
  });

  group('4×2 con lista (T-249)', () {
    test('los textos de «todo hecho» existen en los tres idiomas', () {
      const esperado = {
        'values': ['¡Todo hecho!', r'%1$d de %2$d hábitos hoy'],
        'values-en': ['All done!', r'%1$d of %2$d habits today'],
        'values-pt': ['Tudo feito!', r'%1$d de %2$d hábitos hoje'],
      };
      for (final e in esperado.entries) {
        final xml = _leer('$_res/${e.key}/strings.xml');
        expect(
          RegExp(
            r'<string name="widget_nori_todo_hecho">([^<]*)</string>',
          ).firstMatch(xml)?.group(1),
          e.value[0],
          reason: e.key,
        );
        expect(
          RegExp(
            r'<string name="widget_nori_x_de_y_hoy">([^<]*)</string>',
          ).firstMatch(xml)?.group(1),
          e.value[1],
          reason: e.key,
        );
      }
    });

    test('el 4×2 se estira solo hacia abajo, de 110 a 400 dp', () {
      final xml = _leer('$_res/xml/nori_widget_ancho_info.xml');
      expect(xml, contains('android:resizeMode="vertical"'));
      expect(xml, contains('android:minResizeHeight="110dp"'));
      expect(xml, contains('android:maxResizeHeight="400dp"'));
    });

    test('el manifiesto trae el receptor de segundo plano de home_widget', () {
      final manifiesto = _leer('android/app/src/main/AndroidManifest.xml');
      expect(
        manifiesto,
        contains('es.antonborri.home_widget.HomeWidgetBackgroundReceiver'),
      );
      expect(
        manifiesto,
        contains('es.antonborri.home_widget.action.BACKGROUND'),
      );
    });

    test('tocar una fila solo avisa a Dart: no marca ni llama al backend', () {
      final accion = _leer(
        'android/app/src/main/kotlin/com/norday/habitos/widget/MarcarHabitoAction.kt',
      );
      expect(accion, contains('nordayhabitos://marcar?id='));
      expect(accion, contains('HomeWidgetBackgroundIntent.getBroadcast'));
      expect(accion, isNot(contains('http')));
    });
  });

  group('«hábitos hoy» junto a las cifras (T-204)', () {
    test('el texto existe en los tres idiomas', () {
      const esperado = {
        'values': 'hábitos hoy',
        'values-en': 'habits today',
        'values-pt': 'hábitos hoje',
      };
      for (final e in esperado.entries) {
        final xml = _leer('$_res/${e.key}/strings.xml');
        final m = RegExp(
          r'<string name="widget_nori_habitos_hoy">([^<]*)</string>',
        ).firstMatch(xml);
        expect(m, isNotNull, reason: e.key);
        expect(m!.group(1), e.value, reason: e.key);
      }
    });

    test(
      '«hoy» a secas (dentro del anillo del 2×2) existe en los tres idiomas',
      () {
        const esperado = {
          'values': 'hoy',
          'values-en': 'today',
          'values-pt': 'hoje',
        };
        for (final e in esperado.entries) {
          final xml = _leer('$_res/${e.key}/strings.xml');
          final m = RegExp(
            r'<string name="widget_nori_hoy">([^<]*)</string>',
          ).firstMatch(xml);
          expect(m, isNotNull, reason: e.key);
          expect(m!.group(1), e.value, reason: e.key);
        }
      },
    );

    test('el 2×1 usa «hábitos hoy» y el 2×2 «hoy» dentro del anillo', () {
      final kotlin = _leer(
        'android/app/src/main/kotlin/com/norday/habitos/widget/NoriWidget.kt',
      );
      expect(
        kotlin,
        contains(
          'textoHoy = context.getString(R.string.widget_nori_habitos_hoy)',
        ),
      );
      final ini = kotlin.indexOf('private fun DisenoDosDos');
      final fin = kotlin.indexOf('private fun DisenoCuatroDos');
      expect(ini, greaterThan(0));
      expect(fin, greaterThan(ini));
      final dosDos = kotlin.substring(ini, fin);
      expect(dosDos, contains('R.string.widget_nori_hoy'));
      expect(dosDos, isNot(contains('R.string.widget_nori_habitos_hoy')));
    });
  });

  test('el filo de las esquinas de Neotokyo+ mide 1', () {
    for (final f in ['main', 'anti']) {
      expect(
        _leer('$_res/drawable/fondo_neon_chaflan_$f.xml'),
        contains('android:strokeWidth="1"'),
        reason: f,
      );
    }
  });

  group('previsualizaciones del selector de widgets', () {
    const infos = {
      'nori_widget_info': 'widget_nori_preview',
      'nori_widget_pequeno_info': 'widget_nori_preview_pequeno',
      'nori_widget_ancho_info': 'widget_nori_preview_ancho',
    };
    const muestras = {
      'nori_widget_info': 'widget_nori_muestra',
      'nori_widget_pequeno_info': 'widget_nori_muestra_pequeno',
      'nori_widget_ancho_info': 'widget_nori_muestra_ancho',
    };

    test('el selector enseña el widget (previewLayout) y el escritorio, '
        'un layout neutro (initialLayout) (T-257)', () {
      for (final e in infos.entries) {
        final xml = _leer('$_res/xml/${e.key}.xml');
        expect(
          xml,
          contains('android:previewLayout="@layout/${muestras[e.key]}"'),
          reason: e.key,
        );
        expect(
          xml,
          contains('android:initialLayout="@layout/${e.value}"'),
          reason: e.key,
        );
        expect(
          File('$_res/layout/${muestras[e.key]}.xml').existsSync(),
          isTrue,
          reason: e.key,
        );
        expect(
          File('$_res/layout/${e.value}.xml').existsSync(),
          isTrue,
          reason: e.key,
        );
      }
      expect(infos.values.toSet().length, 3);
      expect(muestras.values.toSet().length, 3);
    });

    test('descripciones y textos de ejemplo existen en los tres idiomas', () {
      const nombres = [
        'widget_nori_descripcion',
        'widget_nori_pequeno_descripcion',
        'widget_nori_ancho_descripcion',
        'widget_nori_muestra_fraccion',
        'widget_nori_muestra_fraccion_pequeno',
        'widget_nori_muestra_x_de_y',
        'widget_nori_muestra_habito_1',
        'widget_nori_muestra_habito_2',
        'widget_nori_muestra_habito_3_hecho',
      ];
      for (final idioma in ['values', 'values-en', 'values-pt']) {
        final xml = _leer('$_res/$idioma/strings.xml');
        for (final n in nombres) {
          expect(xml, contains('<string name="$n">'), reason: '$idioma $n');
        }
      }
      expect(
        _leer('$_res/values/strings.xml'),
        contains(
          'Tus hábitos de hoy. Tócalos para marcarlos sin abrir la app.',
        ),
      );
    });

    test('los layouts no llevan el gris viejo y solo usan 12sp o 16sp', () {
      for (final layout in [...infos.values, ...muestras.values]) {
        final xml = _leer('$_res/layout/$layout.xml');
        expect(xml, isNot(contains('#FF1F2328')), reason: layout);
        final tamanos = RegExp(
          r'android:textSize="([^"]+)"',
        ).allMatches(xml).map((m) => m.group(1));
        expect(tamanos, isNotEmpty, reason: layout);
        for (final t in tamanos) {
          expect(['12sp', '16sp'], contains(t), reason: layout);
        }
      }
    });
  });

  test('sin sesión el widget invita a abrir Norday, no a iniciar sesión', () {
    const esperado = {
      'values': 'Abre Norday y conoce a Nori',
      'values-en': 'Open Norday and meet Nori',
      'values-pt': 'Abre o Norday e conhece o Nori',
    };
    for (final e in esperado.entries) {
      final xml = _leer('$_res/${e.key}/strings.xml');
      final m = RegExp(
        r'<string name="widget_nori_sin_sesion">([^<]*)</string>',
      ).firstMatch(xml);
      expect(m, isNotNull, reason: e.key);
      final texto = m!.group(1)!;
      expect(texto, e.value, reason: e.key);
      for (final viejo in ['Inicia sesión', 'Sign in', 'Inicia sessão']) {
        expect(texto, isNot(contains(viejo)), reason: e.key);
      }
    }
  });
}
