import 'package:flutter/material.dart';

import 'app_colores.dart';

/// Colores comunes de disponibilidad y reservas; siempre se acompañan de texto.
abstract final class ColoresEstado {
  static Color disponible(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final oscuro = esquema.brightness == Brightness.dark;
    if (_tieneApoyoDaltonismo(esquema)) {
      return oscuro
          ? AppColores.disponibleDaltonismoOscuro
          : AppColores.disponibleDaltonismo;
    }
    return oscuro ? AppColores.exitoOscuro : AppColores.exito;
  }

  static Color pendiente(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final oscuro = esquema.brightness == Brightness.dark;
    if (_tieneApoyoDaltonismo(esquema)) {
      return oscuro
          ? AppColores.pendienteDaltonismoOscuro
          : AppColores.pendienteDaltonismo;
    }
    return oscuro ? AppColores.avisoOscuro : AppColores.aviso;
  }

  static Color cancelada(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    if (_tieneApoyoDaltonismo(esquema)) {
      return esquema.brightness == Brightness.dark
          ? AppColores.canceladaDaltonismoOscuro
          : AppColores.canceladaDaltonismo;
    }
    return esquema.error;
  }

  static Color ocupado(BuildContext context) {
    final tema = Theme.of(context);
    return tema.brightness == Brightness.dark
        ? tema.colorScheme.onSurfaceVariant
        : AppColores.ocupado;
  }

  // AppTema ya distingue la paleta accesible mediante su color terciario.
  // Los widgets comunes solo necesitan el tema, también fuera de la aplicación.
  static bool _tieneApoyoDaltonismo(ColorScheme esquema) =>
      esquema.tertiary == AppColores.disponibleDaltonismo ||
      esquema.tertiary == AppColores.disponibleDaltonismoOscuro;
}
