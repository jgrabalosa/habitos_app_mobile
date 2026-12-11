import 'dart:async';

import 'package:flutter/material.dart';
import 'package:norday_flutter_core/models/precio_tienda.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/app_localizations.dart';
import '../services/analytics_service.dart';
import '../services/fase_nori.dart';
import '../services/recorrido_onboarding.dart';

/// La tarjeta que regala el gorro de Papá Noel al entrar en la app: Nori con
/// el gorro puesto y un solo botón que se lo da.
///
/// Sale mientras dure la oferta a 0 y sólo a quien aún no lo tiene. No guarda
/// nada en el móvil: deja de salir sola cuando acaba la oferta o cuando ya lo
/// tiene, ni a quien ha tocado «Ahora no» (marca `regalo_gorro_ahora_no_<id>`;
/// atrás y tocar fuera cuentan igual). Si la compra falla, la tarjeta sigue
/// abierta con un aviso y se puede volver a intentar.
class RegaloGorro {
  static const codigoGorro = 'PRENDA_GORRO_NOEL';
  static const _sitio = 'Cabeza';

  /// Seams de test, como los de `TiendaScreen`. En producción, el core.
  @visibleForTesting
  static Future<List<dynamic>> Function() obtenerCatalogo =
      ApiServiceCore.getCatalogoProductos;

  @visibleForTesting
  static Future<List<dynamic>> Function(int) obtenerInventario =
      ApiServiceCore.getInventarioProductos;

  @visibleForTesting
  static Future<List<String>> Function(int, int) comprar =
      ApiServiceCore.comprarProducto;

  @visibleForTesting
  static Future<List<String>> Function(int, int, String, String) equipar =
      Equipamiento.equiparPrenda;

  /// La fecha del móvil, con la que se elige la oferta vigente.
  @visibleForTesting
  static DateTime Function() ahora = DateTime.now;

  @visibleForTesting
  static Future<SharedPreferences> Function() preferencias =
      SharedPreferences.getInstance;

  /// La marca de «Ahora no» de este usuario en este móvil.
  static String claveAhoraNo(int usuarioId) =>
      'regalo_gorro_ahora_no_$usuarioId';

  @visibleForTesting
  static void reiniciarParaTest() {
    preferencias = SharedPreferences.getInstance;
    obtenerCatalogo = ApiServiceCore.getCatalogoProductos;
    obtenerInventario = ApiServiceCore.getInventarioProductos;
    comprar = ApiServiceCore.comprarProducto;
    equipar = Equipamiento.equiparPrenda;
    ahora = DateTime.now;
  }

  /// Enseña la tarjeta si toca; si no, o si algo falla, no pasa nada.
  ///
  /// [altaNueva]: quien se acaba de registrar la ve en la siguiente apertura.
  /// Se completa al cerrarse la tarjeta (o enseguida si no sale) y devuelve si
  /// la enseñó: `HomeShell` lo usa para no poner otra tarjeta en la misma
  /// apertura.
  static Future<bool> mostrarSiToca(
    BuildContext context, {
    required int usuarioId,
    required bool altaNueva,
  }) async {
    if (altaNueva || RecorridoOnboarding.instancia.activo) return false;

    final int productoId;
    final bool llevaCabeza;
    try {
      final prefs = await preferencias();
      if (prefs.getBool(claveAhoraNo(usuarioId)) ?? false) return false;
      final catalogo = await obtenerCatalogo();
      final inventario = await obtenerInventario(usuarioId);

      final gorro = catalogo.whereType<Map>().where(
        (p) => p['codigo'] == codigoGorro,
      );
      if (gorro.isEmpty) return false;
      final precio = precioEnTienda(gorro.first, ahora());
      if (precio == null || !precio.gratis) return false;
      final id = gorro.first['productoId'];
      if (id is! int) return false;

      var loTiene = false;
      var cabeza = false;
      for (final up in inventario) {
        if (up is! Map) continue;
        final producto = up['producto'];
        if (producto is! Map) continue;
        if (producto['productoId'] == id) loTiene = true;
        if (up['equipado'] == true && producto['categoria'] == _sitio) {
          cabeza = true;
        }
      }
      if (loTiene) return false;
      productoId = id;
      llevaCabeza = cabeza;
      await FaseNori.asegurar(usuarioId);
    } catch (_) {
      return false;
    }
    if (!context.mounted) return false;

    unawaited(AnalyticsHabitos.regaloGorroVisto());
    final cogido = await TarjetaNovedad.mostrar<bool>(
      context,
      cerrarAlTocarFuera: true,
      constructor: (_) => _RegaloGorroContenido(
        usuarioId: usuarioId,
        productoId: productoId,
        llevaCabeza: llevaCabeza,
      ),
    );
    // «Ahora no», atrás o tocar fuera: no se compra y no vuelve a salir sola.
    if (cogido != true) await _marcarAhoraNo(usuarioId);
    return true;
  }

  static Future<void> _marcarAhoraNo(int usuarioId) async {
    try {
      final prefs = await preferencias();
      await prefs.setBool(claveAhoraNo(usuarioId), true);
    } catch (_) {
      // Sin marca, como mucho vuelve a salir en la siguiente apertura.
    }
  }
}

class _RegaloGorroContenido extends StatefulWidget {
  final int usuarioId;
  final int productoId;
  final bool llevaCabeza;

  const _RegaloGorroContenido({
    required this.usuarioId,
    required this.productoId,
    required this.llevaCabeza,
  });

  @override
  State<_RegaloGorroContenido> createState() => _RegaloGorroContenidoState();
}

class _RegaloGorroContenidoState extends State<_RegaloGorroContenido> {
  bool _procesando = false;

  /// El error de la última compra, si falló; se avisa en la propia tarjeta.
  Object? _error;

  /// Lo que lleva Nori más el gorro. Fijo mientras la tarjeta está abierta,
  /// como en la hoja «Probar» de la tienda.
  late final ValueNotifier<Map<String, String>> _puesta = ValueNotifier(
    Map.unmodifiable({
      ...prendasEquipadasNotifier.value,
      RegaloGorro._sitio: RegaloGorro.codigoGorro,
    }),
  );

  @override
  void dispose() {
    _puesta.dispose();
    super.dispose();
  }

  Future<void> _coger() async {
    setState(() {
      _procesando = true;
      _error = null;
    });
    final navegador = Navigator.of(context);
    var logros = <String>[];
    String resultado;
    Object? fallo;
    try {
      logros = await RegaloGorro.comprar(widget.usuarioId, widget.productoId);
      resultado = 'ok';
    } on ApiException catch (e) {
      // Ya era suyo: otro móvil o un doble toque. Cuenta como hecho.
      resultado = e.codigoEstado == 409 ? 'ya_lo_tenia' : 'fallo';
      fallo = e;
    } catch (e) {
      resultado = 'fallo';
      fallo = e;
    }
    unawaited(AnalyticsHabitos.regaloGorroCogido(resultado));

    if (resultado == 'fallo') {
      // La tarjeta sigue abierta, con el aviso, para volver a intentarlo.
      if (mounted) {
        setState(() {
          _procesando = false;
          _error = fallo;
        });
      }
      return;
    }

    if (!widget.llevaCabeza) {
      try {
        logros = [
          ...logros,
          ...await RegaloGorro.equipar(
            widget.usuarioId,
            widget.productoId,
            RegaloGorro.codigoGorro,
            RegaloGorro._sitio,
          ),
        ];
      } catch (_) {
        // El gorro ya es suyo: se podrá equipar desde la tienda.
      }
    }

    if (navegador.mounted && mounted) navegador.pop(true);
    if (logros.isNotEmpty) await CelebracionService.mostrar(logros);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final error = _error;
    final tono = tonoError(context);

    return TarjetaNovedad(
      titulo: l.regaloGorroTitulo,
      texto: l.regaloGorroCuerpo,
      textoBoton: l.regaloGorroBoton,
      alPulsar: _procesando ? null : _coger,
      cargando: _procesando,
      // Mientras compra no se puede rechazar: la compra ya va en camino.
      alAhoraNo: () {
        if (!_procesando) Navigator.of(context).pop();
      },
      // Nori con el gorro puesto.
      dibujo: NoriVestida(
        fase: faseMascotaNotifier.value ?? 'CRIA',
        estado: 'feliz',
        tamano: 120,
        prendas: _puesta,
      ),
      contenido: error == null
          ? null
          : Row(
              children: [
                Icon(LucideIcons.circleAlert, size: 18, color: tono.borde),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    MensajesError.de(
                      context,
                      error,
                      generico: l.regaloGorroError,
                    ),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: tono.texto),
                  ),
                ),
              ],
            ),
    );
  }
}
