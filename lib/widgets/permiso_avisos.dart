import 'dart:async';

import 'package:flutter/material.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import '../services/analytics_service.dart';
import '../services/fase_nori.dart';

/// Desde dónde se ofrece la tarjeta: es el valor de `origen` del evento
/// `permiso_avisos_ofrecido`.
enum OrigenPermisoAvisos { alta, apertura }

/// La tarjeta que pide el permiso de notificaciones en contexto: Nori lo
/// explica antes de que salga el diálogo del sistema.
///
/// Sale a quien no tiene permiso, no lo tiene bloqueado en los ajustes y no ha
/// visto ya esta pregunta en este móvil (`permiso_avisos_ofrecido`): al acabar
/// el alta nueva, o una sola vez en una apertura normal de quien ya usaba la
/// app. Se marca al enseñarla, así que «Ahora no» (o atrás) no vuelve.
/// También se marca cuando el formulario de un hábito pregunta el permiso
/// ([marcarOfrecido]): ya se le ha preguntado.
class PermisoAvisos {
  static const claveOfrecido = 'permiso_avisos_ofrecido';

  /// Seams de test. En producción, el core y las preferencias del móvil.
  @visibleForTesting
  static Future<bool> Function() concedido = NotificacionesService.concedido;

  @visibleForTesting
  static Future<bool> Function() bloqueadoEnAjustes =
      NotificacionesService.bloqueadoEnAjustes;

  @visibleForTesting
  static Future<bool> Function(int) pedirYRegistrar =
      NotificacionesService.pedirYRegistrar;

  @visibleForTesting
  static Future<SharedPreferences> Function() preferencias =
      SharedPreferences.getInstance;

  @visibleForTesting
  static void reiniciarParaTest() {
    concedido = NotificacionesService.concedido;
    bloqueadoEnAjustes = NotificacionesService.bloqueadoEnAjustes;
    pedirYRegistrar = NotificacionesService.pedirYRegistrar;
    preferencias = SharedPreferences.getInstance;
  }

  /// Deja anotado que a este móvil ya se le ha preguntado por los avisos. Nunca
  /// lanza.
  static Future<void> marcarOfrecido() async {
    try {
      final prefs = await preferencias();
      await prefs.setBool(claveOfrecido, true);
    } catch (_) {
      // Sin marca, como mucho vuelve a salir una vez más.
    }
  }

  /// Enseña la tarjeta si toca y devuelve si la enseñó; si no, o si algo falla,
  /// devuelve false. Se completa al cerrarse la tarjeta.
  static Future<bool> mostrarSiToca(
    BuildContext context, {
    required int usuarioId,
    required OrigenPermisoAvisos origen,
  }) async {
    try {
      final prefs = await preferencias();
      if (prefs.getBool(claveOfrecido) ?? false) return false;
      if (await concedido()) return false;
      if (await bloqueadoEnAjustes()) return false;
    } catch (_) {
      return false;
    }
    if (!context.mounted) return false;

    await marcarOfrecido();
    unawaited(AnalyticsHabitos.permisoAvisosOfrecido(origen.name));
    if (!context.mounted) return true;
    await _mostrarTarjeta(context, usuarioId: usuarioId);
    return true;
  }

  /// La misma tarjeta, pedida desde el formulario de un hábito (T-190). Marca
  /// que ya se ha preguntado y la enseña, sin comprobar nada más (el
  /// formulario ya ha mirado el permiso) y sin el evento
  /// `permiso_avisos_ofrecido`. Devuelve lo que dio el sistema si se tocó
  /// «Activar» (`true` o `false`), o `null` con «Ahora no», atrás o tocando
  /// fuera. [titulo] y [cuerpo] sustituyen a los de la tarjeta de siempre.
  static Future<bool?> desdeFormulario(
    BuildContext context, {
    required int usuarioId,
    String? titulo,
    String? cuerpo,
  }) async {
    // Sin esperar la escritura: la tarjeta sale al instante, como antes con el
    // diálogo del formulario.
    unawaited(marcarOfrecido());
    return _mostrarTarjeta(
      context,
      usuarioId: usuarioId,
      titulo: titulo,
      cuerpo: cuerpo,
    );
  }

  static Future<bool?> _mostrarTarjeta(
    BuildContext context, {
    required int usuarioId,
    String? titulo,
    String? cuerpo,
  }) async {
    await FaseNori.asegurar(usuarioId);
    if (!context.mounted) return null;
    // Aquí sí se puede salir: tocar fuera o atrás cuenta como «Ahora no».
    return TarjetaNovedad.mostrar<bool>(
      context,
      cerrarAlTocarFuera: true,
      constructor: (_) => _PermisoAvisosContenido(
        usuarioId: usuarioId,
        titulo: titulo,
        cuerpo: cuerpo,
      ),
    );
  }
}

class _PermisoAvisosContenido extends StatefulWidget {
  final int usuarioId;
  final String? titulo;
  final String? cuerpo;
  const _PermisoAvisosContenido({
    required this.usuarioId,
    this.titulo,
    this.cuerpo,
  });

  @override
  State<_PermisoAvisosContenido> createState() =>
      _PermisoAvisosContenidoState();
}

class _PermisoAvisosContenidoState extends State<_PermisoAvisosContenido> {
  bool _procesando = false;

  Future<void> _activar() async {
    setState(() => _procesando = true);
    final navegador = Navigator.of(context);
    var concedido = false;
    try {
      concedido = await PermisoAvisos.pedirYRegistrar(widget.usuarioId);
      await AnalyticsHabitos.permisoAvisos(concedido);
    } catch (_) {
      // Sin permiso o sin red: la tarjeta se cierra igual.
    }
    if (navegador.mounted) navegador.pop(concedido);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return TarjetaNovedad(
      titulo: widget.titulo ?? l.permisoAvisosTitulo,
      texto: widget.cuerpo ?? l.permisoAvisosCuerpo,
      textoBoton: l.permisoAvisosActivar,
      alPulsar: _procesando ? null : _activar,
      cargando: _procesando,
      // Mientras pide el permiso no se puede rechazar.
      alAhoraNo: () {
        if (!_procesando) Navigator.of(context).pop();
      },
    );
  }
}
