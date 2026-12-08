import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/franja_disponibilidad.dart';
import '../../domain/models/usuario.dart';
import '../acceso/ui/login_screen.dart';
import '../acceso/ui/registro_screen.dart';
import '../espacios/ui/espacio_detalle_screen.dart';
import '../espacios/ui/espacios_screen.dart';
import '../inicio/ui/inicio_screen.dart';
import '../perfil/ui/perfil_screen.dart';
import '../reservas/ui/mis_reservas_screen.dart';
import '../reservas/ui/nueva_reserva_screen.dart';
import '../reservas/ui/revision_reserva_screen.dart';
import '../reservas/view_models/nueva_reserva_view_model.dart';
import 'app_dependencias.dart';
import 'destinos_app.dart';
import 'ui/estado_ruta.dart';

export 'ui/estado_ruta.dart';

GoRouter crearAppRutas(
  AppDependencias dependencias, {
  String? rutaInicial,
  List<RouteBase> rutasAdicionales = const [],
}) => GoRouter(
  initialLocation:
      rutaInicial ??
      const String.fromEnvironment(
        'RUTA_INICIAL',
        defaultValue: DestinosApp.acceso,
      ),
  refreshListenable: dependencias.sesion,
  redirect: (context, state) {
    final sesion = dependencias.sesion;
    final ruta = state.uri.path;

    if (ruta == DestinosApp.acceso) {
      if (sesion.iniciada) {
        return DestinosApp.destinoTrasAcceso(state.uri.queryParameters['from']);
      }
      return null;
    }

    if (ruta == DestinosApp.registro && sesion.iniciada) {
      return DestinosApp.inicio;
    }

    if (DestinosApp.requiereSesion(ruta) && !sesion.iniciada) {
      if (sesion.bloquearRetornoTrasCierre) return DestinosApp.acceso;
      sesion.solicitarDestino(
        state.uri.toString(),
        turno: state.extra is FranjaDisponibilidad
            ? state.extra as FranjaDisponibilidad
            : sesion.turnoPendiente,
      );
      return Uri(
        path: DestinosApp.acceso,
        queryParameters: {'from': state.uri.toString()},
      ).toString();
    }

    // Una URL no contiene el borrador. Solo se revisa la solicitud de la sesión.
    final revision = RegExp(r'^/espacios/([^/]+)/reservar/revision/?$')
        .firstMatch(ruta);
    if (sesion.iniciada &&
        revision != null &&
        (state.extra is! NuevaReservaViewModel ||
            !(state.extra as NuevaReservaViewModel).sesionValida ||
            (state.extra as NuevaReservaViewModel).espacio.id !=
                Uri.decodeComponent(revision.group(1)!))) {
      final idEspacio = Uri.decodeComponent(revision.group(1)!);
      return DestinosApp.reservar(idEspacio);
    }

    return null;
  },
  routes: [
    ...rutasAdicionales,
    GoRoute(
      path: DestinosApp.acceso,
      builder: (context, state) => LoginScreen(
        usuarioCreado: state.extra is Usuario ? state.extra as Usuario : null,
      ),
    ),
    GoRoute(
      path: DestinosApp.registro,
      builder: (context, state) => const RegistroScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          NavegacionAplicacion(shell: navigationShell, child: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: DestinosApp.inicio,
              builder: (context, state) => const InicioScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: DestinosApp.espacios,
              builder: (context, state) => const EspaciosScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    final extra = state.extra;
                    return EspacioDetalleScreen(
                      key: ValueKey('detalle-$id'),
                      espacioId: id,
                      turnoInicial: extra is FranjaDisponibilidad
                          ? extra
                          : null,
                    );
                  },
                  routes: [
                    GoRoute(
                      path: 'reservar',
                      builder: (context, state) {
                        final id = state.pathParameters['id']!;
                        final extra = state.extra;
                        return NuevaReservaScreen(
                          key: ValueKey(
                            'formulario-${dependencias.sesion.usuario?.id}-$id',
                          ),
                          espacioId: id,
                          turnoInicial: extra is FranjaDisponibilidad
                              ? extra
                              : null,
                        );
                      },
                      routes: [
                        GoRoute(
                          path: 'revision',
                          builder: (context, state) {
                            final id = state.pathParameters['id']!;
                            return RevisionReservaScreen(
                              espacioId: id,
                              viewModel: state.extra is NuevaReservaViewModel
                                  ? state.extra as NuevaReservaViewModel
                                  : null,
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: DestinosApp.reservas,
              builder: (context, state) => const MisReservasScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    return ConfirmacionReservaScreen(
                      key: ValueKey(
                        'reserva-${dependencias.sesion.usuario?.id}-$id',
                      ),
                      reservaId: id,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: DestinosApp.perfil,
              builder: (context, state) => const PerfilScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) =>
      PaginaNoEncontrada(ubicacion: state.uri.toString()),
);
