import 'dart:async';

import 'package:flutter/material.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import '../l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../widgets/identidad_ui.dart';
import '../services/anclas_recorrido.dart';
import '../services/crashlytics_service.dart';
import '../services/medir_widget_nori.dart';
import '../services/oferta_widget_nori.dart';
import '../services/pasos_pista.dart';
import '../services/pistas_nori.dart';
import '../services/postal_nori.dart';
import '../services/recorrido_onboarding.dart';
import '../widgets/presentacion_nori.dart';
import '../widgets/permiso_avisos.dart';
import '../widgets/regalo_gorro.dart';
import '../widgets/tarjeta_semana.dart';
import 'ideas_habito_screen.dart';
import '../services/habitos_refresh.dart';
import '../services/al_volver.dart';
import '../services/analytics_service.dart';
import 'como_funciona_screen.dart';
import 'dashboard_screen.dart';
import 'habitos_screen.dart';
import 'invitar_screen.dart';

/// Adónde va el motor cuando la sesión ya es buena.
///
/// `LoginScreen` y `PerfilScreen` viven en norday_flutter_core y no pueden
/// conocer `HomeShell` —el paquete no importa de la app—, así que se lo
/// decimos con esto. Es una función suelta y no un método para que valga como
/// constante donde hace falta.
Widget destinoTrasLogin(BuildContext context, bool mostrarOnboarding) =>
    HomeShell(mostrarOnboarding: mostrarOnboarding);

/// Igual que [destinoTrasLogin] pero intercalando la elección de identidad
/// cuando el usuario no tiene ninguna.
///
/// [poseeIdentidad] viene de `Equipamiento.cargarDeUsuarioSiSePuede`: `null`
/// significa que no se pudo averiguar, y entonces se deja pasar. Un corte de
/// red al arrancar no puede encerrar a nadie en una pantalla sin salida, y la
/// red de seguridad del backend ya cubre el caso persistente.
Widget destinoConIdentidad(
  BuildContext context,
  bool mostrarOnboarding,
  bool? poseeIdentidad,
  int usuarioId,
) {
  if (poseeIdentidad == false) {
    return EleccionIdentidadScreen(
      usuarioId: usuarioId,
      alElegir: () {
        // El core deja la elegida en identidadEquipadaNotifier justo antes de
        // llamar aquí. No se espera: medir no bloquea la navegación.
        unawaited(
          AnalyticsHabitos.identidadElegida(
            identidadEquipadaNotifier.value.codigo,
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeShell(mostrarOnboarding: mostrarOnboarding),
          ),
        );
      },
    );
  }
  return HomeShell(mostrarOnboarding: mostrarOnboarding);
}

class HomeShell extends StatefulWidget {
  final bool mostrarOnboarding;
  const HomeShell({super.key, this.mostrarOnboarding = false});

  /// La llamada al aviso de actualización del core. Seam para los tests: el
  /// real habla con Google Play.
  @visibleForTesting
  static Future<void> Function(BuildContext context) comprobarActualizacion =
      AvisoActualizacion.comprobar;

  /// La precarga del cuarto de Nori del core (T-241). Seam para los tests.
  @visibleForTesting
  static Future<void> Function(BuildContext context, int usuarioId)
  precargarElCuarto = (context, usuarioId) =>
      precargarCuarto(context, usuarioId: usuarioId);

  /// La pantalla de Nori nueva (la casa, la tarjeta del momento y las hojas, T-065). Apagado hasta la versión grande: sale todo junto. Para probarlo, cambiar false por true en una rama `wip-prueba-`; los tests lo encienden en `setUp`.
  @visibleForTesting
  static bool pantallaNoriZona = true;

  /// «¿Cómo nos conociste?» (D-132): la pregunta del core, una vez por
  /// móvil. Devuelve si la ha enseñado ahora. Sustituible en tests:
  /// `test/flutter_test_config.dart` la apaga para todos (taparía la app en
  /// cada test).
  @visibleForTesting
  static Future<bool> Function(BuildContext context) preguntarComoNosConociste =
      preguntarDelCore;

  /// La pregunta del core si aún no se hizo en este móvil; si ya se hizo,
  /// reintenta lo que no llegó al backend, sin esperar.
  static Future<bool> preguntarDelCore(BuildContext context) async {
    if (await ComoNosConociste.yaPreguntado()) {
      unawaited(ComoNosConociste.enviarPendiente());
      return false;
    }
    if (!context.mounted) return false;
    await ComoNosConociste.preguntarSiToca(context);
    return true;
  }

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  /// Para mover la constelación de sitio (detrás/delante) sin remontarla.
  final _claveConstelacion = GlobalKey();

  int _tabIndex = 0;

  /// Comer, Vestir o Decorar abierta en la pantalla de Nori (T-161).
  bool _hojaNoriAbierta = false;

  /// Con una hoja abierta en la pestaña de Nori, las pestañas se esconden. Con
  /// el recorrido en marcha no: sus anclas están en las pestañas.
  bool get _sinPestanas =>
      _hojaNoriAbierta && _tabIndex == 1 && !_recorrido.activo;
  int _usuarioId = 0;
  bool _loading = true;

  /// La precarga del cuarto de Nori sólo se pide una vez por vida del shell.
  bool _cuartoPrecargado = false;

  /// La cuenta es de invitado: el Menú ofrece guardarla y no cerrar sesión.
  bool _esInvitado = false;

  /// Deslizar y tocar la barra mueven el mismo PageView, asi que el indice
  /// activo tiene una sola fuente: lo que diga `onPageChanged`.
  final _pageController = PageController();

  /// El titulo del AppBar y la etiqueta de la pestaña son el mismo texto:
  /// se leen de aqui para que no puedan divergir.
  ///
  /// La pestaña de Nori dice el nombre que el usuario le ha puesto
  /// ([nombreMascota], del aviso del core) o, sin nombre o en blanco, «Nori».
  List<String> _titulos(AppLocalizations l, String? nombreMascota) => [
    l.navHoy,
    (nombreMascota == null || nombreMascota.trim().isEmpty)
        ? l.navMascota
        : nombreMascota.trim(),
    l.navHabitos,
  ];

  /// Etiquetas de la barra inferior: las tres pestañas más el menú, que no es
  /// una pestaña sino un panel. Va aparte de `_titulos` a propósito, porque
  /// `_titulos` nombra páginas del PageView y el menú no lo es.
  List<String> _etiquetasNav(AppLocalizations l, String? nombreMascota) => [
    ..._titulos(l, nombreMascota),
    l.navMenu,
  ];

  DateTime? _ultimaPulsacionAtras;

  final _recorrido = RecorridoOnboarding.instancia;

  /// El controlador ha cambiado de paso (o ha arrancado, o ha terminado). Sólo
  /// hace falta repintar: las anclas se enganchan mientras el recorrido está
  /// activo, y la pista de Hoy tiene que aparecer en cuanto empieza.
  void _alCambiarPaso() {
    if (!mounted) return;
    setState(() {});
    // La pista del primer hábito ha terminado: ahora toca el permiso de avisos.
    if (_permisoTrasAlta && !_recorrido.activo) {
      _permisoTrasAlta = false;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_ofrecerPermisoTrasAlta()),
      );
    }
  }

  /// True entre que arranca la pista del primer hábito y que termina: al
  /// terminar, sale la tarjeta del permiso de avisos.
  bool _permisoTrasAlta = false;

  Future<void> _ofrecerPermisoTrasAlta() async {
    if (!mounted) return;
    await PermisoAvisos.mostrarSiToca(
      context,
      usuarioId: _usuarioId,
      origen: OrigenPermisoAvisos.alta,
    );
  }

  /// La pista de Hoy tras guardar el primer hábito: tres pasos sin cambiar de
  /// pestaña (el círculo del hábito, la pestaña de Nori y el Menú), con
  /// puntitos y «Saltar» en todos. Son de explicación: el hueco no deja pasar
  /// los toques. Ver [pasosPista].
  void _iniciarPista({bool hayHabitos = true}) {
    if (!mounted) return;
    final l = AppLocalizations.of(context)!;
    _recorrido.iniciar(
      context,
      pasos: pasosPista(l, hayHabitos: hayHabitos),
      textoSaltar: l.recSaltar,
      textoContinuar: l.recSiguiente,
    );
  }

  void _irAPestana(int i) {
    _pageController.animateToPage(
      i,
      duration: AppMovimiento.medio,
      curve: AppMovimiento.curva,
    );
  }

  // Botón atrás Android: si no estás en "Hoy", vuelve ahí primero.
  // Si ya estás en "Hoy", hace falta pulsar dos veces seguidas para salir.
  Future<void> _manejarAtras() async {
    // Lo único que el velo del recorrido no bloquea por sí solo: el atrás no
    // pasa por el hit-test de la pantalla. La salida es el botón de saltar.
    if (_recorrido.activo) return;

    // H29: con una hoja de Nori abierta, el atrás lo atiende la hoja con su
    // propio PopScope (el de HojaNori, del core) y el shell no hace nada más.
    // El core avisa del cierre al acabar el fotograma, así que cuando llega
    // el atrás `_hojaNoriAbierta` aún es true.
    if (_hojaNoriAbierta) return;

    if (_tabIndex != 0) {
      _irAPestana(0);
      return;
    }

    final ahora = DateTime.now();
    final esSegundaPulsacion =
        _ultimaPulsacionAtras != null &&
        ahora.difference(_ultimaPulsacionAtras!) < const Duration(seconds: 2);

    if (esSegundaPulsacion) {
      SystemNavigator.pop();
      return;
    }

    _ultimaPulsacionAtras = ahora;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.shellPulsaAtras),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _recorrido.addListener(_alCambiarPaso);
    _cargarUsuario();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      alVolverAPrimerPlano(_usuarioId);
      MedirWidgetNori.comprobar();
    }
  }

  /// «Ver mis logros» de la celebración: abre Logros encima de lo que haya.
  void _abrirLogros() {
    nordayNavigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => LogrosScreen(usuarioId: _usuarioId)),
    );
  }

  @override
  void dispose() {
    if (CelebracionService.alVerLogros == _abrirLogros) {
      CelebracionService.alVerLogros = null;
    }
    WidgetsBinding.instance.removeObserver(this);
    _recorrido.removeListener(_alCambiarPaso);
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _cargarUsuario() async {
    final usuario = await ApiServiceCore.getUsuarioLocal();
    if (usuario == null || !mounted) return;
    final esInvitado = await ApiServiceCore.esInvitado();
    if (!mounted) return;
    setState(() {
      _usuarioId = usuario['usuarioId'] ?? 0;
      _esInvitado = esInvitado;
      _loading = false;
    });
    if (_usuarioId > 0) {
      unawaited(CrashlyticsService.identificarUsuario(_usuarioId));
      CelebracionService.alVerLogros = _abrirLogros;
    }

    // El cuarto de Nori se calienta mientras el usuario está en Hoy (H39). El
    // id sólo se sabe aquí, no en `initState`.
    if (HomeShell.pantallaNoriZona && _usuarioId > 0 && !_cuartoPrecargado) {
      _cuartoPrecargado = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(HomeShell.precargarElCuarto(context, _usuarioId));
      });
    }

    if (widget.mostrarOnboarding) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _empezarAltaNueva());
    } else {
      // Primero el regalo del gorro (decide él si toca: oferta vigente, sin el
      // gorro, sin recorrido activo); después, y nunca a la vez, el aviso de
      // versión nueva. En un alta nueva, ninguno de los dos.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_alEntrar()),
      );
    }
  }

  /// Lo que puede salir al entrar, de uno en uno: «¿Cómo nos conociste?» a
  /// quien aún no la contestó en este móvil (D-132: a todos, también a quien
  /// ya usaba la app), que esa apertura va sola; si no, la tarjeta del gorro;
  /// si no ha salido, la del permiso de avisos (como mucho una tarjeta por
  /// apertura); y, cuando se cierra (o si no sale ninguna), el aviso de versión
  /// nueva.
  Future<void> _alEntrar() async {
    if (!mounted) return;
    if (!_recorrido.activo &&
        await HomeShell.preguntarComoNosConociste(context)) {
      _avisarDeActualizacion();
      return;
    }
    if (!mounted) return;
    final salioGorro = await RegaloGorro.mostrarSiToca(
      context,
      usuarioId: _usuarioId,
      altaNueva: widget.mostrarOnboarding,
    );
    var salioPermiso = false;
    if (!salioGorro && mounted && !_recorrido.activo) {
      salioPermiso = await PermisoAvisos.mostrarSiToca(
        context,
        usuarioId: _usuarioId,
        origen: OrigenPermisoAvisos.apertura,
      );
    }
    // «Así fue tu semana» (T-056): solo si no ha salido ninguna de las dos.
    // Si no sale por eso, no se marca y se intenta en la siguiente apertura.
    if (!salioGorro && !salioPermiso && mounted && !_recorrido.activo) {
      await TarjetaSemana.mostrarSiToca(context, usuarioId: _usuarioId);
    }
    _avisarDeActualizacion();
  }

  /// Avisa de que hay versión nueva en Play (el core limita a una vez al día).
  /// Nunca en un alta nueva ni con el recorrido guiado abierto, y sin esperar:
  /// no retrasa Hoy.
  void _avisarDeActualizacion() {
    if (!mounted || widget.mostrarOnboarding || _recorrido.activo) return;
    unawaited(HomeShell.comprobarActualizacion(context));
  }

  /// El alta nueva: la bienvenida, «¿Cómo nos conociste?» (D-132, una vez por
  /// móvil), el formulario real del primer hábito y, si se guarda, una pista
  /// sobre su círculo en Hoy. Si se vuelve sin guardar, Hoy queda vacío y sin
  /// pista.
  Future<void> _empezarAltaNueva() async {
    if (!mounted) return;
    await PresentacionNori.mostrar(context, usuarioId: _usuarioId);
    if (!mounted) return;
    await HomeShell.preguntarComoNosConociste(context);
    if (!mounted) return;
    final guardado = await abrirAltaHabito(
      context,
      usuarioId: _usuarioId,
      esPrimerHabito: true,
    );
    if (guardado != true || !mounted) return;
    notificarHabitosCambiados();
    _irAPestana(0);
    _iniciarPista();
    if (_recorrido.activo) {
      _permisoTrasAlta = true;
    } else {
      unawaited(_ofrecerPermisoTrasAlta());
    }
  }

  Future<void> _logout() async {
    await ApiServiceCore.logout();
    // Si no, el cielo del usuario anterior sigue puesto mientras carga el
    // siguiente.
    limpiarProgresoDia();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const BienvenidaScreen(
            destinoTrasLogin: destinoTrasLogin,
            destinoTrasInvitado: destinoConIdentidad,
          ),
        ),
      );
    }
  }

  /// «Ver otra vez la pista» de «Cómo funciona»: Hoy y la pista. Sin hábitos,
  /// el primer paso señala la pestaña Hábitos.
  void _verOtraVezLaPista(bool hayHabitos) {
    if (!mounted) return;
    _irAPestana(0);
    _iniciarPista(hayHabitos: hayHabitos);
  }

  /// Con la pantalla de Nori nueva, cómo volver a su pestaña desde una tienda:
  /// a la raíz y a la pestaña de Nori. Apagado, `null`. Con él, la tienda del
  /// Menú (T-069b) y la de la pausa (T-147) son el escaparate.
  VoidCallback? get _alIrANori => HomeShell.pantallaNoriZona
      ? () {
          Navigator.of(context).popUntil((ruta) => ruta.isFirst);
          _irAPestana(1);
        }
      : null;

  /// La barra de abajo, para medir su alto real al abrir el Menú.
  final _claveBarra = GlobalKey();

  void _abrirMenu() => mostrarMenuShell(
    context,
    altoBarra: (_claveBarra.currentContext?.findRenderObject() as RenderBox?)
        ?.size
        .height,
    usuarioId: _usuarioId,
    alCerrarSesion: _logout,
    alVerPista: _verOtraVezLaPista,
    // Con la pantalla de Nori nueva, la tienda del Menú es el escaparate, y
    // «Probar» vuelve a la pestaña de Nori (T-069b). Apagado, la de hoy.
    alIrANori: _alIrANori,
    esInvitado: _esInvitado,
    alGuardarCuenta: _alGuardarCuenta,
  );

  /// Tras «Guarda a Nori» del Menú: si se guardó, ya no es invitado.
  Future<void> _alGuardarCuenta(ResultadoGuardaANori? resultado) async {
    if (resultado != ResultadoGuardaANori.guardada) return;
    final esInvitado = await ApiServiceCore.esInvitado();
    if (!mounted) return;
    setState(() => _esInvitado = esInvitado);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final t = tokens(context);
    final l = AppLocalizations.of(context)!;
    const indiceMenu = 3;

    // Colección ya no es pestaña: se abre desde el icono del AppBar, con su
    // propia cabecera. Aquí solo viven las tres que se deslizan.
    final tabs = [
      DashboardScreen(activa: _tabIndex == 0, alIrANori: _alIrANori),
      // `activa` es lo que hace que la mascota se recargue al volver a su
      // pestaña: el PageView la mantiene viva y su initState no se repite.
      MascotaScreen(
        usuarioId: _usuarioId,
        embebida: true,
        activa: _tabIndex == 1,
        disenoZona: HomeShell.pantallaNoriZona,
        alCambiarHojaAbierta: (abierta) {
          if (!mounted) return;
          setState(() => _hojaNoriAbierta = abierta);
        },
        alCompartir: (datos) => PostalNori.compartir(context, datos),
        // Las dos pistas del cuarto: la misma regla que las de Hoy.
        intentarPista: (id) => PistasNori.intentar(id, usuarioId: _usuarioId),
        cerrarPista: PistasNori.cerrar,
        // Los textos los pone la app: el core no puede nombrar hábitos.
        ayudaAnimo: AyudaCampo(
          texto: l.mascotaAyudaAnimo,
          etiquetaSemantica: l.mascotaAyudaAnimoEtiqueta,
          superindice: true,
          id: 'animo',
          alSaberMas: () =>
              abrirComoFunciona(context, ApartadoComoFunciona.nori),
        ),
        ayudaXp: AyudaCampo(
          texto: l.mascotaAyudaXp,
          etiquetaSemantica: l.mascotaAyudaXpEtiqueta,
          superindice: true,
          id: 'xp',
          alSaberMas: () =>
              abrirComoFunciona(context, ApartadoComoFunciona.nori),
        ),
      ),
      HabitosScreen(usuarioId: _usuarioId, alIrANori: _alIrANori),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _manejarAtras();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        // Sin pestañas (una hoja de Nori abierta, T-161), lo de abajo es solo
        // el hueco de la barra del sistema: el cuarto y la hoja se pintan por
        // detrás y reciben ese margen, así el pie de la hoja queda encima de
        // los botones de Android (H26).
        extendBody: _sinPestanas,
        // Sin barra superior. La tenía para el avatar y el nombre, que se
        // fueron con los avatares, y para dos iconos que el menú ya lleva.
        // Quitarla sube el contenido unos 56 px, que es lo que necesitaba la
        // pantalla Hoy. El menú vive ahora en la barra inferior.
        body: ValueListenableBuilder<bool>(
          valueListenable: diaCerradoNotifier,
          builder: (context, diaCerrado, _) {
            // La constelación (T-193b): con el día ABIERTO va DETRÁS del
            // contenido, justo sobre el fondo: delante, la estrella fugaz y la
            // línea cruzaban el texto (en Profundidad las filas no tienen
            // caja). Con el día CERRADO va DELANTE de todo: el cierre la
            // necesita por encima de su velo, y su realce oscurece lo de
            // debajo. Se pinta con luz aditiva y lleva IgnorePointer dentro.
            // La `GlobalKey` la mueve con su estado al cambiar de sitio: sin
            // ella se volvería a montar y las estrellas en vuelo se perderían.
            final constelacion = Positioned.fill(
              key: const ValueKey('constelacion'),
              child: CapaProgresoIdentidad(
                key: _claveConstelacion,
                enHoy: _tabIndex == 0,
              ),
            );
            return Stack(
              // Un hijo no posicionado de Stack recibe constraints holgadas,
              // no las ajustadas que daba body: directamente: sin esto el
              // contenido se encogería a su tamaño mínimo.
              fit: StackFit.expand,
              children: [
                const Positioned.fill(
                  key: ValueKey('fondo'),
                  child: FondoIdentidad(),
                ),
                if (_tabIndex != 1 && !diaCerrado) constelacion,
                // En Mascota no hay tarjetas que tapar, y detrás es donde se
                // ve bien detrás de Nori.
                if (_tabIndex == 1 && !HomeShell.pantallaNoriZona)
                  const Positioned.fill(
                    key: ValueKey('constelacion'),
                    child: CapaProgresoIdentidad(),
                  ),
                // La franja del cuarto (T-198): el SafeArea de abajo aparta la
                // barra de estado y dejaría ver el cielo del fondo sobre el
                // techo crema. Se pinta del techo, con iconos oscuros. Sólo en
                // la pestaña de Nori con el cuarto; en las demás, nada.
                if (_tabIndex == 1 && HomeShell.pantallaNoriZona)
                  Positioned(
                    key: const ValueKey('franja_cuarto'),
                    top: 0,
                    left: 0,
                    right: 0,
                    height: MediaQuery.paddingOf(context).top,
                    child: const AnnotatedRegion<SystemUiOverlayStyle>(
                      value: SystemUiOverlayStyle.dark,
                      child: ColoredBox(color: PaletaCuarto.techo),
                    ),
                  ),
                // Sin AppBar, este SafeArea sólo aparta la barra de estado del
                // sistema. Es lo único que separa el contenido del borde de
                // arriba, así que no se puede quitar.
                SafeArea(
                  key: const ValueKey('paginas'),
                  // Sin pestañas, la hoja de Nori llega hasta abajo y aparta ella
                  // su pie de la barra del sistema (H26).
                  bottom: !_sinPestanas,
                  child: OcultoAlLectorDuranteCierre(
                    child: PageView(
                      controller: _pageController,
                      // Con una hoja abierta, deslizar de lado mueve la bandeja
                      // de la hoja, no cambia de pestaña.
                      physics: _sinPestanas
                          ? const NeverScrollableScrollPhysics()
                          : null,
                      onPageChanged: (i) {
                        setState(() => _tabIndex = i);
                      },
                      // Cada pestaña se mantiene viva al salir de pantalla, como
                      // hacía el IndexedStack: deslizar no debe recargar lo que
                      // ya estaba cargado.
                      children: [
                        for (final tab in tabs) _MantenerVivo(child: tab),
                      ],
                    ),
                  ),
                ),
                // El cierre del día va ENTRE las páginas y la constelación (con
                // el día cerrado): su velo oscurece el contenido y las estrellas
                // brillan por encima. Sin cierre en curso no pinta nada ni roba
                // toques.
                const Positioned.fill(
                  key: ValueKey('cierre'),
                  child: CapaCierreDelDia(),
                ),
                if (_tabIndex != 1 && diaCerrado) constelacion,
              ],
            );
          },
        ),
        // Lo único de la app que se ve en todo momento: la forma del indicador
        // y el color de lo activo salen de la identidad equipada.
        // La barra va fuera del Stack: el velo del cierre del día la cubre
        // con su propia pieza, que además impide cambiar de pestaña a media
        // ceremonia. Y OcultoAlLectorDuranteCierre la esconde al lector de
        // pantalla mientras tanto, como a las páginas.
        bottomNavigationBar: _barraEscondible(
          sinPestanas: _sinPestanas,
          barra: Stack(
            key: _claveBarra,
            children: [
              OcultoAlLectorDuranteCierre(
                child: NavigationBarTheme(
                  data: barraNavegacionIdentidad(
                    identidad(context),
                    t,
                    Theme.of(context).textTheme.labelMedium,
                  ),
                  // Se repinta sola cuando cambia el nombre de Nori.
                  child: ValueListenableBuilder<String?>(
                    valueListenable: nombreMascotaNotifier,
                    builder: (context, nombreMascota, _) {
                      final etiquetas = _etiquetasNav(l, nombreMascota);
                      return NavigationBar(
                        // `selectedIndex` sigue valiendo 0, 1 o 2: el menú es el cuarto
                        // destino pero nunca queda seleccionado, porque no es una página.
                        // Al volver de la hoja, la pestaña marcada es la que ya estaba.
                        selectedIndex: _tabIndex,
                        onDestinationSelected: (i) {
                          if (i == indiceMenu) {
                            _abrirMenu();
                            return;
                          }
                          _irAPestana(i);
                        },
                        destinations: [
                          NavigationDestination(
                            icon: const Icon(LucideIcons.house),
                            selectedIcon: iconoPestanaActiva(
                              identidad(context),
                              t,
                              LucideIcons.house,
                            ),
                            label: etiquetas[0],
                          ),
                          KeyedSubtree(
                            key: _recorrido.activo
                                ? AnclasRecorrido.pestanaNori
                                : null,
                            child: NavigationDestination(
                              icon: const Icon(LucideIcons.pawPrint),
                              selectedIcon: iconoPestanaActiva(
                                identidad(context),
                                t,
                                LucideIcons.pawPrint,
                              ),
                              label: etiquetas[1],
                            ),
                          ),
                          KeyedSubtree(
                            key: _recorrido.activo
                                ? AnclasRecorrido.pestanaHabitos
                                : null,
                            child: NavigationDestination(
                              icon: const Icon(LucideIcons.listChecks),
                              selectedIcon: iconoPestanaActiva(
                                identidad(context),
                                t,
                                LucideIcons.listChecks,
                              ),
                              label: etiquetas[2],
                            ),
                          ),
                          KeyedSubtree(
                            key: _recorrido.activo
                                ? AnclasRecorrido.menu
                                : null,
                            child: NavigationDestination(
                              icon: const Icon(LucideIcons.menu),
                              label: etiquetas[3],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const Positioned.fill(child: VeloBarraCierreDelDia()),
            ],
          ),
        ),
      ),
    );
  }

  /// Esconde la barra hacia abajo (`AppMovimiento.corto`; sin animación con «reducir
  /// movimiento»). Escondida no ocupa alto, no está en el árbol y el lector de
  /// pantalla no la lee.
  Widget _barraEscondible({required bool sinPestanas, required Widget barra}) {
    // Escondida, la barra no se queda en 0: deja el hueco de la barra del
    // sistema. Con un 0, el Scaffold le quita ese margen a la pantalla (cree
    // que la barra lo cubre) y la hoja de Nori se metía debajo de los botones
    // de Android (H26). El hueco es transparente: con `extendBody` el cuarto
    // y la hoja se pintan detrás.
    final sistema = MediaQuery.paddingOf(context).bottom;
    final oculta = SizedBox(width: double.infinity, height: sistema);
    if (MediaQuery.disableAnimationsOf(context)) {
      return sinPestanas ? oculta : barra;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: sinPestanas ? 0 : 1),
      duration: AppMovimiento.corto,
      curve: AppMovimiento.curva,
      builder: (context, visible, _) {
        if (visible == 0) return oculta;
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: sistema),
          child: ExcludeSemantics(
            excluding: sinPestanas,
            child: IgnorePointer(
              ignoring: sinPestanas,
              child: ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: visible,
                  child: barra,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Mantiene vivo a su hijo cuando el PageView lo saca de pantalla. Genérico:
/// no sabe qué envuelve.
class _MantenerVivo extends StatefulWidget {
  final Widget child;
  const _MantenerVivo({required this.child});

  @override
  State<_MantenerVivo> createState() => _MantenerVivoState();
}

class _MantenerVivoState extends State<_MantenerVivo>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// El menú, que antes colgaba del AppBar. Se ancla abajo a la derecha,
/// encima del botón que lo abre: el menú sale donde ha ido el dedo. Mide
/// lo que mide su entrada más larga, no el ancho de la pantalla. No
/// repite las tres pestañas: están en la misma barra, a dos dedos.
///
/// Es una función suelta, y no un método de `HomeShell`, para poder probar
/// sus entradas sin montar las tres pestañas. [context] es el de
/// `HomeShell`: las pantallas se empujan desde ahí, no desde el panel, que
/// ya está cerrado.
void mostrarMenuShell(
  BuildContext context, {
  required int usuarioId,
  required VoidCallback alCerrarSesion,
  ValueChanged<bool>? alVerPista,

  /// Cómo volver a la pantalla de Nori desde la tienda (T-069b). Con esto, la
  /// tienda del Menú es el escaparate; sin esto, la de hoy.
  VoidCallback? alIrANori,
  bool esInvitado = false,
  void Function(ResultadoGuardaANori? resultado)? alGuardarCuenta,

  /// Alto real de la barra de abajo (con el margen del sistema); el panel se
  /// apoya encima. Sin él, el de una NavigationBar estándar.
  double? altoBarra,
}) {
  final l = AppLocalizations.of(context)!;
  final t = tokens(context);
  final id = identidad(context);

  void abrir(WidgetBuilder pantalla) {
    Navigator.push(context, MaterialPageRoute(builder: pantalla));
  }

  showDialog<void>(
    context: context,
    // Sin SafeArea: el alto de la barra ya incluye el margen del sistema y el
    // panel cuenta desde el borde de la pantalla.
    useSafeArea: false,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (hoja) {
      Widget entrada(
        IconData icono,
        String texto,
        VoidCallback alPulsar, {
        bool acento = false,
      }) {
        return InkWell(
          onTap: () {
            // Se cierra ANTES de navegar: si no, la ruta nueva se empuja
            // debajo del panel y queda tapada.
            Navigator.pop(hoja);
            alPulsar();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Icon(
                    icono,
                    size: 18,
                    color: acento ? t.primaryTrazo : t.points,
                  ),
                  const SizedBox(width: AppSpacing.ms),
                  Flexible(
                    child: Text(
                      texto,
                      softWrap: true,
                      style: Theme.of(hoja).textTheme.bodyMedium?.copyWith(
                        color: acento ? t.successText : t.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      // Separa lo que uno abre por gusto de lo que uno abre por necesidad: un
      // filo corto en el color de las monedas que se desvanece por los lados
      // (H37, como antes de T-188 y algo más visible).
      final filo = Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Center(
          child: Container(
            height: 1,
            width: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  t.points.withValues(alpha: 0.0),
                  t.points.withValues(alpha: 0.6),
                  t.points.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
      );

      // El alto de la NavigationBar de Material 3 es la caída para quien
      // llama sin barra (los tests).
      final alto = altoBarra ?? MediaQuery.paddingOf(context).bottom + 80;

      return Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          // Justo encima de la barra de navegación, separado del borde.
          padding: EdgeInsets.only(
            right: AppSpacing.sm,
            bottom: alto + AppSpacing.sm,
            left: AppSpacing.sm,
          ),
          // Nunca más ancho que la pantalla menos los 8 de margen de cada
          // lado: con letra grande una entrada larga parte en dos líneas.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width - 2 * AppSpacing.sm,
            ),
            child: SuperficieIdentidad(
              key: const ValueKey('menu_panel'),
              protagonista: true,
              relleno: EdgeInsets.zero,
              child: ClipPath(
                clipper: ShapeBorderClipper(
                  shape: formaIdentidad(id, radio: id.radioHero),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: IntrinsicWidth(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Solo el invitado: arriba del todo, lo que más le importa.
                        if (esInvitado) ...[
                          entrada(
                            LucideIcons.cloudUpload,
                            l.menuGuardaANori,
                            () async {
                              final resultado = await GuardaANori.mostrar(
                                context,
                                origen: 'menu',
                                destinoTrasLogin: destinoTrasLogin,
                              );
                              alGuardarCuenta?.call(resultado);
                            },
                            acento: true,
                          ),
                          filo,
                        ],
                        // Apariencia es donde se cambia la identidad (T-070b); Colección se retiró (T-260).
                        entrada(
                          LucideIcons.palette,
                          NordayCoreLocalizations.of(context)!.aparienciaTitulo,
                          () => abrir(
                            (_) => AparienciaScreen(
                              usuarioId: usuarioId,
                              alIrANori: alIrANori,
                            ),
                          ),
                        ),
                        entrada(
                          LucideIcons.store,
                          // El título sale del paquete, que es de quien es la
                          // pantalla: aquí no se duplica la clave.
                          NordayCoreLocalizations.of(context)!.tiendaTitulo,
                          // Hasta ahora a la tienda sólo se llegaba desde el botón
                          // de la pantalla de mascota, que no es donde nadie la
                          // busca.
                          () => abrir(
                            (_) => TiendaScreen(
                              usuarioId: usuarioId,
                              escaparate: alIrANori != null,
                              alIrANori: alIrANori,
                            ),
                          ),
                        ),
                        entrada(
                          LucideIcons.medal,
                          l.logrosTitulo,
                          () =>
                              abrir((_) => LogrosScreen(usuarioId: usuarioId)),
                        ),
                        filo,
                        // Siempre: la pide quien la abre. Va antes de «Invitar».
                        entrada(
                          LucideIcons.smartphone,
                          l.menuWidgetNori,
                          () => OfertaWidgetNori.desdeMenu(context),
                        ),
                        entrada(
                          LucideIcons.gift,
                          l.invitarMenu,
                          () =>
                              abrir((_) => InvitarScreen(usuarioId: usuarioId)),
                        ),
                        entrada(
                          LucideIcons.userRound,
                          l.perfilTitulo,
                          () => abrir(
                            (_) => PerfilScreen(
                              usuarioId: usuarioId,
                              destinoTrasLogin: destinoTrasLogin,
                              // Los avisos de la app (la vuelta y el momento débil)
                              // son de Habits: solo esta app enseña su interruptor.
                              mostrarAvisosApp: true,
                            ),
                          ),
                        ),
                        entrada(
                          LucideIcons.circleQuestionMark,
                          l.comoFuncionaTitulo,
                          () => abrir(
                            (_) => ComoFuncionaScreen(
                              usuarioId: usuarioId,
                              alVerPista: alVerPista,
                            ),
                          ),
                        ),
                        // Para un invitado salir es perder la cuenta: eso lo hace
                        // «Borrar mis datos» del Perfil, con su aviso.
                        if (!esInvitado)
                          entrada(
                            LucideIcons.logOut,
                            l.shellCerrarSesion,
                            () async {
                              if (await confirmarCerrarSesion(context) &&
                                  context.mounted) {
                                alCerrarSesion();
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Pregunta antes de cerrar sesión. `true` solo si se confirmó: atrás o tocar
/// fuera es `false`. La forma del diálogo la pone el `dialogTheme` de la
/// identidad.
Future<bool> confirmarCerrarSesion(BuildContext context) async {
  final l = AppLocalizations.of(context)!;
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: Text(l.shellCerrarSesionTitulo),
      content: Text(l.shellCerrarSesionCuerpo),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogo, false),
          child: Text(l.cancelar),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogo, true),
          child: Text(l.shellCerrarSesion),
        ),
      ],
    ),
  );
  return confirmado ?? false;
}
