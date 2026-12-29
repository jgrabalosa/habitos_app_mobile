import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

import '../l10n/app_localizations.dart';
import 'identidad_ui.dart';
import 'tarjeta_cierre_dia.dart' show nombreFiguraDelDia;

/// Los tres momentos en que la pantalla Hoy no es una lista de hábitos
/// (cargando, sin ninguno creado y sin poder cargarlos) y la figura del día.
///
/// Todos hablan la lengua de la identidad equipada, igual que las tarjetas: si
/// el estado vacío fuera genérico, sería lo primero que ve un usuario nuevo y
/// lo único de la app sin identidad.

/// Silueta de carga con la forma real de Hoy (T-193a): la tira de la semana,
/// la tarjeta del ritmo, el antetítulo de la sección y las filas de hábito,
/// con los mismos rellenos que la lista de `DashboardScreen`. `SkeletonLista`
/// pinta una tarjeta genérica que no se parece a esto y hace que el contenido
/// "salte" al llegar.
class SkeletonHoy extends StatelessWidget {
  final int cantidad;
  final EdgeInsetsGeometry padding;

  const SkeletonHoy({
    super.key,
    this.cantidad = 3,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.lg),
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final id = identidad(context);
    final radioCelda = id.forma == FormaIdentidad.chamfer ? 2.0 : AppRadius.sm;
    return Semantics(
      label: l.a11yCargando,
      child: ExcludeSemantics(
        child: SkeletonPulso(
          child: ListView(
            padding: padding,
            children: [
              // La tira: un hueco de 48 a cada lado (las flechas) y siete días.
              Row(
                children: [
                  const SizedBox(width: 48),
                  ...List.generate(
                    7,
                    (_) => Expanded(
                      child: Column(
                        children: [
                          const SkeletonBox(width: 24, height: 12),
                          const SizedBox(height: AppSpacing.xs),
                          SkeletonBox(
                            width: 32,
                            height: 32,
                            radius: radioCelda,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: AppSpacing.ms),
              // La tarjeta del ritmo.
              SkeletonBox(height: 48, radius: id.radioSecundario),
              const SizedBox(height: AppSpacing.md),
              // El título de la sección, con el alto que le da Nori.
              const SizedBox(
                height: MiniMascota.tamanoNominal,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SkeletonBox(width: 72, height: 12),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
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
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.ms,
      ),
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
                    SkeletonBox(width: 20, height: 20),
                    SizedBox(width: AppSpacing.sm),
                    SkeletonBox(width: 130, height: 16),
                  ],
                ),
                SizedBox(height: AppSpacing.xs),
                SkeletonBox(width: 96, height: 20, radius: AppRadius.capsula),
                SizedBox(height: AppSpacing.xs),
                SkeletonBox(width: 136, height: 16),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.ms),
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
            const SizedBox(height: AppSpacing.ms),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: t.text),
            ),
            const SizedBox(height: AppSpacing.xs),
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

/// La figura del día en su sitio de la lista de Hoy (D-41 y D-166): la
/// constelación de Profundidad, el letrero de Neotokyo+ o el ramo de Dulce,
/// arriba de la sección «Hoy» (bajo su título y encima del primer hábito),
/// haya pendientes o no. Crece ahí con cada hábito hecho (lo pinta el core:
/// `ConstelacionDelDia`, `LetreroDelDia` y `RamoDelDia`).
///
/// Sin nada hecho no ocupa sitio: se abre con el primer hábito y se cierra si
/// se deshace (D-158). El dibujo sigue montado, para que la primera flor o el
/// primer tubo crezcan mientras se abre.
///
/// Con el día cerrado se lee como la tarjeta «¡Todo hecho!», con el nombre de
/// la figura en medio; abierto, la figura no se lee (las filas ya dicen lo
/// hecho).
class FiguraDelDiaHoy extends StatelessWidget {
  /// Cuántos hábitos tiene hoy la sección del día.
  final int total;

  /// Cuántos están hechos.
  final int hechos;

  const FiguraDelDiaHoy({super.key, required this.total, required this.hechos});

  /// Alto máximo del sitio en la lista (móvil alto).
  static const double altoMaximo = 144;

  /// Alto mínimo del sitio (móvil bajo, p. ej. 360×640).
  static const double altoMinimo = 112;

  /// Alto del sitio según el alto de la pantalla: el 16 %, entre
  /// [altoMinimo] y [altoMaximo] (T-193b; antes 24 % entre 160 y 220).
  static double altoPara(double altoPantalla) =>
      (altoPantalla * 0.16).clamp(altoMinimo, altoMaximo);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lc = NordayCoreLocalizations.of(context)!;
    final fondo = identidad(context).fondo;
    final alto = altoPara(MediaQuery.sizeOf(context).height);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: hechos > 0 ? 1 : 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMovimiento.medio,
      curve: AppMovimiento.curva,
      builder: (context, abierto, figura) => ClipRect(
        clipBehavior: abierto == 1 ? Clip.none : Clip.hardEdge,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: abierto,
          child: figura,
        ),
      ),
      child: Padding(
        // Lo que la separa del primer hábito: va dentro, para que tampoco
        // quede cuando no hay figura.
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: _figura(l, lc, fondo: fondo, alto: alto),
      ),
    );
  }

  Widget _figura(
    AppLocalizations l,
    NordayCoreLocalizations lc, {
    required FondoIdentidadTipo fondo,
    required double alto,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: diaCerradoNotifier,
      builder: (context, cerrado, figura) => Semantics(
        container: cerrado,
        label: cerrado
            ? '${l.dashTodoHecho}\n'
                  '${nombreFiguraDelDia(lc, fondo, total)}'
                  '\n${l.dashDisfruta}'
            : null,
        child: figura,
      ),
      child: switch (fondo) {
        FondoIdentidadTipo.cielo => ConstelacionDelDia(alto: alto),
        FondoIdentidadTipo.ciudad => LetreroDelDia(alto: alto),
        FondoIdentidadTipo.acumulacion => RamoDelDia(alto: alto),
      },
    );
  }
}
