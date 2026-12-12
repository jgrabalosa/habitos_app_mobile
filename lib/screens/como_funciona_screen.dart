import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:norday_flutter_core/services/escribir_a_norday.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';

import '../l10n/app_localizations.dart';
import '../services/api_service_habitos.dart';

/// A dónde llega «Escríbenos».
const String direccionNorday = 'hola@norday.app';

/// Los apartados de «Cómo funciona». [id] es lo que se mide
/// (`como_funciona_<id>` en `ayuda_abierta`) y lo que usará «Saber más» de los
/// «?» para abrir la pantalla con un apartado ya desplegado.
enum ApartadoComoFunciona {
  hoy('hoy'),
  diarios('diarios_semanales'),
  nori('nori'),
  puntos('puntos'),
  logros('logros'),
  ritmo('ritmo'),
  widget('widget'),
  cuenta('cuenta');

  const ApartadoComoFunciona(this.id);

  final String id;

  /// El valor de `ayuda` del evento.
  String get idMedicion => 'como_funciona_$id';

  String titulo(AppLocalizations l) => switch (this) {
    hoy => l.comoFuncionaHoyTitulo,
    diarios => l.comoFuncionaDiariosTitulo,
    nori => l.comoFuncionaNoriTitulo,
    puntos => l.comoFuncionaPuntosTitulo,
    logros => l.comoFuncionaLogrosTitulo,
    ritmo => l.comoFuncionaRitmoTitulo,
    widget => l.comoFuncionaWidgetTitulo,
    cuenta => l.comoFuncionaCuentaTitulo,
  };

  String cuerpo(AppLocalizations l) => switch (this) {
    hoy => l.comoFuncionaHoyCuerpo,
    diarios => l.comoFuncionaDiariosCuerpo,
    nori => l.comoFuncionaNoriCuerpo,
    puntos => l.comoFuncionaPuntosCuerpo,
    logros => l.comoFuncionaLogrosCuerpo,
    ritmo => l.comoFuncionaRitmoCuerpo,
    widget => l.comoFuncionaWidgetCuerpo,
    cuenta => l.comoFuncionaCuentaCuerpo,
  };
}

/// Si el usuario tiene algún hábito. Por defecto, del backend.
typedef CargarHayHabitos = Future<bool> Function(int usuarioId);

Future<bool> _hayHabitosEnBackend(int usuarioId) async =>
    (await ApiServiceHabitos.getResumenHabitos(usuarioId)).isNotEmpty;

Future<void> _medirApartado(String id) => AnalyticsCore.ayudaAbierta(id);

/// El «Saber más» de los «?»: abre «Cómo funciona» con [apartado] ya
/// desplegado. Sin `alVerPista`, así que no necesita saber quién es el
/// usuario. El apartado abierto así no se mide: `ayuda_abierta` ya contó el
/// «?».
Future<void> abrirComoFunciona(
  BuildContext context,
  ApartadoComoFunciona apartado,
) => Navigator.of(context).push<void>(
  MaterialPageRoute(builder: (_) => ComoFuncionaScreen(abierto: apartado)),
);

/// «Cómo funciona»: las reglas de Norday en ocho apartados, en el orden de la app, que
/// se despliegan (uno abierto a la vez), y, abajo, «Ver otra vez la guía».
///
/// Las cifras de los textos salen del backend (`ParametrosPremio`,
/// `MascotaService`): si cambian allí, se cambian en los `comoFunciona…` de
/// los `app_*.arb`.
class ComoFuncionaScreen extends StatefulWidget {
  /// Solo lo usa «Ver otra vez la pista» (con [alVerPista]); sin ella basta 0.
  final int usuarioId;

  /// El apartado que arranca desplegado, o `null` para ninguno.
  final ApartadoComoFunciona? abierto;

  /// Vuelve a Hoy y lanza la pista; el `bool` es «hay hábitos» (si no se sabe,
  /// `true`). Sin él, el botón no sale. Lo llama la pantalla después de
  /// cerrarse.
  final ValueChanged<bool>? alVerPista;

  final CargarHayHabitos cargarHayHabitos;

  /// Cómo se mide un apartado al desplegarlo. Por defecto, Analytics.
  final Future<void> Function(String id) medir;

  const ComoFuncionaScreen({
    super.key,
    this.usuarioId = 0,
    this.abierto,
    this.alVerPista,
    this.cargarHayHabitos = _hayHabitosEnBackend,
    this.medir = _medirApartado,
  });

  @override
  State<ComoFuncionaScreen> createState() => _ComoFuncionaScreenState();
}

class _ComoFuncionaScreenState extends State<ComoFuncionaScreen> {
  ApartadoComoFunciona? _abierto;

  /// `null` = no se sabe (cargando o sin red).
  bool? _hayHabitos;

  @override
  void initState() {
    super.initState();
    _abierto = widget.abierto;
    if (widget.alVerPista != null) _comprobarHabitos();
  }

  Future<void> _comprobarHabitos() async {
    try {
      final hay = await widget.cargarHayHabitos(widget.usuarioId);
      if (mounted) setState(() => _hayHabitos = hay);
    } catch (e) {
      // Sin red no se sabe: se queda en null y la pista sale con el círculo
      // (si no aparece, el recorrido saca su botón para seguir).
      debugPrint('Cómo funciona: no se pudo saber si hay hábitos: $e');
    }
  }

  void _alternar(ApartadoComoFunciona a) {
    final abre = _abierto != a;
    setState(() => _abierto = abre ? a : null);
    if (abre) widget.medir(a.idMedicion);
  }

  Future<void> _escribir(AppLocalizations l) async {
    final mensajes = ScaffoldMessenger.of(context);
    final aviso = l.comoFuncionaEscribenosSinCorreo(direccionNorday);
    final abierto = await escribirANorday(
      direccion: direccionNorday,
      asunto: l.comoFuncionaEscribenosAsunto,
    );
    if (!abierto) mensajes.showSnackBar(SnackBar(content: Text(aviso)));
  }

  void _verPista() {
    final alVerPista = widget.alVerPista;
    final hay = _hayHabitos ?? true;
    Navigator.pop(context);
    if (alVerPista != null) {
      // Cuando Hoy ya está a la vista.
      WidgetsBinding.instance.addPostFrameCallback((_) => alVerPista(hay));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    // Sin backgroundColor: el papel de Dulce lo pone el Scaffold, porque su
    // fondo solo dibuja las burbujas. Transparente, se veía negro.
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(l.comoFuncionaTitulo),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: FondoIdentidad.habitacion()),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Center(
                  child: NoriVestida(
                    fase: 'cria',
                    estado: 'exultante',
                    tamano: 96,
                    prendas: prendasEquipadasNotifier,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final a in ApartadoComoFunciona.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _Apartado(
                      apartado: a,
                      abierto: _abierto == a,
                      alPulsar: () => _alternar(a),
                    ),
                  ),
                if (widget.alVerPista != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _verPista,
                      icon: const Icon(LucideIcons.lightbulb),
                      label: Text(l.comoFuncionaVerPista),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _escribir(l),
                    icon: const Icon(LucideIcons.mail),
                    label: Text(l.comoFuncionaEscribenos),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Apartado extends StatelessWidget {
  final ApartadoComoFunciona apartado;
  final bool abierto;
  final VoidCallback alPulsar;

  const _Apartado({
    required this.apartado,
    required this.abierto,
    required this.alPulsar,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = tokens(context);
    final id = identidad(context);
    final tema = Theme.of(context).textTheme;
    final reducir = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Widget cuerpo = abierto
        ? Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Text(
              apartado.cuerpo(l),
              style: tema.bodyMedium?.copyWith(color: t.text),
            ),
          )
        : const SizedBox(width: double.infinity);

    // La tarjeta de la identidad, no una caja a mano: en Dulce una caja
    // blanca sin el filo a lápiz tapaba las burbujas y parecía un corte. El
    // toque es solo de la cabecera, así que el InkWell va dentro, sobre un
    // Material transparente y con la forma de la tarjeta.
    return SuperficieIdentidad(
      relleno: EdgeInsets.zero,
      child: Semantics(
        container: true,
        expanded: abierto,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: alPulsar,
                customBorder: formaIdentidad(id, radio: id.radioSecundario),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          apartado.titulo(l),
                          style: tema.titleMedium?.copyWith(color: t.text),
                        ),
                      ),
                      Icon(
                        abierto
                            ? LucideIcons.chevronUp
                            : LucideIcons.chevronDown,
                        size: 20,
                        color: t.points,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Con «reducir movimiento», sin AnimatedSize: con duración cero
            // se marca a sí mismo durante su layout (aserción de Flutter).
            if (reducir)
              cuerpo
            else
              AnimatedSize(
                duration: AppMovimiento.corto,
                alignment: Alignment.topCenter,
                child: cuerpo,
              ),
          ],
        ),
      ),
    );
  }
}
