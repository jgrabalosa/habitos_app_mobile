import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show appFlavor, rootBundle;
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'l10n/app_localizations.dart';
import 'l10n/catalogos.dart';
import 'l10n/textos_habits.dart';
import 'entorno.dart';
import 'orientacion.dart';
import 'services/crashlytics_service.dart';
import 'services/medir_widget_nori.dart';
import 'services/widget_habits.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Vertical siempre, también para la pantalla de entorno incorrecto.
  await fijarOrientacionVertical();
  // Antes que nada: si el flavor y la URL del backend no van juntos, no se
  // arranca. Así la app de prueba no escribe en producción ni un AAB de Play
  // sale apuntando a staging.
  final motivoEntorno = errorDeEntorno(
    flavor: appFlavor,
    url: ApiServiceCore.baseUrl,
  );
  if (motivoEntorno != null) {
    runApp(PantallaEntornoIncorrecto(motivo: motivoEntorno));
    return;
  }
  // El core es compartido por varias apps; esta app fija su dominio antes
  // de que cualquier catálogo pueda hacer una petición.
  ApiServiceCore.appId = 'habitos';
  // El core habla en neutro («Norday»): el nombre, el lema del login y los
  // textos de actualización obligatoria y de borrado de cuenta los pone la app.
  registrarTextosHabits();
  // El widget de Nori lee lo que el core deja con home_widget: hay que
  // arrancarlo aquí, después de los textos (los escribe al arrancar).
  iniciarWidgetHabits();
  // Cada vez que la app vuelve a primer plano, si está por debajo de la
  // versión mínima que da el backend, se bloquea hasta actualizar. El
  // arranque lo comprueba el splash.
  VersionMinimaService.vigilarAlVolver();
  // Las siete familias van empaquetadas en `google_fonts/`, así que no hay
  // que salir a la red a por ellas. Con esto, un fichero que falte deja de
  // ser un fallo invisible —la fuente del sistema en su lugar— y pasa a
  // gritar en consola con el nombre exacto del que falta.
  GoogleFonts.config.allowRuntimeFetching = false;

  // La OFL obliga a distribuir la licencia con la fuente. Una por familia:
  // los nombres llevan sufijo porque los siete ficheros originales se llaman
  // igual y se pisarían al estar todos en la misma carpeta.
  LicenseRegistry.addLicense(() async* {
    for (final familia in const [
      'Caveat',
      'Chakra_Petch',
      'IBM_Plex_Sans',
      'Manrope',
      'Nunito',
      'Quicksand',
      'Space_Grotesk',
    ]) {
      final texto = await rootBundle.loadString(
        'google_fonts/OFL-$familia.txt',
      );
      yield LicenseEntryWithLineBreaks(['google_fonts'], texto);
    }
  });

  await Firebase.initializeApp();
  // Lo primero tras Firebase: si algo de lo de abajo revienta, ya hay red.
  await CrashlyticsService.inicializar();
  // El widget ya está iniciado (arriba) y Firebase listo: se mide si abre la
  // app y si está añadido. Sin esperar: no retrasa el primer frame.
  unawaited(MedirWidgetNori.alArrancar());
  // El motor pinta la pantalla de logros y las celebraciones, pero los logros
  // de hábitos son nuestros: hay que dárselos antes del primer frame.
  Catalogos.registrarEnElMotor();
  // Antes de runApp: si no, el primer frame se pinta en el idioma equivocado
  await IdiomaService.cargarAlArrancar();
  await SonidoService.cargarPreferencia();
  // Obligatorio: sin esto DateFormat lanza LocaleDataException para es/en/pt.
  // GlobalMaterialLocalizations no cubre los símbolos de fecha de intl.
  await initializeDateFormatting();
  // Si la sesión caduca con la app abierta, el core ya la ha borrado: aquí
  // sólo se lleva al login con el aviso, quitando todo lo que había debajo.
  ApiServiceCore.alCaducarSesion = () {
    // Si no, el cielo del usuario sigue puesto en el login.
    limpiarProgresoDia();
    nordayNavigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(
          destinoTrasLogin: destinoTrasLogin,
          sesionCaducada: true,
        ),
      ),
      (_) => false,
    );
  };
  runApp(const HabitosApp());
}

class HabitosApp extends StatelessWidget {
  const HabitosApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Dos notifiers anidados: el tema y el idioma cambian por su cuenta y
    // cualquiera de los dos debe repintar sin reiniciar la app.
    return ValueListenableBuilder<TokensContextuales>(
      valueListenable: temaEquipadoNotifier,
      builder: (context, tema, _) {
        return ValueListenableBuilder<Locale>(
          valueListenable: IdiomaService.localeNotifier,
          builder: (context, locale, _) {
            return MaterialApp(
              // El del paquete, no uno propio: el motor lo necesita para abrir
              // cosas que no cuelgan de ninguna pantalla (la celebración de un
              // logro puede dispararse desde cualquier sitio).
              navigatorKey: nordayNavigatorKey,
              // El nombre es de la app: el `appTitulo` del core dice «Norday».
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context)!.appNombre,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.deTema(tema),
              locale: locale,
              supportedLocales: IdiomaService.localesSoportados,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                NordayCoreLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              // La cinta «PRUEBA» por fuera del grano: tiene que verse en
              // cualquier identidad.
              builder: (context, child) => conCintaDeEntorno(
                appFlavor,
                envolverConGrano(context, child),
              ),
              home: const SplashScreen(),
            );
          },
        );
      },
    );
  }
}

/// El `builder` del MaterialApp: pone el grano de papel de Dulce encima de todo
/// lo que se pinte, pantallas, diálogos y hojas. No recibe toques ni se oye; en
/// las demás identidades no pinta nada. RepaintBoundary: son miles de motas y no
/// deben repintarse con cada animación de debajo. Sin const: tiene que
/// reconstruirse al cambiar de identidad (la clave cambia con ella).
Widget envolverConGrano(BuildContext context, Widget? child) => Stack(
  children: [
    child ?? const SizedBox.shrink(),
    Positioned.fill(
      child: RepaintBoundary(
        child: GranoPapel(
          key: ValueKey(identidadEquipadaNotifier.value.codigo),
        ),
      ),
    ),
  ],
);

/// Lo que el splash averigua antes de decidir a dónde ir.
class _Sesion {
  final String? token;
  final int? usuarioId;
  final bool? poseeIdentidad;

  /// Había sesión, pero el token ya había caducado: se va al login con el
  /// aviso.
  final bool caducada;

  /// La versión instalada está por debajo de la mínima: no se entra.
  final bool actualizar;

  /// Se ha entrado como invitado en este arranque (sin login). [esNuevo] es
  /// que la cuenta se acaba de crear.
  final bool invitado;
  final bool esNuevo;
  const _Sesion(
    this.token,
    this.usuarioId,
    this.poseeIdentidad, {
    this.caducada = false,
    this.actualizar = false,
    this.invitado = false,
    this.esNuevo = false,
  });
}

/// «Ya tengo cuenta» de la elección de identidad del invitado recién creado:
/// se olvida a ese invitado y se va al login.
Future<void> _yaTengoCuenta(BuildContext context) async {
  await ApiServiceCore.logout();
  limpiarProgresoDia();
  if (!context.mounted) return;
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => const LoginScreen(destinoTrasLogin: destinoTrasLogin),
    ),
    (_) => false,
  );
}

/// Marca de que este móvil ya arrancó una vez como invitado.
const claveInvitadoArranqueHecho = 'invitado_arranque_hecho';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  /// Entrar como invitado al arrancar. Seam para los tests: el real habla con
  /// el backend.
  @visibleForTesting
  static Future<({Usuario usuario, bool esNuevo, bool? posee})> Function()
  entrarComoInvitado = SesionInvitado.entrarComoInvitadoEnLaApp;

  /// Sin token y sin sesión caducada: ¿se entra como invitado? Sí si el móvil
  /// guarda un invitado (vuelve a su cuenta) o si es la primera vez. Primera
  /// vez es que no está la marca propia ni `resena_dias_uso`, que escribe Hoy
  /// el primer día de uso y sobrevive al cierre de sesión: quien ya usó la app
  /// y cerró sesión sigue yendo al login.
  Future<bool> _debeEntrarComoInvitado(SharedPreferences prefs) async {
    if (await ApiServiceCore.hayInvitadoGuardado()) return true;
    return !prefs.containsKey(claveInvitadoArranqueHecho) &&
        !prefs.containsKey('resena_dias_uso');
  }

  Future<_Sesion> _checkSession() async {
    // Lo primero: una versión por debajo de la mínima no pasa de aquí. Si el
    // backend no contesta, deja pasar.
    if (await VersionMinimaService.hayQueActualizar()) {
      return const _Sesion(null, null, null, actualizar: true);
    }
    // Antes que nada: con un token caducado, cualquier petición de aquí abajo
    // la rechazaría el backend mientras el splash aún decide a dónde ir.
    if (await ApiServiceCore.descartarSesionCaducada()) {
      return const _Sesion(null, null, null, caducada: true);
    }
    final token = await ApiServiceCore.getToken();
    final prefs = await SharedPreferences.getInstance();
    if (token == null) {
      if (!await _debeEntrarComoInvitado(prefs)) {
        return const _Sesion(null, null, null);
      }
      try {
        final r = await entrarComoInvitado();
        // Solo con la entrada buena: si falla, el siguiente arranque lo
        // vuelve a intentar.
        await prefs.setBool(claveInvitadoArranqueHecho, true);
        return _Sesion(
          'invitado',
          r.usuario.usuarioId,
          r.posee,
          invitado: true,
          esNuevo: r.esNuevo,
        );
      } catch (_) {
        // Sin red o 5xx: el login de siempre.
        return const _Sesion(null, null, null);
      }
    }
    // Con sesión guardada, el aspecto lo manda el backend: puede haber
    // equipado otro tema desde otro dispositivo. No se puede hacer antes del
    // splash porque hasta aquí no hay ni usuarioId ni token.
    final usuarioId = prefs.getInt('usuarioId');
    bool? posee;
    if (usuarioId != null) {
      posee = await Equipamiento.cargarDeUsuarioSiSePuede(usuarioId);
      // El login ya registra el aviso; esto cubre al que abre la app con la
      // sesión guardada.
      unawaited(NotificacionesService.registrarSiHayPermiso(usuarioId));
    }
    return _Sesion(token, usuarioId, posee);
  }

  @override
  Widget build(BuildContext context) {
    return SplashGenerico<_Sesion>(
      // Assets de esta app, no del paquete: el branding no se comparte.
      // Igual que la pantalla del sistema (`flutter_native_splash` en el
      // pubspec, T-145): Nori a 288 dp, como el de Android 12+ (que se ve en
      // un círculo de 192 dp), y la marca abajo a 200 x 80 dp y a 60 dp del
      // borde, como la pone Android 12+ (y `branding_bottom_padding` en 7-11).
      // Sin wordmark: el «Norday» ya va en la marca.
      rutaImagen: 'assets/branding/arranque_centro.png',
      colorFondo: const Color(0xFF0A1628),
      anchoImagen: 288,
      rutaMarca: 'assets/branding/arranque_marca.png',
      anchoMarca: 200,
      altoMarca: 80,
      margenInferiorMarca: 60,
      tarea: _checkSession,
      onListo: (context, sesion) {
        if (sesion.actualizar) {
          VersionMinimaService.bloquear();
          return;
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (ctx) => sesion.token != null
                ? destinoConIdentidad(
                    ctx,
                    sesion.esNuevo,
                    sesion.poseeIdentidad,
                    sesion.usuarioId ?? 0,
                    alTenerCuenta: sesion.invitado
                        ? () => unawaited(_yaTengoCuenta(ctx))
                        : null,
                  )
                : LoginScreen(
                    destinoTrasLogin: destinoTrasLogin,
                    sesionCaducada: sesion.caducada,
                  ),
          ),
        );
      },
    );
  }
}
