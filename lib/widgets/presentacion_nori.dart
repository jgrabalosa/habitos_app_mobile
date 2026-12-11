import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';

import '../l10n/app_localizations.dart';
import '../services/fase_nori.dart';

/// La presentación de **tu** Nori en el alta nueva (T-194): tras la bienvenida
/// del core (que ya presentó a Nori), enseña la tuya, aún en el huevo, y
/// explica que crece con tus hábitos. Lleva el interruptor del sonido y un
/// botón que lleva al primer hábito.
///
/// Es el paso del alta: sin «Ahora no», y no se cierra tocando fuera ni con el
/// botón atrás.
class PresentacionNori {
  static Future<void> mostrar(
    BuildContext context, {
    required int usuarioId,
  }) async {
    await FaseNori.asegurar(usuarioId);
    if (!context.mounted) return;
    final l = AppLocalizations.of(context)!;
    await TarjetaNovedad.mostrar<void>(
      context,
      constructor: (ctx) => TarjetaNovedad(
        titulo: l.presentacionTitulo,
        texto: l.bienvenidaCuerpo,
        textoBoton: l.bienvenidaCrear,
        alPulsar: () => Navigator.of(ctx).pop(),
        conAhoraNo: false,
        bloqueante: true,
        // Un alta nueva está en el huevo.
        dibujo: NoriVestida(
          fase: faseMascotaNotifier.value ?? 'HUEVO',
          estado: 'feliz',
          tamano: 120,
          prendas: prendasEquipadasNotifier,
        ),
        contenido: const _InterruptorSonido(),
      ),
    );
  }
}

class _InterruptorSonido extends StatefulWidget {
  const _InterruptorSonido();

  @override
  State<_InterruptorSonido> createState() => _InterruptorSonidoState();
}

class _InterruptorSonidoState extends State<_InterruptorSonido> {
  bool _sonidoActivado = SonidoService.activado;

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final l = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(),
        // Su propio Material: el ListTile pinta el toque sobre el Material más
        // cercano, y la tarjeta le tapa el suyo.
        Material(
          type: MaterialType.transparency,
          child: SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(
              _sonidoActivado ? LucideIcons.volume2 : LucideIcons.volumeX,
              color: t.primaryTrazo,
            ),
            title: Text(NordayCoreLocalizations.of(context)!.sonido),
            subtitle: Text(l.bienvenidaSonido),
            value: _sonidoActivado,
            onChanged: (v) async {
              setState(() => _sonidoActivado = v);
              await SonidoService.establecerActivado(v);
            },
          ),
        ),
      ],
    );
  }
}
