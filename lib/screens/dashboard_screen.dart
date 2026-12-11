import 'dart:async';

import 'package:flutter/material.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import '../l10n/app_localizations.dart';
import '../l10n/textos_minutos.dart';
import '../services/api_service_habitos.dart';
import '../services/analytics_service.dart';
import '../services/habitos_refresh.dart';
import '../services/oferta_widget_nori.dart';
import '../services/postal_cierre.dart';
import '../services/app_refresh.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habito.dart';
import '../models/hoy.dart';
import '../services/anclas_recorrido.dart';
import '../services/pistas_nori.dart';
import '../services/recorrido_onboarding.dart';
import '../widgets/estados_hoy.dart';
import '../widgets/nota_pista.dart';
import '../widgets/identidad_ui.dart';
import '../widgets/panel_ritmo.dart';
import '../widgets/cabecera_otro_dia.dart';
import '../widgets/tira_semana.dart';
import '../widgets/transito_fila.dart';
import '../services/descubrimiento_detalle.dart';
import '../widgets/chevron_detalle.dart';
import '../widgets/panel_minutos.dart';
import 'como_funciona_screen.dart';
import 'dashboard_logica.dart';
import 'habito_detalle_screen.dart';
import 'ideas_habito_screen.dart';
import 'home_shell.dart' show destinoTrasLogin;

/// Lunes de la semana ISO a la que pertenece [dia], a medianoche.
///
/// Se construye con el constructor de DateTime y no con
/// `subtract(Duration(days: ...))` a propósito: Duration es tiempo absoluto,
/// y en una zona cuyo cambio de horario cae a medianoche (varias de América
/// del Sur, y `pt` es un idioma soportado) restar días puede aterrizar a las
/// 23:00 del día anterior. El constructor normaliza el día fuera de rango y
/// no depende de la duración real del día.
DateTime lunesDeLaSemanaDe(DateTime dia) =>
    DateTime(dia.year, dia.month, dia.day - (dia.weekday - 1));

/// Si [fecha] cae antes del lunes de la semana de [hoy]. Es la misma regla
/// que aplica el backend al completar y al deshacer (el suelo es el lunes de
/// la semana en curso, lunes incluido). Está duplicada aquí porque el
/// cliente necesita conocerla para apagar el check: un control que se puede
/// tocar y siempre falla es peor que un control apagado.
bool esAnteriorALaSemanaEnCurso(DateTime fecha, DateTime hoy) => DateTime(
  fecha.year,
  fecha.month,
  fecha.day,
).isBefore(lunesDeLaSemanaDe(DateTime(hoy.year, hoy.month, hoy.day)));

/// El ISO del día equivalente a [hoyIso] desplazado [offsetSemanas] semanas,
/// o null si aún no se conoce el hoy del servidor.
///
/// Aritmética con el constructor de DateTime y no con `Duration`, por la
/// misma razón que en [lunesDeLaSemanaDe]: Duration es tiempo absoluto y en
/// una zona que cambia de hora a medianoche aterriza en el día anterior.
String? isoDeSemanaDesplazada(String? hoyIso, int offsetSemanas) {
  if (hoyIso == null) return null;
  final hoy = DateTime.parse(hoyIso);
  final base = DateTime(hoy.year, hoy.month, hoy.day + 7 * offsetSemanas);
  return base.toIso8601String().split('T')[0];
}

/// `AAAA-MM-DD` de [fecha], sin hora.
String _iso(DateTime fecha) => fecha.toIso8601String().split('T')[0];

class DashboardScreen extends StatefulWidget {
  /// Nori vive en esta franja de abajo (la caja de Nori más el margen de 12 de
  /// la burbuja arriba y abajo) para no tapar filas (T-193b, deja atrás T-071).
  /// El `padding` de abajo de la lista es igual, para que la última fila suba
  /// por encima de ella.
  // `tamanoNominal` es `@visibleForTesting` en el core; la tarjeta pide
  // usarlo para que la franja siga a la caja de Nori.
  static const double altoFranjaNori =
      // ignore: invalid_use_of_visible_for_testing_member
      MiniMascota.tamanoNominal + 2 * AppSpacing.ms;

  /// True cuando Hoy es la pestaña visible. El `PageView` la mantiene viva,
  /// así que su `initState` no se repite al volver: este es el único aviso.
  /// Mismo mecanismo que `activa` en `MascotaScreen`.
  final bool activa;

  /// Cómo volver a la pantalla de Nori; solo con la pantalla de Nori nueva
  /// encendida. Pasa al detalle del hábito, para la tienda de la pausa (T-147).
  final VoidCallback? alIrANori;

  const DashboardScreen({super.key, this.activa = true, this.alIrANori});

  /// Seam de test: el usuario de la sesión. En producción, el guardado.
  @visibleForTesting
  static Future<Map<String, dynamic>?> Function() cargarUsuario =
      ApiServiceCore.getUsuarioLocal;

  /// Seam de test: de dónde sale `/hoy`. En producción, la red.
  @visibleForTesting
  static Future<Map<String, dynamic>> Function(int usuarioId, {String? fecha})
  cargarHoy = ApiServiceHabitos.getHoy;

  /// Seam de test: la llamada que marca un paso del hábito. En producción, la
  /// red.
  @visibleForTesting
  static Future<Map<String, dynamic>> Function(int habitoId, {String? fecha})
  completarHabito = _completarConLaRed;

  /// Seam de test: lo que pide la reseña de Play. Por defecto, In-App Review.
  @visibleForTesting
  static Future<void> Function() solicitarResena = _resenaConInAppReview;

  /// Seam de test: el evento `resena_pedida` con su hito. Por defecto,
  /// Analytics.
  @visibleForTesting
  static Future<void> Function(int hito) registrarResenaPedida =
      AnalyticsHabitos.resenaPedida;

  /// Seam de test: si la sesión es de un invitado. En producción, el core.
  @visibleForTesting
  static Future<bool> Function() esInvitado = ApiServiceCore.esInvitado;

  /// Seam de test: abre la hoja «Guarda a Nori» con su `origen`. En
  /// producción, la del core.
  @visibleForTesting
  static Future<ResultadoGuardaANori?> Function(
    BuildContext context,
    String origen,
  )
  mostrarGuardaANori = _guardaANoriDelCore;

  /// Seam de test: la celebración de logros. En producción, la del core.
  @visibleForTesting
  static Future<void> Function(List<String> codigos) celebrarLogros =
      CelebracionService.mostrar;

  /// Seam de test: la ceremonia del cierre del día. En producción, la del
  /// core.
  @visibleForTesting
  static Future<ResultadoCierreDelDia> Function({
    required String titulo,
    required String despedida,
    String? textoCompartir,
  })
  mostrarCierre = mostrarCierreDelDia;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

Future<ResultadoGuardaANori?> _guardaANoriDelCore(
  BuildContext context,
  String origen,
) => GuardaANori.mostrar(
  context,
  origen: origen,
  destinoTrasLogin: destinoTrasLogin,
);

Future<Map<String, dynamic>> _completarConLaRed(
  int habitoId, {
  String? fecha,
}) => ApiServiceHabitos.completarHabito(habitoId, fecha: fecha);

Future<void> _resenaConInAppReview() async {
  final InAppReview inAppReview = InAppReview.instance;
  if (await inAppReview.isAvailable()) {
    // `requestReview()` no dice si se mostró el diálogo ni si el usuario
    // valoró —Google aplica su propia cuota y calla—, así que los reintentos
    // de los hitos siguientes van a ciegas a propósito.
    await inAppReview.requestReview();
  }
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  /// La pantalla entera, tal como la manda `/hoy` para el día que se mira.
  /// Null hasta la primera respuesta.
  HoyLeido? _hoy;

  /// El día que se mira, `AAAA-MM-DD`. Null es "hoy": se deja que el servidor
  /// decida qué día es hoy en la zona del usuario.
  String? _fechaMirada;

  /// Pasos marcados (positivos) o deshechos (negativos) en esta pantalla que
  /// `/hoy` todavía no ha devuelto, por hábito. Se vacía en cada carga: es
  /// sólo para que el check, el contador y el anillo cambien al momento.
  final Map<int, int> _pasosPendientes = {};

  /// Lo mismo para los hábitos de minutos: minutos sumados (positivos) o
  /// deshechos (negativos) que `/hoy` todavía no ha devuelto.
  final Map<int, int> _minutosPendientes = {};

  /// Cada carga lleva un número. Si el usuario toca dos días seguidos, la
  /// respuesta del primero no debe pisar la del segundo.
  int _cargaEnCurso = 0;

  bool _loading = true;
  int _usuarioId = 0;

  /// Las dos secciones se pueden plegar. Sólo dura mientras la pantalla vive.
  bool _hoyPlegada = false;
  bool _semanaPlegada = false;

  /// Días distintos en los que el usuario ha completado algún hábito. No es
  /// el número de checks: varios el mismo día cuentan como uno. Mide que
  /// vuelva, que es lo que da sentido a pedirle una reseña.
  int _diasUsoResena = 0;

  /// El último día ya contado, en `AAAA-MM-DD`, para no sumar dos veces.
  String _ultimaFechaResena = '';

  /// Días de uso en los que se pide la reseña. En el último se acaba: si a
  /// la tercera no la ha dejado, insistir sólo molesta.
  static const List<int> _hitosResena = [3, 15, 30];

  /// La marca de que un hito dejó la reseña por pedir: se pide tras la
  /// ceremonia del siguiente cierre del día.
  static const String _clavePendienteResena = 'resena_pendiente';

  /// El último día en que se cerró el día, en `AAAA-MM-DD`: una sola vez al
  /// día aunque se desmarque y se vuelva a marcar. Va por usuario, así que
  /// una cuenta nueva en el mismo móvil tiene el suyo.
  String _ultimaFechaCierre = '';

  /// Entre el último check del día y el final de su secuencia. Mientras
  /// tanto el día no se marca cerrado: el realce de la constelación no debe
  /// llegar antes que la fugaz, los logros y la valoración.
  bool _cierrePendiente = false;

  /// T-192b: un check ha cerrado el día pero ha salido un logro: la ceremonia
  /// espera a la próxima vez que Hoy se ponga a la vista.
  bool _cierreAplazado = false;

  /// Mientras corre la secuencia de `_trasCompletar`: los logros de ritmo que
  /// llegan con la recarga no se celebran encima.
  bool _secuenciaEnCurso = false;

  /// Logros de ritmo que llegaron durante la secuencia de un check.
  final List<String> _logrosAplazados = [];

  /// Hábitos con un check o un deshacer en la red: un solo envío a la vez.
  final Set<int> _checksEnVuelo = {};

  String get _claveCierre => 'cierre_dia_fecha_$_usuarioId';

  /// La pista de Nori «la primera vez» que está en pantalla (ver
  /// `PistasNori`), o null. Se cierra tocándola.
  String? _pistaAbierta;

  /// Para `extra_semana`: el hábito cuya tarjeta lleva la nota debajo, el que
  /// el usuario acaba de completar y por eso tiene a la vista.
  int? _pistaHabitoId;

  /// Si la última carga falló. Un SnackBar solo se iba y dejaba una lista
  /// vacía detrás, que se lee igual que "no tienes hábitos".
  bool _errorCarga = false;

  /// El tránsito visual de una fila de "pendientes" a "completados" al
  /// completarse hoy, cuando quedan más pendientes detrás. `null` en reposo.
  AnimationController? _ctrlTransito;
  int? _habitoEnTransito;

  /// Caida al codigo crudo si llega una frecuencia desconocida, igual que
  /// hace Catalogos: nunca se deja al usuario sin texto.
  String _frecuenciaLegible(AppLocalizations l, String codigo) =>
      switch (codigo) {
        'DIARIO' => l.frecDiario,
        'SEMANAL' => l.frecSemanal,
        _ => codigo,
      };

  @override
  void initState() {
    super.initState();
    _cargarDatos();
    cargarDetalleDescubierto();
    habitosCambiadosNotifier.addListener(_alCambiarHabitos);
    appRefreshNotifier.addListener(_alRefrescoApp);
  }

  void _alRefrescoApp() {
    if (!mounted) return;
    _recargarDesdeApp();
  }

  /// Al volver a la app desde fuera se recarga todo y se vuelve a hoy, porque
  /// puede haber pasado la medianoche.
  Future<void> _recargarDesdeApp() async {
    if (!mounted) return;
    _fechaMirada = null;
    await _cargarDatos();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activa && !oldWidget.activa) {
      _volverAHoy().then((_) {
        if (mounted) unawaited(_mostrarAplazados());
      });
    }
  }

  /// Lo que no salió tras un check por haber salido algo de más prioridad
  /// (logro > cierre del día > lo demás). Como mucho una cosa por llamada;
  /// devuelve si ha enseñado algo.
  Future<bool> _mostrarAplazados() async {
    if (!mounted || RecorridoOnboarding.instancia.activo || _secuenciaEnCurso) {
      return false;
    }
    if (_logrosAplazados.isNotEmpty) {
      final codigos = List<String>.of(_logrosAplazados);
      _logrosAplazados.clear();
      await DashboardScreen.celebrarLogros(codigos);
      return true;
    }
    if (_cierreAplazado) {
      _cierreAplazado = false;
      await _cerrarDia();
      return true;
    }
    return false;
  }

  /// Al volver a la pestaña se vuelve siempre al día de hoy. Sin esto, el día
  /// que estuvieras mirando sobrevive al cambio de pestaña, porque la
  /// pantalla no se destruye.
  Future<void> _volverAHoy() async {
    if (!mounted || _fechaMirada == null) return;
    _fechaMirada = null;
    await _cargarHoy();
  }

  @override
  void dispose() {
    habitosCambiadosNotifier.removeListener(_alCambiarHabitos);
    appRefreshNotifier.removeListener(_alRefrescoApp);
    _ctrlTransito?.dispose();
    final pista = _pistaAbierta;
    if (pista != null) PistasNori.cerrar(pista);
    super.dispose();
  }

  /// Pide enseñar una pista. Si puede salir, queda abierta hasta que se toque.
  /// [habitoId] solo lo usa `extra_semana`, para ponerla junto a su tarjeta.
  Future<void> _ofrecerPista(String id, {int? habitoId}) async {
    if (_pistaAbierta != null) return;
    if (!await PistasNori.intentar(id, usuarioId: _usuarioId)) return;
    if (!mounted) {
      PistasNori.cerrar(id);
      return;
    }
    setState(() {
      _pistaAbierta = id;
      _pistaHabitoId = habitoId;
    });
  }

  void _cerrarPista() {
    final id = _pistaAbierta;
    if (id == null) return;
    PistasNori.cerrar(id);
    setState(() {
      _pistaAbierta = null;
      _pistaHabitoId = null;
    });
  }

  /// La nota de la pista [id] si es la que está abierta; si no, nada.
  Widget _notaDePista(AppLocalizations l, String id) {
    if (_pistaAbierta != id) return const SizedBox.shrink();
    final texto = switch (id) {
      PistasNori.estaSemana => l.pistaEstaSemana,
      PistasNori.semanaCerrada => l.pistaSemanaCerrada,
      PistasNori.extraSemana => l.pistaExtraSemana,
      PistasNori.logros => l.pistaLogros,
      _ => '',
    };
    if (texto.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: NotaPista(
        key: ValueKey('nota_pista_$id'),
        texto: texto,
        onCerrar: _cerrarPista,
        etiquetaCerrar: l.pistaCerrar,
      ),
    );
  }

  /// Dice si hay una semana cerrada por contar (la apuntada es anterior a la
  /// en curso). No la apunta: `_evaluarPistas` lo hace cuando la pista sale o
  /// cuando no le toca. Sin semana anterior apuntada (primera apertura con
  /// esta versión) no hay nada que decir.
  Future<bool> _estrenaSemana(String lunes) =>
      PistasNori.estrenaSemana(_usuarioId, lunes);

  /// Las pistas que dependen de lo que trae `/hoy`: `esta_semana` si Hoy
  /// enseña esa sección y `semana_cerrada` en la primera apertura de una
  /// semana nueva. Solo mirando hoy y con la pestaña a la vista: una nota en
  /// una pestaña oculta se gastaría sin verse. `PistasNori` impone el resto
  /// (una al día, nunca con el alta ni otra nota abierta).
  Future<void> _evaluarPistas(HoyLeido hoy) async {
    if (!widget.activa || !hoy.viendoHoy || _usuarioId == 0) return;
    final lunes = _iso(lunesDeLaSemanaDe(DateTime.parse(hoy.hoy)));
    final estrena = await _estrenaSemana(lunes);
    if (!mounted) return;
    final haySemanal =
        hoy.deLaSemana.habitos.isNotEmpty ||
        hoy.delDia.habitos.any((f) => f.esSemanal);
    if (hoy.deLaSemana.habitos.isNotEmpty && !_semanaPlegada) {
      await _ofrecerPista(PistasNori.estaSemana);
    }
    if (estrena) {
      if (haySemanal && hoy.ritmoNivel != null) {
        await _ofrecerPista(PistasNori.semanaCerrada);
        // Solo si ha salido: si otra pista se le adelantó, se reintenta en la
        // siguiente carga (otro día, por la regla de una al día).
        if (_pistaAbierta == PistasNori.semanaCerrada) {
          await PistasNori.apuntarSemana(_usuarioId, lunes);
        }
      } else {
        // Sin semanales o sin ritmo no hay nada que contar de esta semana.
        await PistasNori.apuntarSemana(_usuarioId, lunes);
      }
    }
  }

  /// Los hábitos han cambiado en otra pestaña: dar de alta uno cambia las
  /// secciones y la tira.
  void _alCambiarHabitos() {
    if (!mounted) return;
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final usuario = await DashboardScreen.cargarUsuario();
    if (usuario == null || !mounted) return;
    setState(() {
      _usuarioId = usuario['usuarioId'] ?? 0;
    });
    // En paralelo: el estado de reseña y el del cierre no dependen de Hoy.
    await Future.wait([
      _cargarHoy(),
      _cargarEstadoResena(),
      _cargarEstadoCierre(),
    ]);
    // Momento tranquilo: Hoy ya está cargado.
    if (!mounted) return;
    if (await _mostrarAplazados()) return;
    if (mounted) await _avisoHuevo();
  }

  static const _claveHuevoVisto = 'muro_huevo_visto';
  static const _clavePrimerDiaVisto = 'muro_primer_dia_visto';
  static const _clavePrimerDiaFecha = 'muro_primer_dia_fecha';

  /// Aviso del primer día completo (`primer_dia`), tras la ceremonia del
  /// cierre. Devuelve si ha abierto la hoja. Solo invitados y una vez.
  Future<bool> _avisoPrimerDia() async {
    try {
      if (!await DashboardScreen.esInvitado() || !mounted) return false;
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_clavePrimerDiaVisto) == true) return false;
      await prefs.setBool(_clavePrimerDiaVisto, true);
      await prefs.setString(_clavePrimerDiaFecha, _fechaDeHoy());
      if (!mounted) return false;
      await DashboardScreen.mostrarGuardaANori(context, 'primer_dia');
      return true;
    } catch (_) {
      // Un aviso suave: si algo falla, no se insiste.
      return false;
    }
  }

  /// Aviso de cuando Nori sale del huevo (`huevo`) o a los 3 días de uso
  /// (`tres_dias`). Una vez; nunca con el recorrido activo ni el mismo día
  /// que salió el del primer día. Devuelve si ha abierto la hoja.
  Future<bool> _avisoHuevo() async {
    try {
      if (!mounted || RecorridoOnboarding.instancia.activo) return false;
      if (!await DashboardScreen.esInvitado() || !mounted) return false;
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_claveHuevoVisto) == true) return false;
      if (prefs.getString(_clavePrimerDiaFecha) == _fechaDeHoy()) return false;
      final fase = faseMascotaNotifier.value;
      final salioDelHuevo = fase == 'CRIA' || fase == 'ADULTO';
      if (!salioDelHuevo && _diasUsoResena < 3) return false;
      await prefs.setBool(_claveHuevoVisto, true);
      if (!mounted) return false;
      await DashboardScreen.mostrarGuardaANori(
        context,
        salioDelHuevo ? 'huevo' : 'tres_dias',
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Trae `/hoy` para el día que se mira. Es la única fuente de la pantalla:
  /// las dos secciones, la tira, el avance y los niveles de ritmo.
  Future<void> _cargarHoy() async {
    final carga = ++_cargaEnCurso;
    try {
      final data = await DashboardScreen.cargarHoy(
        _usuarioId,
        fecha: _fechaMirada,
      );
      final hoy = leerHoy(data);
      if (!mounted || carga != _cargaEnCurso) return;
      setState(() {
        _hoy = hoy;
        _pasosPendientes.clear();
        _minutosPendientes.clear();
        _loading = false;
        _errorCarga = false;
      });
      _publicarProgreso();
      // Los logros de ritmo se ganan al leer Hoy, que es cuando se ve que el
      // ritmo ha subido: se celebran aquí. Casi siempre no hay ninguno.
      if (hoy.logrosOtorgados.isNotEmpty) {
        if (_secuenciaEnCurso) {
          _logrosAplazados.addAll(hoy.logrosOtorgados);
        } else {
          DashboardScreen.celebrarLogros(hoy.logrosOtorgados);
        }
      }
      _evaluarPistas(hoy);
    } catch (e) {
      if (!mounted || carga != _cargaEnCurso) return;
      // El aviso efímero dice QUÉ ha fallado. El panel de error sólo sale si
      // no hay nada que enseñar: con datos de una carga anterior, mejor los
      // datos viejos que un panel de error.
      setState(() {
        _loading = false;
        _errorCarga = _hoy == null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            MensajesError.de(
              context,
              e,
              generico: AppLocalizations.of(context)!.dashSinConexion,
            ),
          ),
        ),
      );
    }
  }

  /// Mira otro día. Hoy se pide sin fecha, para que lo decida el servidor.
  /// «Crear mi primer hábito» del Hoy vacío. Hoy y Hábitos se recargan con
  /// el aviso.
  Future<void> _crearPrimerHabito() async {
    final guardado = await abrirAltaHabito(
      context,
      usuarioId: _usuarioId,
      esPrimerHabito: true,
    );
    if (guardado == true) notificarHabitosCambiados();
  }

  Future<void> _irADia(String fecha) async {
    final hoy = _hoy;
    setState(() {
      _fechaMirada = (hoy != null && fecha == hoy.hoy) ? null : fecha;
    });
    await _cargarHoy();
  }

  /// El mismo día de la semana, [semanas] semanas antes o después. Sin
  /// límite a propósito: cada semana es una sola llamada, y una flecha
  /// apagada sin motivo visible confunde más de lo que protege. El freno es
  /// el botón de volver a hoy.
  Future<void> _moverSemanas(int semanas) async {
    final hoy = _hoy;
    if (hoy == null) return;
    final base = DateTime.parse(hoy.fecha);
    await _irADia(
      _iso(DateTime(base.year, base.month, base.day + 7 * semanas)),
    );
  }

  Future<void> _cargarEstadoCierre() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _ultimaFechaCierre = prefs.getString(_claveCierre) ?? '';
    } catch (_) {
      // Si falla, como mucho el día se cerraría otra vez hoy.
    }
  }

  Future<void> _cargarEstadoResena() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dias = prefs.getInt('resena_dias_uso') ?? 0;
      final ultima = prefs.getString('resena_ultima_fecha') ?? '';
      if (mounted) {
        setState(() {
          _diasUsoResena = dias;
          _ultimaFechaResena = ultima;
        });
      }
    } catch (_) {
      // Si falla, se queda en cero: como mucho se le pedirá más tarde de la
      // cuenta, que es el lado bueno por el que equivocarse.
    }
  }

  /// La fila tal como se pinta: la de `/hoy` con los pasos que aún no ha
  /// devuelto la recarga.
  FilaHoy _vista(FilaHoy f, {required bool delDia}) {
    final hoy = _hoy;
    if (hoy == null) return f;
    if (f.esMinutos) {
      final minutos = _minutosPendientes[f.habito.habitoId] ?? 0;
      return f.conMinutos(minutos, delDia: delDia, fecha: hoy.fecha);
    }
    final pasos = _pasosPendientes[f.habito.habitoId] ?? 0;
    if (pasos == 0) return f;
    return f.conPasos(pasos, delDia: delDia, fecha: hoy.fecha);
  }

  List<FilaHoy> _filasDelDia() => [
    for (final f in _hoy?.delDia.habitos ?? const <FilaHoy>[])
      _vista(f, delDia: true),
  ];

  List<FilaHoy> _filasDeLaSemana() => [
    for (final f in _hoy?.deLaSemana.habitos ?? const <FilaHoy>[])
      _vista(f, delDia: false),
  ];

  /// La fila de un hábito, venga de la sección que venga.
  FilaHoy? _filaDe(int habitoId) {
    for (final f in [..._filasDelDia(), ..._filasDeLaSemana()]) {
      if (f.habito.habitoId == habitoId) return f;
    }
    return null;
  }

  /// Si se está mirando hoy y todo lo de la sección del día está hecho.
  bool _diaCompleto() {
    final hoy = _hoy;
    if (hoy == null || !hoy.viendoHoy) return false;
    final filas = _filasDelDia();
    return filas.isNotEmpty && filas.every((f) => f.hecho);
  }

  /// Arranca el tránsito visual de la fila de `habitoId` de "pendientes" a
  /// "completados". Devuelve la duración real del gesto (para que quien
  /// celebra sepa cuánto esperar), o `Duration.zero` si no se ha animado
  /// nada —con "reducir movimiento" la fila salta igual que antes.
  Duration _arrancarTransito(int habitoId) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return Duration.zero;
    }

    // Si ya había un tránsito en vuelo, se da por completado de golpe antes
    // de empezar el nuevo: no se permiten dos a la vez.
    _ctrlTransito?.dispose();
    _ctrlTransito = null;
    _habitoEnTransito = null;

    final id = identidad(context);
    // Dos fases —hundimiento y traslado— sobre el mismo controller:
    // RanuraTransito reparte 0.0-0.5 y 0.5-1.0 de su propio progreso.
    final duracion = id.duracionTransicion * 2;

    final ctrl = AnimationController(vsync: this, duration: duracion);
    _ctrlTransito = ctrl;
    _habitoEnTransito = habitoId;
    ctrl.forward().then((_) {
      if (!mounted) return;
      setState(() {
        _habitoEnTransito = null;
      });
      ctrl.dispose();
      _ctrlTransito = null;
    });
    return duracion;
  }

  /// Marca un paso del hábito el día que se mira.
  Future<void> _completar(int habitoId) async {
    // Red de seguridad: con la pista abierta el check no responde (ver
    // `checkTocable`), así que aquí no debería llegar.
    if (RecorridoOnboarding.instancia.activo) return;
    final hoy = _hoy;
    final antes = _filaDe(habitoId);
    if (hoy == null || antes == null) return;

    // Un semanal se apunta una vez por día como mucho.
    if (antes.esSemanal && antes.completadoEnFecha) return;

    final enDelDia = hoy.delDia.habitos.any(
      (f) => f.habito.habitoId == habitoId,
    );
    final esHoy = hoy.viendoHoy;

    if (!_checksEnVuelo.add(habitoId)) return;

    // El check se pinta al momento, como deshacer: si la red falla, se
    // devuelve lo local y se avisa.
    final completoAntes = esHoy && enDelDia && _diaCompleto();
    setState(() {
      _pasosPendientes[habitoId] = (_pasosPendientes[habitoId] ?? 0) + 1;
    });
    // El realce del día cerrado no puede llegar antes que su ceremonia.
    final cierraEsteCheck =
        esHoy && enDelDia && !completoAntes && _diaCompleto();
    if (cierraEsteCheck) _cierrePendiente = true;
    _publicarProgreso();
    HapticFeedback.mediumImpact();
    SonidoService.reproducir('completar');

    final Map<String, dynamic> resultado;
    try {
      // Hoy se manda sin fecha y lo resuelve el servidor en la zona del
      // usuario; otro día, con la suya.
      resultado = await DashboardScreen.completarHabito(
        habitoId,
        fecha: esHoy ? null : hoy.fecha,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _pasosPendientes[habitoId] = (_pasosPendientes[habitoId] ?? 0) - 1;
        });
        if (cierraEsteCheck) _cierrePendiente = false;
        _publicarProgreso();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              MensajesError.de(
                context,
                e,
                generico: AppLocalizations.of(context)!.dashSinConexion,
              ),
            ),
          ),
        );
      }
      return;
    } finally {
      _checksEnVuelo.remove(habitoId);
    }

    await _trasCompletar(
      habitoId,
      antes: antes,
      enDelDia: enDelDia,
      esHoy: esHoy,
      resultado: resultado,
      completoAntes: completoAntes,
      yaPintado: true,
      aplicarEnPantalla: () {},
    );
  }

  /// Abre el panel de minutos de un hábito de minutos, para el día que se
  /// mira. Tocar su anillo no completa nada de golpe: los minutos se eligen
  /// en el panel, y lo que vuelve de él se pinta y se celebra aquí, igual que
  /// un check.
  Future<void> _abrirPanelMinutos(int habitoId) async {
    // Red de seguridad, como en `_completar`: con la pista abierta el anillo
    // no responde (ver `minutosTocables`).
    if (RecorridoOnboarding.instancia.activo) return;
    final hoy = _hoy;
    final fila = _filaDe(habitoId);
    if (hoy == null || fila == null) return;

    final resultado = await mostrarPanelMinutos(
      context,
      fila: fila,
      fechaDia: hoy.fecha,
      esHoy: hoy.viendoHoy,
    );
    if (resultado == null || !mounted) return;
    // Mientras el panel estaba abierto ha podido llegar una recarga: lo que
    // cuenta es la fila de ahora.
    final antes = _filaDe(habitoId) ?? fila;
    final ahora = _hoy ?? hoy;

    if (resultado.tipo == TipoResultadoMinutos.desconocido) {
      // Se cerró tras un envío sin respuesta clara: puede que se registrara.
      // Manda el servidor.
      solicitarRefrescoMascota();
      await _cargarHoy();
      return;
    }

    final completado = resultado.completado;
    if (resultado.tipo == TipoResultadoMinutos.deshecho || completado == null) {
      // Deshecho: se quita en pantalla al momento y manda la recarga, igual
      // que al deshacer un check.
      setState(() {
        _minutosPendientes[habitoId] =
            (_minutosPendientes[habitoId] ?? 0) + resultado.minutos;
      });
      _publicarProgreso();
      HapticFeedback.selectionClick();
      solicitarRefrescoMascota();
      await _cargarHoy();
      return;
    }

    final enDelDiaMin = ahora.delDia.habitos.any(
      (f) => f.habito.habitoId == habitoId,
    );
    await _trasCompletar(
      habitoId,
      antes: antes,
      enDelDia: enDelDiaMin,
      esHoy: ahora.viendoHoy,
      completoAntes: ahora.viendoHoy && enDelDiaMin && _diaCompleto(),
      resultado: completado,
      // En minutos, «hábito completado» es la entrada que deja el día hecho;
      // no cada entrada ni las de por encima de la meta.
      contarEnAnalytics: entradaDejaDiaHecho(antes, resultado.minutos),
      aplicarEnPantalla: () {
        _minutosPendientes[habitoId] =
            (_minutosPendientes[habitoId] ?? 0) + resultado.minutos;
      },
    );
  }

  /// Todo lo que sigue a un completado que el servidor ya ha aceptado, venga
  /// del check o del panel de minutos: la mascota, el sonido, el cambio en
  /// pantalla ([aplicarEnPantalla], dentro de un `setState`), el tránsito de
  /// la fila, la recarga, los logros, los puntos, la valoración y el cierre
  /// del día.
  Future<void> _trasCompletar(
    int habitoId, {
    required FilaHoy antes,
    required bool enDelDia,
    required bool esHoy,
    required Map<String, dynamic> resultado,
    required VoidCallback aplicarEnPantalla,
    required bool completoAntes,
    bool yaPintado = false,
    bool contarEnAnalytics = true,
  }) async {
    var hayModal = true;
    _secuenciaEnCurso = true;
    try {
      hayModal = await _secuenciaTrasCompletar(
        habitoId,
        antes: antes,
        enDelDia: enDelDia,
        esHoy: esHoy,
        resultado: resultado,
        aplicarEnPantalla: aplicarEnPantalla,
        completoAntes: completoAntes,
        yaPintado: yaPintado,
        contarEnAnalytics: contarEnAnalytics,
      );
    } finally {
      _secuenciaEnCurso = false;
    }
    // Si este check no ha enseñado ningún modal, es momento de lo aplazado.
    if (!hayModal) await _mostrarAplazados();
  }

  /// La secuencia en sí de [_trasCompletar]. Devuelve si ha enseñado un modal
  /// (un logro o el cierre del día).
  Future<bool> _secuenciaTrasCompletar(
    int habitoId, {
    required FilaHoy antes,
    required bool enDelDia,
    required bool esHoy,
    required Map<String, dynamic> resultado,
    required VoidCallback aplicarEnPantalla,
    required bool completoAntes,
    required bool yaPintado,
    required bool contarEnAnalytics,
  }) async {
    final List<String> logrosOtorgados = resultado['logros'];
    final int puntosGanados = resultado['puntosGanados'];
    final int puntosExtraSemana = resultado['puntosExtraSemana'] ?? 0;

    // Completar cambia el ánimo de la mascota en el servidor: hay que avisar a
    // quien la esté pintando (la mini-mascota flotante no se entera sola).
    solicitarRefrescoMascota();

    // Analytics en segundo plano: no bloquea la celebración
    if (contarEnAnalytics) {
      AnalyticsHabitos.habitoCompletado(antes.habito.frecuencia);
    }

    // Feedback háptico + sonido
    if (!yaPintado) {
      HapticFeedback.mediumImpact();
      SonidoService.reproducir('completar');
    }

    if (!mounted) return true;
    // `completoAntes` (día ya completo, p. ej. minutos de más) lo calcula
    // quien llama antes de pintar: ese completado no cierra el día.
    if (!yaPintado) setState(aplicarEnPantalla);
    final despues = _filaDe(habitoId);

    // El tránsito de la fila a "completados" sólo tiene sentido en la sección
    // del día de hoy, si con este paso la fila pasa a hecha y queda al menos
    // otra pendiente detrás.
    final pasaAHecha = !antes.hecho && (despues?.hecho ?? false);
    final quedanPendientes = _filasDelDia().any(
      (f) => f.habito.habitoId != habitoId && !f.hecho,
    );
    final Duration duracionTransito =
        esHoy && enDelDia && pasaAHecha && quedanPendientes
        ? _arrancarTransito(habitoId)
        : Duration.zero;

    // Si con este paso el día queda completo, el cierre espera al final de
    // la secuencia (ver `_cierrePendiente`).
    final diaCompleto = esHoy && enDelDia && !completoAntes && _diaCompleto();
    if (diaCompleto) _cierrePendiente = true;

    if (!yaPintado) _publicarProgreso();

    // La verdad la trae /hoy: contadores, avance, tira y ritmo. En segundo
    // plano, sin bloquear la celebración.
    _cargarHoy();

    // Si arrancó el tránsito de la fila, la celebración espera a que termine.
    // Sin tránsito se conserva una pausa corta.
    await Future.delayed(
      duracionTransito > Duration.zero
          ? duracionTransito
          : const Duration(milliseconds: 400),
    );

    // Un solo modal por gesto (T-192b): celebración de logro > cierre del día
    // > lo demás. Lo que no sale se aplaza (ver `_mostrarAplazados`).
    final hayLogro = logrosOtorgados.isNotEmpty;
    if (hayLogro) {
      await DashboardScreen.celebrarLogros(logrosOtorgados);
      // Tras la celebración, la nota que dice dónde están todos los logros. Si
      // hoy ya salió otra pista, espera (la regla es de `PistasNori`).
      await _ofrecerPista(PistasNori.logros);
    }
    if (puntosGanados > 0 && mounted) {
      AnimacionPuntos.mostrar(context, puntosGanados);
    }
    // Al cobrar el extra de la semana se dice por qué ha llegado (sección 11
    // del rediseño de rachas).
    if (puntosExtraSemana > 0 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.dashExtraSemana(puntosExtraSemana),
          ),
        ),
      );
      // La primera vez, la nota que lo explica, bajo la tarjeta que acaba de
      // completar el usuario.
      // Solo si no hay otro modal: si no, no se pide y sale con el siguiente.
      if (!hayLogro && !diaCompleto) {
        await _ofrecerPista(PistasNori.extraSemana, habitoId: habitoId);
      }
    }

    // El día de uso se cuenta antes del cierre: si hoy es un hito y además se
    // cierra el día, la reseña sale en este mismo cierre.
    await _registrarDiaDeUso();

    if (diaCompleto) {
      if (hayLogro) {
        // Sin ceremonia ahora: el día no se marca cerrado sin ella.
        _cierreAplazado = true;
      } else {
        await _cerrarDia();
      }
    }
    return hayLogro || diaCompleto;
  }

  /// El cierre del día, al final de toda la secuencia del último check: el
  /// día queda cerrado (en Profundidad, la constelación realzada; en Dulce, el
  /// ramo). Una vez al día, y nunca mientras la pista de Hoy está abierta. Va antes de la
  /// reseña de Play para que no se coma el momento.
  Future<void> _cerrarDia() async {
    final hoy = _fechaDeHoy();
    if (mounted &&
        _diaCompleto() &&
        !RecorridoOnboarding.instancia.activo &&
        hoy != _ultimaFechaCierre) {
      _ultimaFechaCierre = hoy;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_claveCierre, hoy);
      } catch (_) {
        // Si no se guarda, como mucho saldría otra vez hoy.
      }
      // Desde aquí el día ya cuenta como cerrado: la ceremonia enciende el
      // realce, y cualquier refresco a media ceremonia lo tiene que respetar.
      _cierrePendiente = false;
      // La ceremonia de fin de día: la constelación en Profundidad, el ramo en
      // Dulce y el letrero de neón en Neotokyo+ (core 0.57.0). Al irse el velo
      // queda el realce del día cerrado, que pone _publicarProgreso, justo
      // debajo.
      if (mounted) {
        final l = AppLocalizations.of(context)!;
        final resultado = await DashboardScreen.mostrarCierre(
          titulo: l.dashTodoHecho,
          despedida: l.dashDisfruta,
          textoCompartir: l.cierreCompartir,
        );
        var hojaAbierta = false;
        if (resultado == ResultadoCierreDelDia.compartir) {
          // El día que se comparte no se pide la reseña: la marca pendiente
          // se queda para el siguiente cierre.
          if (mounted) {
            final progreso = progresoDiaNotifier.value;
            await PostalCierre.compartir(
              context,
              total: progreso.total,
              fecha: progreso.fecha ?? DateTime.now(),
            );
          }
        } else {
          // Justo después de la ceremonia: el aviso del primer día de un
          // invitado, que va en lugar de la reseña (se queda para el
          // siguiente cierre); si no, la reseña pendiente de un hito.
          hojaAbierta = await _avisoPrimerDia();
          if (!hojaAbierta) hojaAbierta = await _pedirResenaPendiente();
        }
        if (!hojaAbierta && mounted) hojaAbierta = await _avisoHuevo();
        // Una sola hoja por cierre: si ya salió la del invitado, la reseña o
        // la de Huevo, la del widget espera al siguiente cierre.
        if (!hojaAbierta && mounted) {
          await OfertaWidgetNori.trasCierreDelDia(context);
        }
      }
    }
    _cierrePendiente = false;
    if (mounted) _publicarProgreso();
  }

  /// Hoy en el reloj del móvil, en `AAAA-MM-DD`.
  static String _fechaDeHoy() {
    final ahora = DateTime.now();
    return '${ahora.year.toString().padLeft(4, '0')}-'
        '${ahora.month.toString().padLeft(2, '0')}-'
        '${ahora.day.toString().padLeft(2, '0')}';
  }

  /// Deshace el último paso del hábito el día que se mira.
  ///
  /// El `registroId` no viaja en `/hoy`, así que se busca en el momento entre
  /// los registros de ese día. Es una acción rara, y así no hay un id
  /// guardado que se quede rancio si el hábito se marcó desde otro sitio.
  Future<void> _deshacer(int habitoId) async {
    final l = AppLocalizations.of(context)!;
    final hoy = _hoy;
    if (hoy == null) return;
    final fecha = hoy.fecha;
    if (!_checksEnVuelo.add(habitoId)) return;
    try {
      await _deshacerEnVuelo(habitoId, l, fecha);
    } finally {
      _checksEnVuelo.remove(habitoId);
    }
  }

  Future<void> _deshacerEnVuelo(
    int habitoId,
    AppLocalizations l,
    String fecha,
  ) async {
    // Apagado local inmediato: el usuario ha tocado un check marcado y lo que
    // espera es verlo apagarse, no esperar a la red.
    setState(() {
      _pasosPendientes[habitoId] = (_pasosPendientes[habitoId] ?? 0) - 1;
    });
    _publicarProgreso();
    HapticFeedback.selectionClick();

    try {
      final registros = await ApiServiceHabitos.getRegistrosHabito(habitoId);
      final candidatos = registros
          .cast<Map<String, dynamic>>()
          .where((r) => r['fecha'] == fecha)
          .toList();
      if (candidatos.isEmpty) {
        throw Exception('No hay un registro en esa fecha');
      }
      final registro = candidatos.reduce(
        (a, b) => (a['registroId'] as int) > (b['registroId'] as int) ? a : b,
      );
      await ApiServiceHabitos.deshacerRegistro(registro['registroId'] as int);
    } catch (e) {
      // El paso sigue vivo en el servidor: se devuelve lo local.
      if (!mounted) return;
      setState(() {
        _pasosPendientes[habitoId] = (_pasosPendientes[habitoId] ?? 0) + 1;
      });
      _publicarProgreso();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            esSoloDeshacerElUltimo(e)
                ? l.dashDeshacerSoloUltimo
                : MensajesError.de(context, e, generico: l.dashDeshacerError),
          ),
        ),
      );
      return;
    }

    // Deshacer devuelve experiencia a la mascota: quien la esté pintando no
    // se entera solo.
    solicitarRefrescoMascota();

    // Y el servidor manda sobre lo local, igual que al completar.
    await _cargarHoy();
  }

  /// Suma un día de uso si hoy no estaba contado, y pide la reseña si con
  /// eso se alcanza uno de los hitos.
  ///
  /// Se llama al completar un hábito, no al abrir la app: abrirla y no hacer
  /// nada no es usarla.
  Future<void> _registrarDiaDeUso() async {
    try {
      final ahora = DateTime.now();
      final hoy =
          '${ahora.year.toString().padLeft(4, '0')}-'
          '${ahora.month.toString().padLeft(2, '0')}-'
          '${ahora.day.toString().padLeft(2, '0')}';
      if (hoy == _ultimaFechaResena) return;

      final dias = _diasUsoResena + 1;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('resena_dias_uso', dias);
      await prefs.setString('resena_ultima_fecha', hoy);
      if (mounted) {
        setState(() {
          _diasUsoResena = dias;
          _ultimaFechaResena = hoy;
        });
      }

      // En un hito no se pide en el acto: se apunta, y se pide al cerrarse la
      // ceremonia del siguiente cierre del día. La marca vive en el
      // dispositivo, así que sobrevive a cerrar la app.
      if (_hitosResena.contains(dias)) {
        await prefs.setBool(_clavePendienteResena, true);
      }
    } catch (_) {
      // Contar días no es crítico: si falla, no se molesta al usuario.
    }
  }

  /// Pide la reseña si hay una marca pendiente, y la borra. Se llama solo
  /// tras la ceremonia del cierre del día.
  /// Devuelve si ha pedido la reseña: entonces, en ese cierre no sale otra
  /// hoja (el aviso del huevo espera al siguiente momento tranquilo).
  Future<bool> _pedirResenaPendiente() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_clavePendienteResena) != true) return false;
      await prefs.remove(_clavePendienteResena);
      // Puede pedirse días después de llegar al hito: vale el último que no
      // pasa de los días de uso.
      final hitos = _hitosResena.where((h) => h <= _diasUsoResena);
      if (hitos.isNotEmpty) {
        await DashboardScreen.registrarResenaPedida(hitos.last);
      }
      await _solicitarResena();
      return true;
    } catch (_) {
      // Si no se puede leer o borrar la marca, no se pide ni se molesta.
      return false;
    }
  }

  Future<void> _solicitarResena() async {
    try {
      await DashboardScreen.solicitarResena();
    } catch (e) {
      // Si falla, no bloqueamos nada
    }
  }

  /// Publica en el core el progreso del día que se mira, para que el fondo de
  /// la identidad dibuje con él: cuántos hay en la sección del día, cuántos
  /// están hechos y el avance con lo hecho a medias.
  ///
  /// Se llama desde los puntos donde el dato cambia de verdad —las cargas,
  /// marcar y deshacer— y NUNCA desde `build`: notificar a un
  /// `ValueNotifier` durante un `build` es excepción o frame perdido.
  void _publicarProgreso() {
    final hoy = _hoy;
    if (hoy == null) return;
    final filas = _filasDelDia();
    publicarProgresoDia(
      hechos: filas.where((f) => f.hecho).length,
      total: filas.length,
      fecha: DateTime.parse(hoy.fecha),
      avance: avanceDelDia(filas) ?? 0,
      habitos: habitosParaElWidget(filas),
    );
    if (hoy.viendoHoy) {
      _publicarCierre();
    } else {
      // Otro día de la tira, aunque esté completo, se ve normal.
      marcarDiaCerrado(false);
    }
  }

  /// Hoy, completo y con su secuencia terminada, es un día cerrado.
  void _publicarCierre() {
    marcarDiaCerrado(!_cierrePendiente && _diaCompleto());
  }

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final l = AppLocalizations.of(context)!;
    final hoy = _hoy;

    return LayoutBuilder(
      builder: (context, constraints) {
        final areaSize = constraints.biggest;
        return Stack(
          children: [
            _loading
                ? const SkeletonHoy()
                : RefreshIndicator(
                    onRefresh: _cargarHoy,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        DashboardScreen.altoFranjaNori +
                            MediaQuery.of(context).padding.bottom,
                      ),
                      children: hoy == null
                          ? [
                              if (_errorCarga)
                                EstadoErrorHoy(onReintentar: _cargarHoy),
                            ]
                          : _contenido(l, t, hoy),
                    ),
                  ),
            if (!_loading && _usuarioId != 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: DashboardScreen.altoFranjaNori,
                child: Stack(
                  children: [
                    MiniMascota(
                      usuarioId: _usuarioId,
                      areaSize: Size(
                        areaSize.width,
                        DashboardScreen.altoFranjaNori,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  /// Todo lo que va dentro de la lista, una vez cargado `/hoy`.
  List<Widget> _contenido(
    AppLocalizations l,
    TokensContextuales t,
    HoyLeido hoy,
  ) {
    final filasDia = _filasDelDia();
    final filasSemana = _filasDeLaSemana();
    final hechosDia = filasDia.where((f) => f.hecho).length;
    final hechosSemana = filasSemana.where((f) => f.hecho).length;
    final viendoHoy = hoy.viendoHoy;

    // El check se apaga en un día futuro o de una semana anterior: el
    // backend no deja marcar ni deshacer ahí.
    final fechaMirada = DateTime.parse(hoy.fecha);
    final fechaHoy = DateTime.parse(hoy.hoy);
    final bool habilitado =
        !fechaMirada.isAfter(fechaHoy) &&
        !esAnteriorALaSemanaEnCurso(fechaMirada, fechaHoy);

    // El hábito en tránsito (ver _arrancarTransito) se queda en su posición
    // de "pendientes" aunque ya cuente como hecho, y aparece ADEMÁS al final
    // de "completados": las dos apariciones conviven mientras dura el gesto.
    final pendientes = <FilaHoy>[];
    final completados = <FilaHoy>[];
    for (final f in filasDia) {
      if (f.hecho && f.habito.habitoId != _habitoEnTransito) {
        completados.add(f);
      } else {
        pendientes.add(f);
      }
    }
    if (_habitoEnTransito != null) {
      final enTransito = filasDia.where(
        (f) => f.habito.habitoId == _habitoEnTransito,
      );
      if (enTransito.isNotEmpty) completados.add(enTransito.first);
    }

    final sinNada = filasDia.isEmpty && filasSemana.isEmpty;
    // Sin nada que hacer hoy, la pista de Hoy señala el check de la primera
    // fila de Esta semana (un primer hábito semanal que hoy no toca).
    final anclaEnSemana = viendoHoy && filasDia.isEmpty;

    return [
      // La línea del día que se mira, solo si no es hoy; luego la tira, pegada
      // al borde, que es lo que más se toca.
      CabeceraOtroDia(
        fecha: DateTime.parse(hoy.fecha),
        viendoHoy: viendoHoy,
        onHoy: () => _irADia(hoy.hoy),
      ),
      TiraSemana(
        dias: hoy.dias,
        diaSeleccionado: hoy.indiceFecha,
        indiceHoy: hoy.indiceHoy,
        onSeleccionar: (i) => _irADia(hoy.dias[i].fecha),
        onSemanaAnterior: () => _moverSemanas(-1),
        onSemanaSiguiente: () => _moverSemanas(1),
      ),
      const SizedBox(height: 12),
      if (hoy.ritmoNivel != null) ...[
        _tarjetaRitmo(l, t, hoy.ritmoNivel!),
        _notaDePista(l, PistasNori.semanaCerrada),
        const SizedBox(height: 4),
      ],
      _notaDePista(l, PistasNori.logros),
      if (sinNada)
        viendoHoy
            ? EstadoVacioHoy(alCrear: _crearPrimerHabito)
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  l.dashDiaSinHabitos,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: t.textMuted),
                ),
              ),
      if (filasDia.isNotEmpty) ...[
        _tituloSeccion(
          l,
          t,
          titulo: l.dashSeccionHoy,
          hechos: hechosDia,
          total: filasDia.length,
          plegada: _hoyPlegada,
          alPlegar: () => setState(() => _hoyPlegada = !_hoyPlegada),
        ),
        const SizedBox(height: 8),
        if (!_hoyPlegada) ...[
          // El letrero de Neotokyo+ o el ramo de Dulce, siempre arriba de la
          // sección, bajo su título y encima del primer hábito, creciendo con
          // cada hábito hecho (D-41; arriba desde el 20-nov, Quim).
          if (viendoHoy &&
              FiguraDelDiaHoy.tieneSitio(identidad(context).fondo)) ...[
            FiguraDelDiaHoy(total: filasDia.length),
            const SizedBox(height: 8),
          ],
          if (pendientes.isEmpty && viendoHoy)
            FinalDelDiaHoy(total: filasDia.length)
          else
            ...pendientes.asMap().entries.map(
              (e) => _filaEnLista(
                l,
                e.value,
                false,
                t,
                habilitado: habilitado,
                primera: viendoHoy && e.key == 0,
              ),
            ),
          if (completados.isNotEmpty) ...[
            const SizedBox(height: 8),
            Antetitulo(l.dashCompletados),
            const SizedBox(height: 8),
            ...completados.map(
              (f) => _filaEnLista(l, f, true, t, habilitado: habilitado),
            ),
          ],
        ],
        const SizedBox(height: 16),
      ],
      if (filasSemana.isNotEmpty) ...[
        _tituloSeccion(
          l,
          t,
          titulo: l.dashFlexiblesTitulo,
          hechos: hechosSemana,
          total: filasSemana.length,
          plegada: _semanaPlegada,
          alPlegar: () => setState(() => _semanaPlegada = !_semanaPlegada),
          ayuda: AyudaCampo(
            texto: l.dashAyudaFlexibles,
            etiquetaSemantica: l.dashAyudaFlexiblesEtiqueta,
            superindice: true,
            id: 'esta_semana',
            alSaberMas: () =>
                abrirComoFunciona(context, ApartadoComoFunciona.diarios),
          ),
          acento: t.streakText,
        ),
        _notaDePista(l, PistasNori.estaSemana),
        const SizedBox(height: 8),
        if (!_semanaPlegada)
          ...filasSemana.asMap().entries.map(
            (e) => _habitoCard(
              l,
              e.value,
              t,
              habilitado: habilitado,
              anclaPista: anclaEnSemana && e.key == 0,
            ),
          ),
      ],
    ];
  }

  /// El título de una sección: nombre, «1 de 4» y el botón de plegar.
  Widget _tituloSeccion(
    AppLocalizations l,
    TokensContextuales t, {
    required String titulo,
    required int hechos,
    required int total,
    required bool plegada,
    required VoidCallback alPlegar,
    Widget? ayuda,
    Color? acento,
  }) {
    final estilo = Theme.of(
      context,
    ).textTheme.titleSmall?.copyWith(color: t.text);
    // Con letra grande el contador baja de línea en vez de desbordar.
    return Row(
      children: [
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Antetitulo(titulo, color: acento ?? t.textMuted),
              ?ayuda,
              Text(l.dashSeccionContador(hechos, total), style: estilo),
            ],
          ),
        ),
        IconButton(
          icon: Icon(plegada ? LucideIcons.chevronDown : LucideIcons.chevronUp),
          iconSize: 20,
          visualDensity: VisualDensity.compact,
          color: t.textMuted,
          tooltip: plegada
              ? l.a11yDesplegarSeccion(titulo)
              : l.a11yPlegarSeccion(titulo),
          onPressed: alPlegar,
        ),
      ],
    );
  }

  /// Abre el panel «Tu ritmo». Si se toca un hábito, se va a su detalle.
  Future<void> _abrirPanelRitmo() async {
    final hoy = _hoy;
    if (hoy == null) return;
    final habito = await mostrarPanelRitmo(context, hoy);
    if (habito == null || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HabitoDetalleScreen(
          habitoId: habito.habitoId,
          usuarioId: _usuarioId,
          nombre: habito.nombre,
          descripcion: habito.descripcion,
          fechaInicio: habito.fechaInicio,
          codigoIcono: habito.codigoIcono,
          alIrANori: widget.alIrANori,
        ),
      ),
    );
    _cargarHoy();
  }

  /// La tarjeta del ritmo general: su palabra en una línea y el dibujo de la
  /// identidad. Al tocarla se abre el panel «Tu ritmo».
  Widget _tarjetaRitmo(AppLocalizations l, TokensContextuales t, int nivel) {
    final palabra = palabraRitmo(l, nivel);
    final texto = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      button: true,
      label: l.a11yRitmoGeneral(palabra, nivel),
      onTap: _abrirPanelRitmo,
      child: ExcludeSemantics(
        child: TarjetaIdentidad(
          onTap: _abrirPanelRitmo,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                // La palabra en el color de los puntos, el mismo de las
                // estrellas llenas: es lo que se ve de lejos. Una línea: la
                // causa ya se ve en el panel «Tu ritmo».
                Expanded(
                  child: Text(
                    palabra,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: texto.titleLarge?.copyWith(
                      color: t.pointsText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IndicadorNivel(nivel: nivel, tamano: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Una fila de la sección del día: la del hábito en tránsito (ver
  /// `_arrancarTransito`) se pinta dentro de un `RanuraTransito` animado por
  /// `_ctrlTransito`, una vez como origen (en pendientes) y otra como
  /// destino (en completados); las demás se pintan tal cual.
  Widget _filaEnLista(
    AppLocalizations l,
    FilaHoy f,
    bool enCompletados,
    TokensContextuales t, {
    required bool habilitado,
    bool primera = false,
  }) {
    final ctrl = _ctrlTransito;
    if (ctrl == null || f.habito.habitoId != _habitoEnTransito) {
      return _habitoCard(l, f, t, habilitado: habilitado, primera: primera);
    }

    final id = identidad(context);
    return AnimatedBuilder(
      animation: ctrl,
      child: _habitoCard(l, f, t, habilitado: habilitado),
      builder: (context, child) => RanuraTransito(
        progreso: ctrl.value,
        papel: enCompletados ? PapelTransito.destino : PapelTransito.origen,
        curva: id.curvaTransicion,
        child: child!,
      ),
    );
  }

  /// Una fila de hábito, de cualquiera de las dos secciones.
  ///
  /// `primera` marca la primera pendiente de hoy, donde se empuja el chevron
  /// del detalle.
  ///
  /// `anclaPista` engancha el ancla de la pista de Hoy en el check de esta
  /// fila: se usa en la primera fila de Esta semana cuando la sección Hoy está
  /// vacía (un primer hábito semanal que hoy no toca). No empuja el chevron.
  Widget _habitoCard(
    AppLocalizations l,
    FilaHoy f,
    TokensContextuales t, {
    required bool habilitado,
    bool primera = false,
    bool anclaPista = false,
  }) {
    final tarjeta = _tarjetaHabito(
      l,
      f,
      t,
      habilitado: habilitado,
      primera: primera,
      anclaPista: anclaPista,
    );
    // La nota de `extra_semana` va justo debajo de la tarjeta que acaba de
    // completarse.
    if (_pistaAbierta != PistasNori.extraSemana ||
        _pistaHabitoId != f.habito.habitoId) {
      return tarjeta;
    }
    return Column(children: [tarjeta, _notaDePista(l, PistasNori.extraSemana)]);
  }

  Widget _tarjetaHabito(
    AppLocalizations l,
    FilaHoy f,
    TokensContextuales t, {
    required bool habilitado,
    required bool primera,
    required bool anclaPista,
  }) {
    final Habito h = f.habito;
    final bool hecho = f.hecho;
    // El check se ve marcado si la fila cuenta como hecha o, en un semanal,
    // si ya se hizo el día que se mira: un semanal se apunta una vez por día.
    // En uno de minutos, si el día que se mira llegó a sus minutos.
    final bool checkMarcado = f.esMinutos
        ? f.diaHechoMinutos
        : hecho || (f.esSemanal && f.completadoEnFecha);

    return AnimatedOpacity(
      // La fila se apaga al completarse. Con "reducir movimiento" llega al
      // mismo valor, sin recorrido.
      duration: (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
          ? Duration.zero
          : const Duration(milliseconds: 400),
      opacity: hecho ? 0.80 : 1.0,
      child: TarjetaIdentidad(
        // En Hoy las tarjetas van más juntas (8) para que quepan más hábitos
        // sin desplazar; las demás pantallas conservan el valor por defecto.
        margen: const EdgeInsets.only(bottom: 8),
        // En Neotokyo+ el filo dice el estado: late mientras está pendiente,
        // se queda encendido al hacerlo. En un día que no se puede marcar
        // (futuro o de una semana anterior), fijo: no late lo que no se
        // puede hacer.
        filoNeon: !habilitado
            ? FiloNeon.fijo
            : (checkMarcado ? FiloNeon.encendido : FiloNeon.latiendo),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HabitoDetalleScreen(
                habitoId: h.habitoId,
                usuarioId: _usuarioId,
                nombre: h.nombre,
                descripcion: h.descripcion,
                fechaInicio: h.fechaInicio,
                codigoIcono: h.codigoIcono,
                alIrANori: widget.alIrANori,
              ),
            ),
          );
          _cargarHoy();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.ms,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // El icono del hábito, en el color secundario y a 20
                        // en las tres identidades. No cambia al completarse:
                        // lo hace la fila entera (la opacidad).
                        IconoHabito(h.icono),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Hero(
                            tag: 'habito-nombre-${h.habitoId}',
                            child: Material(
                              color: Colors.transparent,
                              child: Text(
                                h.nombre,
                                // Dos líneas antes de cortar: los nombres
                                // reales son frases.
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      decoration: hecho
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: hecho ? t.textMuted : t.text,
                                    ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        // Sólo empuja la primera tarjeta, y sólo hasta que se
                        // entra en un detalle por primera vez.
                        ValueListenableBuilder<bool>(
                          valueListenable: detalleDescubiertoNotifier,
                          builder: (context, descubierto, child) =>
                              ChevronDetalle(
                                color: t.primaryTrazo,
                                empujar: primera && !descubierto,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    // Debajo del nombre, la frecuencia con lo que lleva.
                    Row(
                      children: [
                        Flexible(
                          child: ChipIdentidad(
                            texto: _textoChip(l, f),
                            semanal: f.esSemanal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    // El mapa de la semana y el ritmo, en la misma línea; con
                    // letra grande o poco ancho, el ritmo baja en vez de
                    // desbordar.
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _miniHeatmap(f, t),
                        IndicadorNivel(
                          nivel: f.ritmoNivel,
                          tamano: tamanoRitmoFila(identidad(context)),
                          etiquetaSemantica: l.a11yRitmoHabito(
                            palabraRitmo(l, f.ritmoNivel),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Un hábito de minutos lleva el mismo check, pero su toque abre
              // el panel de minutos.
              if (f.esMinutos)
                _controlMinutos(
                  l,
                  f,
                  t,
                  habilitado: habilitado,
                  conAncla: primera || anclaPista,
                )
              else
                // En un día que no se puede tocar (futuro o de una semana
                // anterior) el check va apagado y sin toque.
                AnimatedOpacity(
                  duration:
                      (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
                      ? Duration.zero
                      : const Duration(milliseconds: 400),
                  opacity: habilitado ? 1.0 : 0.25,
                  child: CheckCircular(
                    key:
                        (primera || anclaPista) &&
                            RecorridoOnboarding.instancia.activo
                        ? AnclasRecorrido.checkHabito
                        : null,
                    hecho: checkMarcado,
                    onTap:
                        checkTocable(
                          habilitado: habilitado,
                          checkMarcado: checkMarcado,
                          pistaActiva: RecorridoOnboarding.instancia.activo,
                        )
                        ? () => _completar(h.habitoId)
                        : null,
                    onDeshacer: habilitado && f.completadoEnFecha
                        ? () => _deshacer(h.habitoId)
                        : null,
                    // El hábito hecho se pinta con `success`, no con
                    // `primary`: `primary` es lo que se puede tocar y esto es
                    // lo que ya está.
                    color: t.success,
                    etiquetaSemantica: l.a11yCompletarHabito(h.nombre),
                    etiquetaSemanticaDeshacer: l.a11yDeshacerHabito(h.nombre),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// El texto del chip: la frecuencia con lo que lleva. En un hábito de
  /// minutos, los minutos del día respecto a su objetivo («Diario · 20 / 30
  /// min», «Diario · 45 min / 1 h 30 min»), y en un semanal también los días
  /// de la semana.
  String _textoChip(AppLocalizations l, FilaHoy f) {
    final frecuencia = _frecuenciaLegible(l, f.habito.frecuencia);
    if (!f.esMinutos) {
      return l.dashChipFrecuencia(frecuencia, f.completados, f.meta);
    }
    final par = parMinutos(l, f.minutosHechos, f.minutosObjetivo ?? 0);
    return f.esSemanal
        ? l.dashChipMinutosSemanal(
            frecuencia,
            f.completados,
            f.meta,
            par.hechos,
            par.objetivo,
          )
        : l.dashChipMinutos(frecuencia, par.hechos, par.objetivo);
  }

  /// El control de un hábito de minutos: el mismo check que los de veces
  /// (Quim, 20-nov: un solo check en toda la app), marcado con el día hecho.
  /// Tocarlo no completa de golpe: abre el panel de minutos, también con el
  /// día hecho, porque se puede seguir sumando o deshacer. Lo que se lleva a
  /// medias lo dice el chip de la fila. Apagado en un día que no se puede
  /// tocar, como el de veces.
  Widget _controlMinutos(
    AppLocalizations l,
    FilaHoy f,
    TokensContextuales t, {
    required bool habilitado,
    required bool conAncla,
  }) {
    final h = f.habito;
    final pistaActiva = RecorridoOnboarding.instancia.activo;
    final tocable = minutosTocables(
      habilitado: habilitado,
      pistaActiva: pistaActiva,
    );
    final par = parMinutos(l, f.minutosHechos, f.minutosObjetivo ?? 0);
    final VoidCallback? alTocar = tocable
        ? () => _abrirPanelMinutos(h.habitoId)
        : null;
    final etiqueta = l.a11yMinutosHabito(h.nombre, par.hechos, par.objetivo);
    return AnimatedOpacity(
      duration: (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
          ? Duration.zero
          : const Duration(milliseconds: 400),
      opacity: habilitado ? 1.0 : 0.25,
      child: CheckCircular(
        key: conAncla && pistaActiva ? AnclasRecorrido.checkHabito : null,
        hecho: f.diaHechoMinutos,
        onTap: alTocar,
        // Con el día hecho, el toque también abre el panel.
        onDeshacer: alTocar,
        color: t.success,
        etiquetaSemantica: etiqueta,
        etiquetaSemanticaDeshacer: etiqueta,
      ),
    );
  }

  /// Los siete días de la semana que se mira, con lo hecho en cada uno.
  Widget _miniHeatmap(FilaHoy f, TokensContextuales t) {
    final id = identidad(context);
    final l = AppLocalizations.of(context)!;
    final hoyLeido = _hoy!;
    final fechas = f.fechasCompletadas;
    final hoy = DateTime.parse(hoyLeido.hoy);
    final bool esSemanal = f.esSemanal;
    final int meta = f.meta;
    final List<int> planificados = f.habito.diasPlanificados;
    final bool conPlan = esSemanal && planificados.isNotEmpty;

    // La ventana es la semana que se mira, la misma que pinta la tira de
    // arriba: así las siete casillas caen bajo los mismos días.
    final lunesVentana = lunesDeLaSemanaDe(DateTime.parse(hoyLeido.fecha));
    final diasVentana = List.generate(
      7,
      (i) =>
          DateTime(lunesVentana.year, lunesVentana.month, lunesVentana.day + i),
    );

    final fechasVentana = diasVentana
        .where((d) => fechas.contains(_iso(d)))
        .length;
    // En un semanal, la semana que ya llegó al objetivo pinta sus días
    // vacíos en verde tenue: "no pasa nada".
    final bool semanaCumplida = esSemanal && fechasVentana >= meta;

    return Semantics(
      label: l.a11yResumenHeatmap(fechasVentana),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: List.generate(7, (i) {
            final d = diasVentana[i];
            final bool lleno = fechas.contains(_iso(d));
            final bool esHoy = _iso(d) == hoyLeido.hoy;
            // Un día que todavía no ha llegado no puede pintarse como uno
            // fallado: lleva el mismo punto que el día de descanso.
            final bool esFuturo = d.isAfter(hoy) && !lleno;
            final bool esDescanso =
                esFuturo ||
                (conPlan && !lleno && !planificados.contains(d.weekday));

            final Widget celda;
            if (esDescanso) {
              celda = Container(
                decoration: celdaHeatmap(
                  id,
                  t,
                  color: Colors.transparent,
                  llena: false,
                  esHoy: esHoy,
                ),
                child: Center(
                  child: FractionallySizedBox(
                    widthFactor: 0.38,
                    heightFactor: 0.38,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: t.inactivo,
                      ),
                    ),
                  ),
                ),
              );
            } else {
              final Color color;
              if (lleno) {
                color = t.success;
              } else if (semanaCumplida) {
                color = t.success.withValues(alpha: 0.18);
              } else {
                color = Colors.transparent;
              }
              celda = Container(
                decoration: celdaHeatmap(
                  id,
                  t,
                  color: color,
                  llena: lleno,
                  esHoy: esHoy,
                  vacia: !lleno && !semanaCumplida,
                ),
              );
            }

            return Padding(
              padding: EdgeInsets.only(right: i < 6 ? AppSpacing.xs : 0),
              child: SizedBox(width: 16, height: 16, child: celda),
            );
          }),
        ),
      ),
    );
  }
}
