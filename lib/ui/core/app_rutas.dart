import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/franja_disponibilidad.dart';
import '../acceso/ui/login_screen.dart';
import '../acceso/ui/registro_screen.dart';
import '../espacios/ui/espacio_detalle_screen.dart';
import '../espacios/ui/espacios_screen.dart';
import '../perfil/ui/perfil_screen.dart';
import '../reservas/ui/mis_reservas_screen.dart';
import '../reservas/ui/nueva_reserva_screen.dart';
import 'app_dependencias.dart';
import 'destinos_app.dart';

GoRouter crearAppRutas(AppDependencias dependencias) => GoRouter(
  initialLocation: const String.fromEnvironment(
    'RUTA_INICIAL',
    defaultValue: DestinosApp.acceso,
  ),
  refreshListenable: dependencias.sesion,
  redirect: (context, state) {
    final sesion = dependencias.sesion;
    final ruta = state.uri.path;

    if (ruta == DestinosApp.acceso) {
      if (sesion.iniciada) {
        return _destinoTrasAcceso(state.uri.queryParameters['from']);
      }
      return null;
    }

    if (ruta == DestinosApp.registro && sesion.iniciada) {
      return DestinosApp.espacios;
    }

    if (_requiereSesion(ruta) && !sesion.iniciada) {
      if (sesion.bloquearRetornoTrasCierre) return DestinosApp.acceso;
      return Uri(
        path: DestinosApp.acceso,
        queryParameters: {'from': state.uri.toString()},
      ).toString();
    }

    // La Parte 1 aún no crea borradores. Una revisión directa vuelve al
    // formulario; la Parte 2 conectará aquí el borrador válido del usuario.
    final revision = RegExp(r'^/espacios/([^/]+)/reservar/revision/?$')
        .firstMatch(ruta);
    if (sesion.iniciada && revision != null) {
      final idEspacio = Uri.decodeComponent(revision.group(1)!);
      return DestinosApp.reservar(idEspacio);
    }

    return null;
  },
  routes: [
    GoRoute(
      path: DestinosApp.acceso,
      builder: (context, state) => const LoginScreen(),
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
              path: DestinosApp.espacios,
              builder: (context, state) => const EspaciosScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    final espacio = dependencias.espaciosRepository.buscar(id);
                    if (espacio == null) return const EspacioNoEncontrado();
                    final extra = state.extra;
                    return EspacioDetalleScreen(
                      espacio: espacio,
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
                        final espacio = dependencias.espaciosRepository.buscar(
                          id,
                        );
                        if (espacio == null) {
                          return const EspacioNoEncontrado();
                        }
                        final extra = state.extra;
                        return NuevaReservaScreen(
                          espacio: espacio,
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
                            return dependencias.espaciosRepository.buscar(id) ==
                                    null
                                ? const EspacioNoEncontrado()
                                : RevisionSinBorrador(idEspacio: id);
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
                    final reserva = dependencias.reservasRepository
                        .buscarPropia(state.pathParameters['id']!);
                    return reserva == null
                        ? const ReservaNoDisponible()
                        : ConfirmacionReservaScreen(reserva: reserva);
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

bool _requiereSesion(String ruta) {
  if (RegExp(r'^/reservas(?:/[^/]+)?/?$').hasMatch(ruta)) {
    return true;
  }
  if (RegExp(r'^/perfil/?$').hasMatch(ruta)) return true;
  return RegExp(r'^/espacios/[^/]+/reservar(?:/revision)?/?$').hasMatch(ruta);
}

String _destinoTrasAcceso(String? from) {
  final destino = Uri.tryParse(from ?? '');
  if (destino != null &&
      !destino.hasScheme &&
      !destino.hasAuthority &&
      destino.fragment.isEmpty &&
      destino.path.startsWith('/') &&
      _requiereSesion(destino.path)) {
    return destino.toString();
  }
  return DestinosApp.espacios;
}

class PaginaNoEncontrada extends StatelessWidget {
  const PaginaNoEncontrada({super.key, required this.ubicacion});

  final String ubicacion;

  @override
  Widget build(BuildContext context) => _EstadoRuta(
    icono: Icons.route_outlined,
    titulo: 'Página no encontrada',
    mensaje: 'La dirección $ubicacion no existe en Bola Va.',
    textoBoton: 'Volver a Espacios',
    destino: DestinosApp.espacios,
  );
}

class EspacioNoEncontrado extends StatelessWidget {
  const EspacioNoEncontrado({super.key});

  @override
  Widget build(BuildContext context) => _EstadoRuta(
    icono: Icons.sports_tennis_outlined,
    titulo: 'Espacio no encontrado',
    mensaje: 'No existe una pista con ese identificador.',
    textoBoton: 'Volver a Espacios',
    destino: DestinosApp.espacios,
  );
}

class ReservaNoDisponible extends StatelessWidget {
  const ReservaNoDisponible({super.key});

  @override
  Widget build(BuildContext context) => _EstadoRuta(
    icono: Icons.event_busy_outlined,
    titulo: 'Reserva no disponible',
    mensaje: 'No se puede mostrar esta reserva.',
    textoBoton: 'Ver mis reservas',
    destino: DestinosApp.reservas,
  );
}

class RevisionSinBorrador extends StatelessWidget {
  const RevisionSinBorrador({super.key, required this.idEspacio});

  final String idEspacio;

  @override
  Widget build(BuildContext context) => _EstadoRuta(
    icono: Icons.receipt_long_outlined,
    titulo: 'No hay una reserva para revisar',
    mensaje: 'Primero completa el formulario de este espacio.',
    textoBoton: 'Volver al formulario',
    destino: DestinosApp.reservar(idEspacio),
  );
}

class _EstadoRuta extends StatelessWidget {
  const _EstadoRuta({
    required this.icono,
    required this.titulo,
    required this.mensaje,
    required this.textoBoton,
    required this.destino,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;
  final String textoBoton;
  final String destino;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Bola Va')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icono, size: 64, color: colores.primary),
                  const SizedBox(height: 20),
                  Text(
                    titulo,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(mensaje, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => context.go(destino),
                    child: Text(textoBoton),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
