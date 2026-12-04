import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../espacios/ui/espacios_screen.dart';
import '../../inicio/ui/inicio_screen.dart';
import '../../perfil/ui/perfil_screen.dart';
import '../../reservas/ui/mis_reservas_screen.dart';
import '../../reservas/ui/nueva_reserva_screen.dart';
import '../../espacios/ui/espacio_detalle_screen.dart';
import '../../acceso/ui/login_screen.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../../domain/models/espacio.dart';
import '../aplicacion_scope.dart';
import '../destinos_app.dart';
import '../theme/app_bordes.dart';
import '../theme/app_colores.dart';
import '../theme/app_espaciado.dart';
import 'proteccion_formulario.dart';

enum SeccionPrincipal { inicio, espacios, reservas, perfil }

/// Abre una sección principal y retira detalles o formularios anteriores.
Future<void> abrirSeccionPrincipal(
  BuildContext context,
  SeccionPrincipal seccion,
) async {
  if (!await confirmarSalidaFormulario(context) || !context.mounted) return;
  final sesion = AplicacionScope.of(context).sesion;
  final ruta = switch (seccion) {
    SeccionPrincipal.inicio => DestinosApp.inicio,
    SeccionPrincipal.espacios => DestinosApp.espacios,
    SeccionPrincipal.reservas => DestinosApp.reservas,
    SeccionPrincipal.perfil => DestinosApp.perfil,
  };
  final router = GoRouter.maybeOf(context);
  if (router != null) {
    final navegacion = NavegacionAplicacion.maybeOf(context);
    if ((seccion == SeccionPrincipal.reservas ||
            seccion == SeccionPrincipal.perfil) &&
        !sesion.iniciada) {
      await abrirAcceso(context, destinoPendiente: ruta);
      return;
    }
    if (navegacion != null) {
      final segmentos = GoRouterState.of(context).uri.pathSegments;
      if (segmentos.length >= 3 &&
          segmentos[0] == 'espacios' &&
          segmentos[2] == 'reservar') {
        // El descarte retira el formulario, conservando el detalle de la rama.
        router.go(DestinosApp.detalleEspacio(segmentos[1]));
        await WidgetsBinding.instance.endOfFrame;
      }
      final indice = switch (seccion) {
        SeccionPrincipal.inicio => 0,
        SeccionPrincipal.espacios => 1,
        SeccionPrincipal.reservas => 2,
        SeccionPrincipal.perfil => 3,
      };
      navegacion.shell.goBranch(
        indice,
        initialLocation: indice == navegacion.shell.currentIndex,
      );
    } else {
      router.go(ruta);
    }
    return;
  }
  if ((seccion == SeccionPrincipal.reservas ||
          seccion == SeccionPrincipal.perfil) &&
      !sesion.iniciada) {
    sesion.solicitarDestino(ruta);
    _sustituir(context, const LoginScreen(), '/acceso');
    return;
  }
  final destino = switch (seccion) {
    SeccionPrincipal.inicio => const InicioScreen(),
    SeccionPrincipal.espacios => const EspaciosScreen(),
    SeccionPrincipal.reservas => const MisReservasScreen(),
    SeccionPrincipal.perfil => const PerfilScreen(),
  };
  _sustituir(context, destino, ruta);
}

void _sustituir(BuildContext context, Widget destino, String ruta) {
  Navigator.of(context).pushAndRemoveUntil<void>(
    PageRouteBuilder<void>(
      settings: RouteSettings(name: ruta),
      pageBuilder: (context, animation, secondaryAnimation) => destino,
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 160),
      reverseTransitionDuration: Duration.zero,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
    (route) => false,
  );
}

Future<void> explorarEspacios(
  BuildContext context, {
  bool? tieneCambios,
}) async {
  if (!await confirmarSalidaFormulario(context, tieneCambios: tieneCambios) ||
      !context.mounted) {
    return;
  }
  final router = GoRouter.maybeOf(context);
  if (router != null) {
    router.go(DestinosApp.espacios);
    return;
  }
  _sustituir(context, const EspaciosScreen(), '/espacios');
}

/// El mismo detalle se abre desde Inicio y desde el catálogo.
void abrirDetalleEspacio(
  BuildContext context,
  Espacio espacio, {
  FranjaDisponibilidad? turnoInicial,
}) {
  final ruta = DestinosApp.detalleEspacio(espacio.id);
  final router = GoRouter.maybeOf(context);
  if (router != null) {
    // El detalle pertenece a Explorar, también si se llega desde un carrusel.
    // Su pila queda formada por el catálogo y la pista, sin mezclar ramas.
    router.go(ruta, extra: turnoInicial);
    return;
  }
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      settings: RouteSettings(name: ruta),
      builder: (_) =>
          EspacioDetalleScreen(espacio: espacio, turnoInicial: turnoInicial),
    ),
  );
}

Future<void> abrirAcceso(
  BuildContext context, {
  String? destinoPendiente,
  FranjaDisponibilidad? turnoInicial,
}) async {
  if (!await confirmarSalidaFormulario(context) || !context.mounted) return;
  final sesion = AplicacionScope.of(context).sesion;
  if (destinoPendiente != null) {
    sesion.solicitarDestino(destinoPendiente, turno: turnoInicial);
  }
  final router = GoRouter.maybeOf(context);
  if (router != null) {
    router.go(
      Uri(
        path: DestinosApp.acceso,
        queryParameters: destinoPendiente == null
            ? null
            : {'from': destinoPendiente},
      ).toString(),
    );
    return;
  }
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/acceso'),
      builder: (_) => const LoginScreen(),
    ),
  );
}

/// Conserva el espacio solicitado mientras se completa el acceso o el registro.
Future<void> abrirReserva(
  BuildContext context,
  String espacioId, {
  FranjaDisponibilidad? turnoInicial,
}) async {
  final dependencias = AplicacionScope.of(context);
  if (!dependencias.sesion.iniciada) {
    await abrirAcceso(
      context,
      destinoPendiente: '/espacios/$espacioId/reservar',
      turnoInicial: turnoInicial,
    );
    return;
  }
  if (!await confirmarSalidaFormulario(context) || !context.mounted) return;
  final router = GoRouter.maybeOf(context);
  if (router != null) {
    router.push(DestinosApp.reservar(espacioId), extra: turnoInicial);
    return;
  }
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      settings: RouteSettings(name: '/espacios/$espacioId/reservar'),
      builder: (_) =>
          NuevaReservaScreen(espacioId: espacioId, turnoInicial: turnoInicial),
    ),
  );
}

void completarAcceso(BuildContext context) {
  final dependencias = AplicacionScope.of(context);
  final sesion = dependencias.sesion;
  if (!sesion.iniciada) return;
  final router = GoRouter.maybeOf(context);
  final ruta =
      sesion.destinoPendiente ??
      (router == null
          ? DestinosApp.inicio
          : DestinosApp.destinoTrasAcceso(
              GoRouterState.of(context).uri.queryParameters['from'],
            ));
  final turno = sesion.turnoPendiente;
  sesion.limpiarDestino();
  if (router != null) {
    router.go(ruta, extra: turno);
    return;
  }
  final partes = Uri.tryParse(ruta)?.pathSegments ?? <String>[];
  if (partes.length == 3 &&
      partes[0] == 'espacios' &&
      partes[2] == 'reservar') {
    final espacio = dependencias.espacios.buscar(partes[1]);
    if (espacio != null) {
      // El regreso desde el acceso recupera también el detalle bajo el formulario.
      _sustituir(
        context,
        EspacioDetalleScreen(espacio: espacio, turnoInicial: turno),
        '/espacios/${espacio.id}',
      );
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          settings: RouteSettings(name: ruta),
          builder: (_) =>
              NuevaReservaScreen(espacioId: espacio.id, turnoInicial: turno),
        ),
      );
    } else {
      _sustituir(context, NuevaReservaScreen(espacioId: partes[1]), ruta);
    }
  } else if (ruta == '/reservas') {
    _sustituir(context, const MisReservasScreen(), ruta);
  } else if (ruta == '/perfil') {
    _sustituir(context, const PerfilScreen(), ruta);
  } else if (partes.length == 2 && partes[0] == 'espacios') {
    _sustituir(
      context,
      EspacioDetalleScreen(espacio: dependencias.espacios.buscar(partes[1])),
      ruta,
    );
  } else if (ruta == DestinosApp.espacios) {
    _sustituir(context, const EspaciosScreen(), '/espacios');
  } else {
    _sustituir(context, const InicioScreen(), DestinosApp.inicio);
  }
}

/// Acceso al perfil compartido por las cabeceras de la sesión.
class AccesoPerfil extends StatelessWidget {
  const AccesoPerfil({super.key, this.seccionActual});

  final SeccionPrincipal? seccionActual;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final seleccionado = seccionActual == SeccionPrincipal.perfil;
    final oscuro = colores.brightness == Brightness.dark;
    final primerPlano = seleccionado
        ? AppColores.accesoTinta
        : Theme.of(context).appBarTheme.foregroundColor ?? colores.onSurface;
    return Semantics(
      selected: seleccionado,
      child: TextButton.icon(
        key: const Key('abrir-perfil'),
        onPressed: () {
          if (!seleccionado) {
            abrirSeccionPrincipal(context, SeccionPrincipal.perfil);
          }
        },
        style: TextButton.styleFrom(
          foregroundColor: primerPlano,
          backgroundColor: seleccionado
              ? AppColores.acento
              : oscuro
              ? primerPlano.withValues(alpha: 0.06)
              : AppColores.verdeSuave,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBordes.redondo),
            side: BorderSide(color: primerPlano.withValues(alpha: 0.22)),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppEspaciado.sm,
            vertical: AppEspaciado.xs,
          ),
          minimumSize: const Size(48, 44),
        ),
        icon: Icon(
          seleccionado ? Icons.person : Icons.person_outline,
          size: 20,
        ),
        label: const Text('Perfil', maxLines: 1),
      ),
    );
  }
}

/// Barra inferior fija; Scaffold reserva su espacio fuera del contenido.
class NavegacionPrincipal extends StatelessWidget {
  const NavegacionPrincipal({super.key, this.seccionActual});

  final SeccionPrincipal? seccionActual;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final oscuro = colores.brightness == Brightness.dark;
    return Container(
      key: const Key('barra-inferior'),
      decoration: BoxDecoration(
        color: oscuro ? colores.surfaceContainerHigh : null,
        gradient: oscuro ? null : AppColores.degradadoBarras,
        border: Border(
          top: BorderSide(
            color: oscuro
                ? colores.outlineVariant
                : AppColores.acento.withValues(alpha: 0.22),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppEspaciado.md,
            vertical: AppEspaciado.sm,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Row(
                children: [
                  Expanded(
                    child: _boton(
                      context,
                      destino: SeccionPrincipal.inicio,
                      texto: 'Inicio',
                      icono: Icons.home_outlined,
                      iconoSeleccionado: Icons.home,
                    ),
                  ),
                  const SizedBox(width: AppEspaciado.sm),
                  Expanded(
                    child: _boton(
                      context,
                      destino: SeccionPrincipal.espacios,
                      texto: 'Explorar',
                      icono: Icons.sports_tennis_outlined,
                      iconoSeleccionado: Icons.sports_tennis,
                    ),
                  ),
                  const SizedBox(width: AppEspaciado.sm),
                  Expanded(
                    child: _boton(
                      context,
                      destino: SeccionPrincipal.reservas,
                      texto: 'Mis reservas',
                      icono: Icons.event_note_outlined,
                      iconoSeleccionado: Icons.event_note,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _boton(
    BuildContext context, {
    required SeccionPrincipal destino,
    required String texto,
    required IconData icono,
    required IconData iconoSeleccionado,
  }) {
    final colores = Theme.of(context).colorScheme;
    final seleccionado = seccionActual == destino;
    final oscuro = colores.brightness == Brightness.dark;
    final primerPlano = seleccionado
        ? AppColores.accesoTinta
        : oscuro
        ? colores.onSurface
        : AppColores.texto;
    return Semantics(
      selected: seleccionado,
      child: TextButton(
        onPressed: () {
          abrirSeccionPrincipal(context, destino);
        },
        style:
            TextButton.styleFrom(
              foregroundColor: primerPlano,
              backgroundColor: seleccionado
                  ? AppColores.acento
                  : Colors.transparent,
              side: BorderSide(
                color: seleccionado
                    ? AppColores.acento
                    : primerPlano.withValues(alpha: 0.15),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppBordes.grande),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppEspaciado.xxs,
                vertical: AppEspaciado.sm,
              ),
              minimumSize: const Size(48, 48),
            ).copyWith(
              animationDuration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
            ),
        child: LayoutBuilder(
          builder: (context, limites) {
            final compacto =
                limites.maxWidth < 150 ||
                MediaQuery.textScalerOf(context).scale(14) > 20;
            final iconoVisible = Icon(
              seleccionado ? iconoSeleccionado : icono,
              size: 22,
            );
            final etiqueta = Text(
              texto,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: primerPlano,
                fontWeight: seleccionado ? FontWeight.w700 : FontWeight.w500,
              ),
            );
            if (compacto) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  iconoVisible,
                  const SizedBox(height: AppEspaciado.xxs),
                  etiqueta,
                ],
              );
            }
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                iconoVisible,
                const SizedBox(width: AppEspaciado.xs),
                Flexible(child: etiqueta),
              ],
            );
          },
        ),
      ),
    );
  }
}
