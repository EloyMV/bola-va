import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/aplicacion_scope.dart';
import '../../core/destinos_app.dart';
import '../../core/ui/proteccion_formulario.dart';
import 'login_screen.dart';

/// Abre un acceso nuevo y retira todas las pantallas de la sesión anterior.
Future<void> cerrarSesion(BuildContext context) async {
  if (!await confirmarSalidaFormulario(context) || !context.mounted) return;
  final salir = await confirmarAccion(
    context,
    titulo: '¿Cerrar sesión?',
    mensaje: 'Tendrás que volver a entrar para consultar tus reservas.',
    aceptar: 'Cerrar sesión',
  );
  if (!salir || !context.mounted) return;
  final router = GoRouter.maybeOf(context);
  AplicacionScope.of(context).sesion.cerrar();
  if (router != null) {
    router.go(DestinosApp.acceso);
    return;
  }
  Navigator.of(context).pushAndRemoveUntil<void>(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/acceso'),
      builder: (_) => const LoginScreen(),
    ),
    (route) => false,
  );
}
