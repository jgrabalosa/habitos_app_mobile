import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

import '../l10n/app_localizations.dart';
import 'identidad_ui.dart';

/// Los cuatro momentos en que la pantalla Hoy no es una lista de hábitos:
/// cargando, sin ninguno creado, sin poder cargarlos, y con todos hechos.
///
/// Los tres primeros informan; el cuarto celebra, y por eso es el único con
/// vida propia. Todos hablan la lengua de la identidad equipada, igual que las
/// tarjetas: si el estado vacío fuera genérico, sería lo primero que ve un
/// usuario nuevo y lo único de la app sin identidad.

/// Silueta de carga. Reutiliza el pulso y los bloques del paquete —el patrón
/// de skeleton ya existía— pero con la forma real de una fila de Hoy: nombre,
/// chip, heatmap y check. `SkeletonLista` pinta una tarjeta genérica de dos
/// líneas, que no se parece a esto y hace que el contenido "salte" al llegar.
class SkeletonHoy extends StatelessWidget {
  final int cantidad;
  final EdgeInsetsGeometry padding;

  const SkeletonHoy({
    super.key,
    this.cantidad = 3,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 96),
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Semantics(
      label: l.a11yCargando,
      child: ExcludeSemantics(
        child: SkeletonPulso(
          child: ListView(
            padding: padding,
            children: [
              // La cabecera: título, fecha y el aro del resumen.
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 120, height: 22),
                        SizedBox(height: 8),
                        SkeletonBox(width: 180, height: 12),
                      ],
                    ),
                  ),
                  SkeletonBox(width: 64, height: 64, radius: 32),
                ],
              ),
              const SizedBox(height: 24),
              ...List.generate(cantidad, (_) => const _FilaSkeleton()),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilaSkeleton extends StatelessWidget {
  const _FilaSkeleton();

  @override
  Widget build(BuildContext context) {
    final id = identidad(context);
    final t = tokens(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: ShapeDecoration(
        // Aunque no haya nada dentro, la silueta ya tiene la forma de la
        // identidad: el salto entre carga y contenido es sólo de contenido.
        shape: formaIdentidad(id, radio: id.radioSecundario),
        color: t.surface,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SkeletonBox(width: 130, height: 15),
                    SizedBox(width: 8),
                    SkeletonBox(width: 62, height: 15, radius: 999),
                  ],
                ),
                SizedBox(height: 12),
                SkeletonBox(height: 14),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SkeletonBox(
            width: 44,
            height: 44,
            radius: id.forma == FormaIdentidad.chamfer ? 2 : 22,
          ),
        ],
      ),
    );
  }
}

/// Sin ningún hábito creado todavía. Lo primero que ve un usuario nuevo.
///
/// Es el `EstadoVacio` del core, con Nori y un botón para crear el primero.
/// Va dentro de la lista de Hoy (alto sin límite), por eso lleva alto propio.
class EstadoVacioHoy extends StatelessWidget {
  final VoidCallback alCrear;

  const EstadoVacioHoy({super.key, required this.alCrear});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return SizedBox(
      height: 360,
      child: EstadoVacio(
        titulo: l.dashVacioTitulo,
        texto: l.dashVacioCuerpo,
        textoAccion: l.crearPrimerHabito,
        alAccion: alCrear,
      ),
    );
  }
}

/// No se han podido cargar. Antes esto era un SnackBar y una lista vacía, que
/// se lee exactamente igual que "no tienes hábitos": el usuario no podía
/// distinguir un fallo de red de una cuenta recién creada.
class EstadoErrorHoy extends StatelessWidget {
  final VoidCallback onReintentar;

  const EstadoErrorHoy({super.key, required this.onReintentar});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = tokens(context);

    return _PanelEstado(
      icono: LucideIcons.cloudOff,
      colorIcono: t.textMuted,
      titulo: l.dashErrorTitulo,
      cuerpo: l.dashErrorCuerpo,
      accion: OutlinedButton.icon(
        onPressed: onReintentar,
        icon: const Icon(LucideIcons.rotateCw, size: 18),
        label: Text(l.dashReintentar),
      ),
    );
  }
}

/// Panel común de los dos estados que sólo informan. Mismo esqueleto, misma
/// superficie que una tarjeta de hábito: son parte de la misma lista.
class _PanelEstado extends StatelessWidget {
  final IconData icono;
  final Color colorIcono;
  final String titulo;
  final String cuerpo;
  final Widget? accion;

  const _PanelEstado({
    required this.icono,
    required this.colorIcono,
    required this.titulo,
    required this.cuerpo,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);

    return TarjetaIdentidad(
      margen: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icono, size: 44, color: colorIcono),
            const SizedBox(height: 14),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: t.text),
            ),
            const SizedBox(height: 6),
            Text(
              cuerpo,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: t.textMuted),
            ),
            if (accion != null) ...[const SizedBox(height: 16), accion!],
          ],
        ),
      ),
    );
  }
}

/// Todos los hábitos del día, hechos.
///
/// Es el único de los cuatro que celebra, así que es el único con movimiento:
/// detrás del icono va el [HaloIdentidad] del paquete —el mismo de la
/// mascota, más pequeño y más flojo—, que late al ritmo de la identidad y ya
/// respeta "reducir movimiento" por su cuenta. No hace falta nada más: la
/// celebración gorda es la de subir de nivel, ésta se ve todos los días y
/// tiene que poder verse todos los días sin cansar.
class TarjetaTodoHecho extends StatelessWidget {
  const TarjetaTodoHecho({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final id = identidad(context);
    final t = tokens(context);

    // El icono del remate cambia con la identidad, no sólo su color.
    final icono = switch (id.forma) {
      FormaIdentidad.glass => LucideIcons.circleCheckBig,
      FormaIdentidad.chamfer => LucideIcons.zap,
      FormaIdentidad.pill => LucideIcons.heart,
    };

    return TarjetaIdentidad(
      margen: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                // El halo pinta algo más ancho que su caja a propósito.
                clipBehavior: Clip.none,
                children: [
                  const HaloIdentidad(tamano: 72, intensidad: 0.85),
                  Icon(icono, size: 36, color: t.success),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l.dashTodoHecho,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: t.text),
            ),
            const SizedBox(height: 4),
            Text(
              l.dashDisfruta,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: t.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// La figura del día en su sitio de la lista de Hoy (D-41): el letrero de
/// Neotokyo+ o el ramo de Dulce, arriba de la sección «Hoy» (bajo su título y
/// encima del primer hábito), siempre, haya pendientes o no. Crece ahí con cada hábito hecho (lo pinta el core:
/// `LetreroDelDia` y `RamoDelDia`). Profundidad no tiene: su constelación va
/// en la capa, por delante de la pantalla.
///
/// Con el día cerrado se lee como la tarjeta «¡Todo hecho!», con el nombre de
/// la figura en medio; abierto, la figura no se lee (las filas ya dicen lo
/// hecho).
class FiguraDelDiaHoy extends StatelessWidget {
  /// Cuántos hábitos tiene hoy la sección del día.
  final int total;

  const FiguraDelDiaHoy({super.key, required this.total});

  /// Alto máximo del sitio en la lista (móvil alto).
  static const double altoMaximo = 220;

  /// Alto mínimo del sitio (móvil bajo, p. ej. 360×640).
  static const double altoMinimo = 160;

  /// Alto del sitio según el alto de la pantalla: el 24 %, entre
  /// [altoMinimo] y [altoMaximo].
  static double altoPara(double altoPantalla) =>
      (altoPantalla * 0.24).clamp(altoMinimo, altoMaximo);

  /// Si la identidad con este fondo tiene su figura en la lista.
  static bool tieneSitio(FondoIdentidadTipo fondo) =>
      fondo == FondoIdentidadTipo.ciudad ||
      fondo == FondoIdentidadTipo.acumulacion;

  @override
  Widget build(BuildContext context) {
    final fondo = identidad(context).fondo;
    if (!tieneSitio(fondo)) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    final lc = NordayCoreLocalizations.of(context)!;
    final enNeotokyo = fondo == FondoIdentidadTipo.ciudad;
    final alto = altoPara(MediaQuery.sizeOf(context).height);
    return ValueListenableBuilder<bool>(
      valueListenable: diaCerradoNotifier,
      builder: (context, cerrado, figura) => Semantics(
        container: cerrado,
        label: cerrado
            ? '${l.dashTodoHecho}\n'
                  '${enNeotokyo ? nombreLetrero(lc, total) : nombreRamo(lc, total)}'
                  '\n${l.dashDisfruta}'
            : null,
        child: figura,
      ),
      child: enNeotokyo ? LetreroDelDia(alto: alto) : RamoDelDia(alto: alto),
    );
  }
}

/// El final del día en la lista de Hoy: lo que ocupa el sitio de «¡Todo
/// hecho!» cuando no queda nada pendiente.
///
/// - Profundidad: la tarjeta siempre invisible, con su hueco y su semántica.
///   Así el sitio de la constelación, que pinta su capa en esa banda, no se
///   mueve.
/// - Neotokyo+ y Dulce: nada. Su figura está arriba de la sección
///   ([FiguraDelDiaHoy], D-41) y es la que dice «¡Todo hecho!».
class FinalDelDiaHoy extends StatelessWidget {
  /// Cuántos hábitos tiene hoy la sección del día.
  final int total;

  const FinalDelDiaHoy({super.key, required this.total});

  @override
  Widget build(BuildContext context) {
    if (FiguraDelDiaHoy.tieneSitio(identidad(context).fondo)) {
      return const SizedBox.shrink();
    }
    return const Opacity(
      opacity: 0,
      alwaysIncludeSemantics: true,
      child: TarjetaTodoHecho(),
    );
  }
}
