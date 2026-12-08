import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/franja_disponibilidad.dart';
import '../../../domain/models/espacio.dart';
import '../aplicacion_scope.dart';
import '../destinos_app.dart';
import '../theme/app_bordes.dart';
import '../theme/app_colores.dart';
import '../theme/app_espaciado.dart';
import 'proteccion_formulario.dart';

enum SeccionPrincipal { inicio, espacios, reservas, perfil }

/// Conserva las pilas de las secciones y confirma antes de perder un borrador.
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
  if ((seccion == SeccionPrincipal.reservas ||
          seccion == SeccionPrincipal.perfil) &&
      !sesion.iniciada) {
    await abrirAcceso(context, destinoPendiente: ruta);
    return;
  }
  final router = GoRouter.of(context);
  final navegacion = NavegacionAplicacion.maybeOf(context);
  if (navegacion == null) {
    router.go(ruta);
    return;
  }
  final segmentos = GoRouterState.of(context).uri.pathSegments;
  if (segmentos.length >= 3 &&
      segmentos[0] == 'espacios' &&
      segmentos[2] == 'reservar') {
    final contenedor = context
        .getElementForInheritedWidgetOfExactType<NavegacionAplicacion>();
    router.go(DestinosApp.detalleEspacio(segmentos[1]));
    await WidgetsBinding.instance.endOfFrame;
    // El formulario ya se ha retirado; la navegación pertenece al contenedor.
    if (contenedor == null || !contenedor.mounted) return;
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
}

Future<void> explorarEspacios(
  BuildContext context, {
  bool? tieneCambios,
}) async {
  if (!await confirmarSalidaFormulario(context, tieneCambios: tieneCambios) ||
      !context.mounted) {
    return;
  }
  context.go(DestinosApp.espacios);
}

/// El detalle pertenece a Explorar, también al abrirlo desde un carrusel.
void abrirDetalleEspacio(
  BuildContext context,
  Espacio espacio, {
  FranjaDisponibilidad? turnoInicial,
}) => context.go(DestinosApp.detalleEspacio(espacio.id), extra: turnoInicial);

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
  context.go(
    Uri(
      path: DestinosApp.acceso,
      queryParameters: destinoPendiente == null
          ? null
          : {'from': destinoPendiente},
    ).toString(),
  );
}

Future<void> abrirReserva(
  BuildContext context,
  String espacioId, {
  FranjaDisponibilidad? turnoInicial,
}) async {
  if (!AplicacionScope.of(context).sesion.iniciada) {
    await abrirAcceso(
      context,
      destinoPendiente: DestinosApp.reservar(espacioId),
      turnoInicial: turnoInicial,
    );
    return;
  }
  if (!await confirmarSalidaFormulario(context) || !context.mounted) return;
  context.push(DestinosApp.reservar(espacioId), extra: turnoInicial);
}

void completarAcceso(BuildContext context) {
  final sesion = AplicacionScope.of(context).sesion;
  if (!sesion.iniciada) return;
  final ruta =
      sesion.destinoPendiente ??
      DestinosApp.destinoTrasAcceso(
        GoRouterState.of(context).uri.queryParameters['from'],
      );
  final turno = sesion.turnoPendiente;
  sesion.limpiarDestino();
  context.go(ruta, extra: turno);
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
