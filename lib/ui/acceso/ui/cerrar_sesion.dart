import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/aplicacion_scope.dart';
import '../../core/destinos_app.dart';
import 'login_screen.dart';

/// Abre un acceso nuevo y retira todas las pantallas de la sesión anterior.
void cerrarSesion(BuildContext context) {
  final dependencias = AplicacionScope.maybeOf(context);
  final router = GoRouter.maybeOf(context);
  if (dependencias != null && router != null) {
    dependencias.sesion.cerrar();
    router.go(DestinosApp.acceso);
    return;
  }
  Navigator.of(context).pushAndRemoveUntil<void>(
    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}
