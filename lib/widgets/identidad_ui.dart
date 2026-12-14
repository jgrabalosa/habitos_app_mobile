import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// Las tres piezas de la pantalla Hoy que cambian con la identidad equipada:
/// la tarjeta de un hábito, el chip de frecuencia y la celda del mini-heatmap.
///
/// Viven aquí y no en el paquete porque hablan de hábitos —una tarjeta de
/// hábito, un chip de frecuencia— aunque no lo digan en el nombre. Lo que sí
/// sale del paquete es el idioma: se despacha por [FormaIdentidad] con un
/// `switch` exhaustivo, igual que el halo, el terrario, el aro y el check, y
/// los radios salen de [IdentidadPaleta], nunca de un número suelto.
///
/// El corte de esquina de Neotokyo+ y la figura de una superficie según la
/// identidad ([formaIdentidad]) ya no se duplican aquí: son las del core
/// (`superficie_identidad.dart`), que es donde vive el sistema de estratos.

/// La forma de una celda elegible de 48 × 48 (la rejilla de iconos y la de
/// emojis de categoría): pastilla redondeada en Profundidad, esquina cortada
/// con filo en Neotokyo+ y lápiz con rayas en Dulce. La elegida lleva el
/// primario.
ShapeBorder formaCeldaElegible(
  IdentidadPaleta id,
  TokensContextuales t, {
  required bool elegido,
}) {
  // Sin token de borde en el core: el filo de lo no elegido es el texto
  // secundario, muy suave.
  final suave = t.textMuted.withValues(alpha: 0.35);
  return switch (id.forma) {
    FormaIdentidad.glass => RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(id.radioSecundario),
      side: elegido
          ? BorderSide(color: t.primaryTrazo, width: 2)
          : BorderSide.none,
    ),
    FormaIdentidad.chamfer => BordeChaflan(
      chaflan: id.chaflan,
      side: BorderSide(color: elegido ? t.primary : suave, width: 1),
    ),
    FormaIdentidad.pill => BordeLapiz(
      radio: id.radioSecundario,
      side: BorderSide(color: elegido ? t.primaryTrazo : suave, width: 1.3),
      rayas: elegido ? t.primary : null,
    ),
  };
}

/// La tarjeta de una fila de la lista.
///
/// El aspecto lo decide ahora el core —[SuperficieIdentidad]—: esta clase
/// sólo existe para nombrar en lenguaje de hábitos lo que el motor llama
/// superficie, y para que las nueve llamadas repartidas por las pantallas no
/// tengan que cambiar.
class TarjetaIdentidad extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets margen;

  /// Cómo luce el filo de Neotokyo+ (ver `FiloNeon` en el core). Hoy lo usa
  /// para decir el estado de cada hábito; el resto de pantallas, fijo.
  final FiloNeon filoNeon;

  const TarjetaIdentidad({
    super.key,
    required this.child,
    this.onTap,
    this.margen = const EdgeInsets.only(bottom: 12),
    this.filoNeon = FiloNeon.fijo,
  });

  @override
  Widget build(BuildContext context) => SuperficieIdentidad(
    margen: margen,
    // TarjetaIdentidad no metía padding ninguno; el default de
    // SuperficieIdentidad es EdgeInsets.all(16), así que hace falta
    // anularlo explícitamente o se desmaquetan las nueve tarjetas.
    relleno: EdgeInsets.zero,
    protagonista: false,
    filoNeon: filoNeon,
    onTap: onTap,
    child: child,
  );
}

/// El título pequeño de una sección («HOY», «COMPLETADOS»).
///
/// Regla (T-193a): el texto llega del `.arb` en texto normal («Hoy»); las
/// mayúsculas y el tracking son del estilo (`titleSmall`), no del texto. El
/// lector de pantalla oye el texto tal cual, sin deletrear.
class Antetitulo extends StatelessWidget {
  final String texto;
  final Color? color;
  final TextAlign? textAlign;

  /// Si va dentro de [TituloConFirma] (H38). Falso cuando quien lo usa ya lo
  /// envuelve (el título de sección de Hoy) o no cabe un `Row` con `Spacer`.
  /// Centrado, nunca lleva firma: ni línea ni marca (la tarjeta de la semana).
  final bool conFirma;

  const Antetitulo(
    this.texto, {
    super.key,
    this.color,
    this.textAlign,
    this.conFirma = true,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final base = Theme.of(
      context,
    ).textTheme.titleSmall?.copyWith(color: color ?? t.textMuted);
    // Centrado (la tarjeta de la semana): sin firma, ni línea ni marca ni el
    // estilo, que descentraría el texto.
    final sinFirma = textAlign == TextAlign.center;
    final cabecera = Text(
      texto.toUpperCase(),
      semanticsLabel: texto,
      textAlign: textAlign,
      style: sinFirma ? base : estiloTituloFirma(context, base),
    );
    if (!conFirma || sinFirma) return cabecera;
    return TituloConFirma(titulo: cabecera);
  }
}

/// El título de una sección de Hoy: nombre, «1 de 4» y el botón de plegar.
///
/// H38: el grupo (nombre, ayuda y contador) va dentro de la firma de la
/// identidad, sin línea: a la derecha ya está el botón de plegar y nada se
/// mueve de sitio. Con letra grande el contador baja de línea en vez de
/// desbordar.
class TituloSeccion extends StatelessWidget {
  final String titulo;
  final String contador;
  final String tooltip;
  final bool plegada;
  final VoidCallback alPlegar;
  final Widget? ayuda;
  final Color? acento;

  const TituloSeccion({
    super.key,
    required this.titulo,
    required this.contador,
    required this.tooltip,
    required this.plegada,
    required this.alPlegar,
    this.ayuda,
    this.acento,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final estilo = Theme.of(
      context,
    ).textTheme.titleSmall?.copyWith(color: t.text);
    return Row(
      children: [
        Expanded(
          child: TituloConFirma(
            linea: false,
            titulo: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              // Sin `spacing`: Dulce mide el grupo con IntrinsicWidth y el
              // `Wrap` no cuenta su `spacing` ahí (el contador bajaba de
              // línea). La separación va como relleno, que sí se mide.
              runSpacing: AppSpacing.xs,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: Antetitulo(
                    titulo,
                    color: acento ?? t.textMuted,
                    conFirma: false,
                  ),
                ),
                if (ayuda != null)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ayuda,
                  ),
                Text(contador, style: estilo),
              ],
            ),
          ),
        ),
        IconButton(
          icon: Icon(plegada ? LucideIcons.chevronDown : LucideIcons.chevronUp),
          iconSize: 20,
          visualDensity: VisualDensity.compact,
          color: t.textMuted,
          tooltip: tooltip,
          onPressed: alPlegar,
        ),
      ],
    );
  }
}

/// El tamaño del icono de un hábito: el mismo en todas las pantallas (Hoy,
/// Hábitos, Detalle y la semana). No cambia al completarse: eso lo hace la fila.
const double tamanoIconoHabito = 20;

/// El icono que nombra a un hábito: [tamanoIconoHabito], en `textMuted` y fuera
/// de la semántica (el nombre ya lo dice el texto de al lado).
class IconoHabito extends StatelessWidget {
  final IconData icono;

  const IconoHabito(this.icono, {super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Icon(
      icono,
      size: tamanoIconoHabito,
      color: tokens(context).textMuted,
    ),
  );
}

/// El chip de frecuencia. Mismo criterio que la tarjeta, en pequeño.
class ChipIdentidad extends StatelessWidget {
  final String texto;

  /// Si el hábito es semanal. Lo semanal se marca con el tercer color de la
  /// identidad (`semanal`; como texto, `semanalText`: en Neotokyo+ rosa, para
  /// no confundirse con el cian de lo hecho); lo diario, con el acento
  /// principal.
  final bool semanal;

  const ChipIdentidad({super.key, required this.texto, this.semanal = false});

  @override
  Widget build(BuildContext context) {
    final id = identidad(context);
    final t = tokens(context);

    final acento = semanal ? t.semanal : t.primary;
    final relleno = acento.withValues(alpha: 0.12);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2.5),
      decoration: ShapeDecoration(
        // En Dulce el chip va a lápiz y sin relleno: el filo lleva el color.
        color: id.forma == FormaIdentidad.pill ? null : relleno,
        shape: formaIdentidad(
          id,
          // Píldora completa salvo en Neotokyo+, que corta.
          radio: 999,
          lado: switch (id.forma) {
            FormaIdentidad.chamfer => BorderSide(color: acento, width: 1),
            FormaIdentidad.pill => BorderSide(
              color: t.primaryTrazo,
              width: 1.1,
            ),
            _ => BorderSide.none,
          },
        ),
      ),
      child: Text(
        texto,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          // Aquí el primario va como TEXTO, así que en las identidades claras
          // manda la variante que contrasta.
          color: semanal
              ? t.semanalText
              : (id.forma == FormaIdentidad.pill ? t.successText : t.primary),
          // El espaciado de etiqueta de la identidad, a su tamaño (11).
          letterSpacing: id.forma == FormaIdentidad.chamfer
              ? id.espaciadoEtiquetaPara(11)
              : null,
        ),
      ),
    );
  }
}

/// El tema de la barra de navegación inferior en esta identidad.
///
/// Es lo único de la app que se ve en todo momento, así que es donde más se
/// nota si se queda genérica. Lo que cambia es la forma del indicador de la
/// pestaña activa y el color de lo seleccionado; la barra en sí sigue siendo
/// una `NavigationBar` de Material, con su comportamiento y su accesibilidad.
///
/// El estilo base de las etiquetas lo resuelve el llamante, que es quien
/// tiene contexto: aquí sólo se le añaden el peso y el color que dependen
/// del estado.
NavigationBarThemeData barraNavegacionIdentidad(
  IdentidadPaleta id,
  TokensContextuales t,
  TextStyle? estiloEtiqueta,
) {
  final ({ShapeBorder forma, Color color}) indicador = switch (id.forma) {
    // Profundidad (H38) — sin píldora: la marca es el punto con resplandor
    // del icono activo (ver [iconoPestanaActiva]).
    FormaIdentidad.glass => (
      forma: formaIdentidad(id, radio: id.radioSecundario),
      color: Colors.transparent,
    ),
    // Neotokyo+ (H38) — sin píldora ni filo: la marca es el resplandor del
    // icono activo.
    FormaIdentidad.chamfer => (
      forma: BordeChaflan(chaflan: id.chaflan),
      color: Colors.transparent,
    ),
    // Dulce — la pestaña elegida va a lápiz, con el sombreado a rayas dentro:
    // sin relleno liso, como en la maqueta.
    FormaIdentidad.pill => (
      forma: BordeLapiz(
        radio: 999,
        side: BorderSide(color: t.primaryTrazo, width: 1.3),
        rayas: t.primary,
      ),
      color: Colors.transparent,
    ),
  };

  return NavigationBarThemeData(
    backgroundColor: t.surface,
    indicatorColor: indicador.color,
    indicatorShape: indicador.forma,
    iconTheme: WidgetStateProperty.resolveWith(
      (estados) => IconThemeData(
        size: 24,
        color: estados.contains(WidgetState.selected)
            ? t.primaryTrazo
            : t.textMuted,
      ),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (estados) => (estiloEtiqueta ?? const TextStyle()).copyWith(
        // Un nombre de Nori de 12 caracteres no rompe la barra.
        overflow: TextOverflow.ellipsis,
        fontWeight: estados.contains(WidgetState.selected)
            ? FontWeight.w700
            : FontWeight.w500,
        // El primario va aquí como TEXTO pequeño, así que en las identidades
        // claras manda la variante que contrasta.
        color: estados.contains(WidgetState.selected)
            ? t.successText
            : t.textMuted,
      ),
    ),
  );
}

// Propuesta H38 para probar en el móvil: lo ajustable, aquí.

/// Diámetro del punto bajo el icono activo de Profundidad.
const double pestanaPuntoTamano = 5;

/// Opacidad y difuminado del resplandor del punto de Profundidad.
const double pestanaPuntoAlfaResplandor = 0.8;
const double pestanaPuntoDifuminado = 8;

/// Opacidad y difuminado del resplandor del icono activo de Neotokyo+.
const double pestanaNeonAlfa = 0.7;
const double pestanaNeonDifuminado = 10;

/// Ancho y alto del trazo bajo el icono activo de Dulce.
const double pestanaTrazoAncho = 14;
const double pestanaTrazoAlto = 2;

/// El icono de una pestaña activa con la marca de la identidad (H38):
/// Profundidad, el icono y un punto con resplandor, en el color de las
/// monedas; Neotokyo+, el icono con resplandor de neón; Dulce, el icono y un
/// trazo corto a lápiz (la píldora del indicador sigue). Sin texto: la
/// semántica de la pestaña no cambia.
Widget iconoPestanaActiva(
  IdentidadPaleta id,
  TokensContextuales t,
  IconData icono,
) {
  Widget marca(Color color, {List<BoxShadow>? sombra, double? ancho}) =>
      ExcludeSemantics(
        child: Container(
          key: const ValueKey('pestanaMarca'),
          width: ancho ?? pestanaPuntoTamano,
          height: ancho == null ? pestanaPuntoTamano : pestanaTrazoAlto,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
            boxShadow: sombra,
          ),
        ),
      );
  return switch (id.fondo) {
    FondoIdentidadTipo.cielo => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, color: t.points),
        const SizedBox(height: 1),
        marca(
          t.points,
          sombra: [
            BoxShadow(
              color: t.points.withValues(alpha: pestanaPuntoAlfaResplandor),
              blurRadius: pestanaPuntoDifuminado,
            ),
          ],
        ),
      ],
    ),
    // Neotokyo+ (Quim, 12-dic): la pestaña activa, en el cian de lo hecho.
    FondoIdentidadTipo.ciudad => Icon(
      icono,
      color: t.successText,
      shadows: [
        Shadow(
          color: t.successText.withValues(alpha: pestanaNeonAlfa),
          blurRadius: pestanaNeonDifuminado,
        ),
      ],
    ),
    FondoIdentidadTipo.acumulacion => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, color: t.primaryTrazo),
        marca(t.primaryTrazo, ancho: pestanaTrazoAncho),
      ],
    ),
  };
}

/// Cómo se pinta una celda de heatmap en esta identidad.
///
/// La misma celda en los dos sitios donde hay heatmap: los diez días de Hoy y
/// el mes entero del detalle de un hábito. El layout es cosa de cada pantalla
/// —una fila o una rejilla de siete—; la celda es esto.
///
/// Sólo decora: cuándo una celda está llena, cuándo es descanso, cuándo es hoy
/// y cuándo está seleccionada lo decide quien la llama, que es el único que
/// sabe de días planificados y de metas.
///
/// Con [vacia], la celda no lleva relleno sino el contorno de `aroVacio`:
/// es un día que se puede leer como «no hecho», y un relleno apagado se
/// quedaba por debajo de 3:1. La selección y el hoy mandan sobre esto.
Decoration celdaHeatmap(
  IdentidadPaleta id,
  TokensContextuales t, {
  required Color color,
  required bool llena,
  required bool esHoy,
  bool seleccionada = false,
  bool vacia = false,
}) {
  // La selección manda sobre el hoy: si el usuario ha tocado justo el día de
  // hoy, lo que tiene que verse es que lo ha tocado. Va en el color de texto
  // porque el primario ya está diciendo otra cosa a su lado.
  final lado = seleccionada
      ? BorderSide(color: t.text, width: 2)
      : esHoy
      ? BorderSide(color: t.primaryTrazo, width: 1.5)
      : vacia
      ? BorderSide(color: t.aroVacio, width: 1.2)
      : BorderSide.none;
  final borde = lado.style == BorderStyle.none
      ? null
      : Border.all(color: lado.color, width: lado.width);
  final relleno = vacia ? Colors.transparent : color;

  return switch (id.forma) {
    // Profundidad — celda redondeada con brillo verde cuando está hecha.
    FormaIdentidad.glass => BoxDecoration(
      color: relleno,
      borderRadius: BorderRadius.circular(5),
      border: borde,
      boxShadow: llena
          ? [BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 6)]
          : null,
    ),

    // Neotokyo+ — LED: esquina viva y halo cuando enciende.
    FormaIdentidad.chamfer => BoxDecoration(
      color: relleno,
      borderRadius: BorderRadius.circular(1),
      border: borde,
      boxShadow: llena
          ? [
              BoxShadow(color: color.withValues(alpha: 0.85), blurRadius: 8),
              BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 14),
            ]
          : null,
    ),

    // Dulce — círculos a lápiz. Lo hecho y lo seleccionado van a rayas del
    // color; los bordes, a lápiz. Lo vacío no lleva relleno.
    FormaIdentidad.pill => ShapeDecoration(
      color: (llena || vacia) ? null : color,
      shape: BordeLapiz(
        radio: 999,
        side: lado,
        rayas: llena ? color.withValues(alpha: 1) : null,
      ),
    ),
  };
}

/// Cuánto hay que mover a la izquierda una cifra centrada para que se vea
/// centrada. Solo Caveat lo necesita: su tinta queda ~0,12 em a la derecha del
/// avance. Medido con Caveat-Bold a 20 px: «1» +2,6 px, «8» +2,1, «13» +2,5,
/// «18» +2,7, «28» +2,2. En Nunito el desvío es de 0 a 0,5 px. En las demás
/// letras, 0.
double desvioCifra(IdentidadPaleta id, double tamano) =>
    id.fontBody == 'Caveat' ? -0.12 * tamano : 0;

/// La forma del botón flotante «+». En Dulce va a lápiz, con el mismo radio y
/// grosor que el botón elevado del tema. En las otras dos identidades, null:
/// se queda la forma de Material.
ShapeBorder? formaBotonFlotante(IdentidadPaleta id, TokensContextuales t) =>
    switch (id.forma) {
      FormaIdentidad.pill => BordeLapiz(
        radio: 999,
        side: BorderSide(color: t.primaryTrazo, width: 1.4),
      ),
      FormaIdentidad.glass || FormaIdentidad.chamfer => null,
    };

/// La elevación del botón flotante. En Dulce, 0: sin la sombra de Material,
/// igual que las tarjetas de esa identidad. En las otras dos, null: la de
/// Material.
double? elevacionBotonFlotante(IdentidadPaleta id) => switch (id.forma) {
  FormaIdentidad.pill => 0,
  FormaIdentidad.glass || FormaIdentidad.chamfer => null,
};

/// El tamaño de las burbujas del ritmo en las filas. En Dulce, 14: a 11 la
/// primera burbuja queda en unos 4 px, y la letra manuscrita pesa más. Las
/// otras dos identidades se quedan en 11. Sin números sueltos en las filas.
double tamanoRitmoFila(IdentidadPaleta id) => switch (id.forma) {
  FormaIdentidad.pill => 14,
  FormaIdentidad.glass || FormaIdentidad.chamfer => 11,
};
