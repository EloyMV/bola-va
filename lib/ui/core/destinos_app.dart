import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

class DestinosApp {
  const DestinosApp._();

  static const acceso = '/acceso';
  static const registro = '/registro';
  static const inicio = '/inicio';
  static const espacios = '/espacios';
  static const reservas = '/reservas';
  static const perfil = '/perfil';

  static String detalleEspacio(String id) =>
      '/espacios/${Uri.encodeComponent(id)}';
  static String reservar(String id) => '${detalleEspacio(id)}/reservar';
  static String revisionReserva(String id) => '${reservar(id)}/revision';
  static String detalleReserva(String id) =>
      '/reservas/${Uri.encodeComponent(id)}';

  static bool requiereSesion(String ruta) =>
      RegExp(r'^/reservas(?:/[^/]+)?/?$').hasMatch(ruta) ||
      RegExp(r'^/perfil/?$').hasMatch(ruta) ||
      RegExp(r'^/espacios/[^/]+/reservar(?:/revision)?/?$').hasMatch(ruta);

  static String destinoTrasAcceso(String? from) {
    final destino = Uri.tryParse(from ?? '');
    if (destino != null &&
        !destino.hasScheme &&
        !destino.hasAuthority &&
        destino.fragment.isEmpty &&
        destino.path.startsWith('/') &&
        requiereSesion(destino.path)) {
      return destino.toString();
    }
    return inicio;
  }
}

/// Mantiene acceso a las pilas de cada sección para la navegación inferior.
class NavegacionAplicacion extends InheritedWidget {
  const NavegacionAplicacion({
    super.key,
    required this.shell,
    required super.child,
  });

  final StatefulNavigationShell shell;

  static NavegacionAplicacion? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NavegacionAplicacion>();

  @override
  bool updateShouldNotify(NavegacionAplicacion oldWidget) =>
      shell != oldWidget.shell;
}
