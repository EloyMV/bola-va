import 'package:flutter/material.dart';

import 'login_screen.dart';
import '../../core/aplicacion_scope.dart';
import '../../core/theme/app_preferencias.dart';
import '../../core/ui/proteccion_formulario.dart';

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
  AplicacionScope.of(context).sesion.cerrar();
  AppPreferencias.avisosReservas.value = false;
  AppPreferencias.horarioFavorito.value = 'Tarde';
  Navigator.of(context).pushAndRemoveUntil<void>(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/acceso'),
      builder: (_) => const LoginScreen(),
    ),
    (route) => false,
  );
}
