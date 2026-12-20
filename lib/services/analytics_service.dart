import 'package:flutter/foundation.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

import 'abrir_enfoque.dart';

/// Disparadores: lo que se mide de los hábitos. Entrar y darse de alta son
/// eventos de cualquier app del ecosistema y los registra [AnalyticsCore],
/// dentro del paquete.
///
/// Igual que [AnalyticsCore], ningún método de aquí lanza: medir nunca puede
/// romper lo que se mide. `habito_screen` espera a [habitoCreado] dentro del
/// try de guardar, con el hábito ya creado en el servidor; si esto lanzara,
/// la pantalla diría que no se pudo crear y un reintento lo duplicaría.
///
/// La captura vive aquí y no en un ayudante del core a propósito: esta app
/// depende del core por tag, y no debe hacer falta publicar uno para que
/// medir sea seguro.
class AnalyticsHabitos {
  /// Por dónde sale `pista_cerrada`. Los tests lo cambian: sin Firebase
  /// inicializado, `logEvent` falla y no se podría ver qué se registra.
  @visibleForTesting
  static Future<void> Function(String nombre, Map<String, Object> parametros)
  enviarEvento = (nombre, parametros) =>
      AnalyticsCore.analytics.logEvent(name: nombre, parameters: parametros);

  /// Se cierra la pista del alta. [completa]: se llegó al final con
  /// «Entendido»; `false` si se abandonó. Va como texto (`true`/`false`):
  /// Analytics no admite booleanos.
  static Future<void> pistaCerrada({required bool completa}) async {
    try {
      await enviarEvento('pista_cerrada', {
        'completa': completa ? 'true' : 'false',
      });
    } catch (e) {
      debugPrint('Analytics: no se registró pista_cerrada: $e');
    }
  }

  /// Solo al crear. [plantilla] es el `id` de la `PlantillaHabito` usada o
  /// `ninguna`; [unidad], `veces` o `minutos`.
  static Future<void> habitoCreado(
    String frecuencia, {
    String plantilla = 'ninguna',
    String unidad = 'veces',
  }) async {
    try {
      await AnalyticsCore.analytics.logEvent(
        name: 'habito_creado',
        parameters: {
          'frecuencia': frecuencia,
          'plantilla': plantilla,
          'unidad': unidad,
        },
      );
    } catch (e) {
      debugPrint('Analytics: no se registró habito_creado: $e');
    }
  }

  /// Lo que contestó el sistema al pedir permiso de avisos (no se registra si
  /// el usuario dijo que no en el diálogo propio de la app).
  static Future<void> permisoAvisos(bool concedido) async {
    try {
      await AnalyticsCore.analytics.logEvent(
        name: 'permiso_avisos',
        parameters: {'concedido': concedido ? 'si' : 'no'},
      );
    } catch (e) {
      debugPrint('Analytics: no se registró permiso_avisos: $e');
    }
  }

  /// Se enseña la tarjeta de Nori que pide el permiso de avisos. [origen]:
  /// `alta` (tras el primer hábito) o `apertura` (quien ya usaba la app). El
  /// resultado lo mide `permiso_avisos`.
  static Future<void> permisoAvisosOfrecido(String origen) async {
    try {
      await AnalyticsCore.analytics.logEvent(
        name: 'permiso_avisos_ofrecido',
        parameters: {'origen': origen},
      );
    } catch (e) {
      debugPrint('Analytics: no se registró permiso_avisos_ofrecido: $e');
    }
  }

  /// El valor de `resultado` de `enfoque_abierto`. `faltaPrueba` solo existe
  /// en el flavor de prueba, que no abrió nada: cuenta como `nada`.
  static String resultadoEnfoque(AperturaEnfoque apertura) =>
      switch (apertura) {
        AperturaEnfoque.app => 'app',
        AperturaEnfoque.fichaPlay => 'ficha_play',
        AperturaEnfoque.fichaWeb => 'ficha_web',
        AperturaEnfoque.faltaPrueba || AperturaEnfoque.nada => 'nada',
      };

  /// Qué pasó al pulsar «Empezar sesión». Sin id de hábito.
  static Future<void> enfoqueAbierto(AperturaEnfoque apertura) async {
    try {
      await AnalyticsCore.analytics.logEvent(
        name: 'enfoque_abierto',
        parameters: {'resultado': resultadoEnfoque(apertura)},
      );
    } catch (e) {
      debugPrint('Analytics: no se registró enfoque_abierto: $e');
    }
  }

  /// La identidad que elige el usuario nuevo en el onboarding. Solo el código
  /// del catálogo, nada personal.
  static Future<void> identidadElegida(String codigo) async {
    try {
      await AnalyticsCore.analytics.logEvent(
        name: 'identidad_elegida',
        parameters: {'codigo': codigo},
      );
    } catch (e) {
      debugPrint('Analytics: no se registró identidad_elegida: $e');
    }
  }

  static Future<void> habitoCompletado(String frecuencia) async {
    try {
      await AnalyticsCore.analytics.logEvent(
        name: 'habito_completado',
        parameters: {'frecuencia': frecuencia},
      );
    } catch (e) {
      debugPrint('Analytics: no se registró habito_completado: $e');
    }
  }

  /// La app pidió la valoración de Play (D-132), una vez por móvil.
  /// [momento] es `cierre` (tras la ceremonia del cierre del día) o `check`
  /// (desde el tercer día de uso, tras un check). Hasta la 2.0 llevaba `hito`
  /// (3, 15 o 30). Solo dice que se pidió: Google no cuenta si enseñó la
  /// tarjeta ni si el usuario puntuó.
  static Future<void> resenaPedida(String momento) async {
    try {
      await AnalyticsCore.analytics.logEvent(
        name: 'resena_pedida',
        parameters: {'momento': momento},
      );
    } catch (e) {
      debugPrint('Analytics: no se registró resena_pedida: $e');
    }
  }

  /// La tarjeta que regala el gorro de Papá Noel se enseña.
  static Future<void> regaloGorroVisto() async {
    try {
      await AnalyticsCore.analytics.logEvent(name: 'regalo_gorro_visto');
    } catch (e) {
      debugPrint('Analytics: no se registró regalo_gorro_visto: $e');
    }
  }

  /// Lo que pasó al tocar el botón de la tarjeta del gorro: `ok`,
  /// `ya_lo_tenia` (409 de la compra) o `fallo`.
  static Future<void> regaloGorroCogido(String resultado) async {
    try {
      await AnalyticsCore.analytics.logEvent(
        name: 'regalo_gorro_cogido',
        parameters: {'resultado': resultado},
      );
    } catch (e) {
      debugPrint('Analytics: no se registró regalo_gorro_cogido: $e');
    }
  }

  /// Se enseña la tarjeta «Así fue tu semana» (T-056). Sin parámetros: no
  /// lleva ni nombres de hábitos ni cifras de la persona.
  static Future<void> semanaVista() async {
    try {
      await AnalyticsCore.analytics.logEvent(name: 'semana_vista');
    } catch (e) {
      debugPrint('Analytics: no se registró semana_vista: $e');
    }
  }

  /// Se abre «Invitar a un amigo».
  static Future<void> invitarAbierto() async {
    try {
      await AnalyticsCore.analytics.logEvent(name: 'invitar_abierto');
    } catch (e) {
      debugPrint('Analytics: no se registró invitar_abierto: $e');
    }
  }

  /// Los parámetros de `invitar_compartido`. `con_dato` va como texto
  /// (`true`/`false`): Analytics no admite booleanos.
  static Map<String, Object> parametrosInvitarCompartido(
    String resultado, {
    required bool conDato,
  }) => {'resultado': resultado, 'con_dato': conDato ? 'true' : 'false'};

  /// Lo que devolvió el menú de compartir: `compartido`, `cancelado` o
  /// `no_disponible`. [conDato], si la postal llevaba el nombre y el nivel
  /// de Nori. Sin el nombre: nada personal.
  static Future<void> invitarCompartido(
    String resultado, {
    required bool conDato,
  }) async {
    try {
      await AnalyticsCore.analytics.logEvent(
        name: 'invitar_compartido',
        parameters: parametrosInvitarCompartido(resultado, conDato: conDato),
      );
    } catch (e) {
      debugPrint('Analytics: no se registró invitar_compartido: $e');
    }
  }

  /// Los parámetros de `cierre_compartido`: la identidad (su código) y cuántos
  /// hábitos. Nunca cuáles.
  static Map<String, Object> parametrosCierreCompartido({
    required String identidad,
    required int total,
  }) => {'identidad': identidad, 'total_habitos': total};

  /// Se abrió el menú de compartir con la postal del cierre del día y no se
  /// canceló.
  static Future<void> cierreCompartido({
    required String identidad,
    required int total,
  }) async {
    try {
      await AnalyticsCore.analytics.logEvent(
        name: 'cierre_compartido',
        parameters: parametrosCierreCompartido(
          identidad: identidad,
          total: total,
        ),
      );
    } catch (e) {
      debugPrint('Analytics: no se registró cierre_compartido: $e');
    }
  }

  /// Los parámetros de `nori_compartido`: la identidad (su código) y la fase de
  /// Nori que se compartió. Nunca el nombre de Nori.
  static Map<String, Object> parametrosNoriCompartido({
    required String identidad,
    required String fase,
  }) => {'identidad': identidad, 'fase': fase};

  /// Se abrió el menú de compartir con la postal de Nori y no se canceló.
  static Future<void> noriCompartido({
    required String identidad,
    required String fase,
  }) async {
    try {
      await AnalyticsCore.analytics.logEvent(
        name: 'nori_compartido',
        parameters: parametrosNoriCompartido(identidad: identidad, fase: fase),
      );
    } catch (e) {
      debugPrint('Analytics: no se registró nori_compartido: $e');
    }
  }

  /// La app se abre tocando el widget de Nori. [arranque]: `frio` (la app
  /// estaba cerrada) o `caliente` (ya estaba abierta).
  static Future<void> widgetAbreApp(String arranque) async {
    try {
      await enviarEvento('widget_abre_app', {'arranque': arranque});
    } catch (e) {
      debugPrint('Analytics: no se registró widget_abre_app: $e');
    }
  }

  /// El widget de Nori pasa de no estar añadido a estarlo. [tamanos] son los
  /// tamaños puestos, ordenados y unidos por comas (`grande,mediano`); vacío,
  /// no se manda.
  static Future<void> widgetAnadido({String tamanos = ''}) async {
    try {
      await enviarEvento('widget_anadido', {
        if (tamanos.isNotEmpty) 'tamanos': tamanos,
      });
    } catch (e) {
      debugPrint('Analytics: no se registró widget_anadido: $e');
    }
  }
}
