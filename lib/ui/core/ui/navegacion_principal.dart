import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../espacios/ui/espacios_screen.dart';
import '../../perfil/ui/perfil_screen.dart';
import '../../reservas/ui/mis_reservas_screen.dart';
import '../../reservas/ui/nueva_reserva_screen.dart';
import '../../espacios/ui/espacio_detalle_screen.dart';
import '../../acceso/ui/login_screen.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../aplicacion_scope.dart';
import '../destinos_app.dart';
import '../theme/app_bordes.dart';
import '../theme/app_espaciado.dart';
import 'proteccion_formulario.dart';

enum SeccionPrincipal { espacios, reservas, perfil }

/// Abre una sección principal y retira detalles o formularios anteriores.
Future<void> abrirSeccionPrincipal(
  BuildContext context,
  SeccionPrincipal seccion,
) async {
  if (!await confirmarSalidaFormulario(context) || !context.mounted) return;
  final sesion = AplicacionScope.of(context).sesion;
  final ruta = switch (seccion) {
    SeccionPrincipal.espacios => '/espacios',
    SeccionPrincipal.reservas => '/reservas',
    SeccionPrincipal.perfil => '/perfil',
  };
  final router = GoRouter.maybeOf(context);
  if (router != null) {
    final navegacion = NavegacionAplicacion.maybeOf(context);
    if (seccion != SeccionPrincipal.espacios && !sesion.iniciada) {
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
      navegacion.shell.goBranch(switch (seccion) {
        SeccionPrincipal.espacios => 0,
        SeccionPrincipal.reservas => 1,
        SeccionPrincipal.perfil => 2,
      });
    } else {
      router.go(ruta);
    }
    return;
  }
  if (seccion != SeccionPrincipal.espacios && !sesion.iniciada) {
    sesion.solicitarDestino(ruta);
    _sustituir(context, const LoginScreen(), '/acceso');
    return;
  }
  final destino = switch (seccion) {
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
          ? DestinosApp.espacios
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
  } else {
    _sustituir(context, const EspaciosScreen(), '/espacios');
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
          foregroundColor: colores.primary,
          backgroundColor: seleccionado ? colores.primaryContainer : null,
          padding: const EdgeInsets.symmetric(horizontal: AppEspaciado.sm),
        ),
        icon: const Icon(Icons.account_circle_outlined),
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
    return Container(
      key: const Key('barra-inferior'),
      decoration: BoxDecoration(
        color: colores.surface,
        border: Border(top: BorderSide(color: colores.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppEspaciado.md,
            vertical: AppEspaciado.xs,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppEspaciado.anchoFormulario,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _boton(
                      context,
                      destino: SeccionPrincipal.espacios,
                      texto: 'Inicio',
                      icono: Icons.home_outlined,
                      iconoSeleccionado: Icons.home,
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
    return Semantics(
      selected: seleccionado,
      child: OutlinedButton(
        onPressed: () {
          if (!seleccionado) abrirSeccionPrincipal(context, destino);
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: seleccionado
              ? colores.primary
              : colores.onSurfaceVariant,
          backgroundColor: seleccionado
              ? colores.primaryContainer
              : colores.surface,
          side: BorderSide(
            color: seleccionado ? colores.primary : colores.outlineVariant,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBordes.medio),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppEspaciado.xs,
            vertical: AppEspaciado.xs,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(seleccionado ? iconoSeleccionado : icono),
            const SizedBox(height: AppEspaciado.xxs),
            Text(texto, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
