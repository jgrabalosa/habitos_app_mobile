import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

void main() {
  late String manifiesto;

  setUpAll(() {
    manifiesto = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
  });

  test('no queda el cliente de Google de otro proyecto', () {
    expect(manifiesto, isNot(contains('177339814167')));
  });

  test('no hay ningún meta-data después de </application>', () {
    final cierre = manifiesto.indexOf('</application>');
    expect(cierre, isNonNegative);
    final despues = manifiesto.substring(cierre);
    expect(despues, isNot(contains('<meta-data')));
  });

  group('copia de seguridad de Android (T-167, H1)', () {
    const preferencias =
        '<exclude domain="sharedpref" path="FlutterSharedPreferences.xml"/>';
    const seguro =
        '<exclude domain="sharedpref" path="FlutterSecureStorage.xml"/>';

    String bloque(String xml, String etiqueta) {
      final inicio = xml.indexOf('<$etiqueta>');
      final fin = xml.indexOf('</$etiqueta>');
      expect(inicio, isNonNegative, reason: 'falta <$etiqueta>');
      expect(fin, greaterThan(inicio));
      return xml.substring(inicio, fin);
    }

    test('<application> apunta a los dos ficheros de reglas', () {
      final aplicacion = manifiesto.substring(
        manifiesto.indexOf('<application'),
        manifiesto.indexOf('</application>'),
      );
      expect(
        aplicacion,
        contains('android:dataExtractionRules="@xml/copia_android_12"'),
      );
      expect(
        aplicacion,
        contains('android:fullBackupContent="@xml/copia_android_antiguo"'),
      );
    });

    test('Android 12: excluye las preferencias y el almacén seguro', () {
      final xml = File(
        'android/app/src/main/res/xml/copia_android_12.xml',
      ).readAsStringSync();
      for (final etiqueta in ['cloud-backup', 'device-transfer']) {
        final b = bloque(xml, etiqueta);
        expect(b, contains(preferencias), reason: etiqueta);
        expect(b, contains(seguro), reason: etiqueta);
      }
    });

    test('Android 11 o anterior: excluye las preferencias y el seguro', () {
      final xml = File(
        'android/app/src/main/res/xml/copia_android_antiguo.xml',
      ).readAsStringSync();
      final b = bloque(xml, 'full-backup-content');
      expect(b, contains(preferencias));
      expect(b, contains(seguro));
    });
  });

  group('icono de las notificaciones', () {
    // Android pinta el icono pequeño de una notificación solo con su
    // transparencia: sin uno propio usa el de la app, que es opaco, y sale un
    // cuadrado. Es Nori, el PNG de marketing tal cual (D-175); no se genera.
    test('el manifiesto lo declara, con su color, dentro de <application>', () {
      final aplicacion = manifiesto.substring(
        manifiesto.indexOf('<application'),
        manifiesto.indexOf('</application>'),
      );
      expect(
        aplicacion,
        matches(
          RegExp(
            r'com\.google\.firebase\.messaging\.default_notification_icon"\s*'
            r'android:resource="@drawable/ic_stat_norday"',
          ),
        ),
      );
      expect(
        aplicacion,
        matches(
          RegExp(
            r'com\.google\.firebase\.messaging\.default_notification_color"\s*'
            r'android:resource="@color/notificacion_acento"',
          ),
        ),
      );
      expect(
        File('android/app/src/main/res/values/colors.xml').readAsStringSync(),
        contains('<color name="notificacion_acento">#27C76F</color>'),
      );
    });

    for (final (densidad, px) in [
      ('mdpi', 24),
      ('hdpi', 36),
      ('xhdpi', 48),
      ('xxhdpi', 72),
      ('xxxhdpi', 96),
    ]) {
      test('en $densidad mide $px px y es blanco sobre transparente', () async {
        final fichero = File(
          'android/app/src/main/res/drawable-$densidad/ic_stat_norday.png',
        );
        expect(fichero.existsSync(), isTrue);
        final codec = await ui.instantiateImageCodec(fichero.readAsBytesSync());
        final imagen = (await codec.getNextFrame()).image;
        expect(imagen.width, px);
        expect(imagen.height, px);
        final datos = (await imagen.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        ))!;
        var transparentes = 0;
        var visibles = 0;
        for (var i = 0; i < datos.lengthInBytes; i += 4) {
          final alfa = datos.getUint8(i + 3);
          if (alfa == 0) {
            transparentes++;
            continue;
          }
          visibles++;
          expect(datos.getUint8(i), 255, reason: 'rojo en el píxel ${i ~/ 4}');
          expect(datos.getUint8(i + 1), 255);
          expect(datos.getUint8(i + 2), 255);
        }
        // Una silueta, no un cuadrado lleno ni una imagen vacía.
        expect(transparentes, greaterThan(px * px ~/ 3));
        expect(visibles, greaterThan(px * px ~/ 10));
      });
    }
  });
}
