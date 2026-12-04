import 'package:flutter/material.dart';

/// Paleta compartida. Cambiad los colores aquí para mantener todas las pantallas.
abstract final class AppColores {
  static const Color primario = Color(0xFF15634C);
  static const Color secundario = Color(0xFF2067CD);
  static const Color fondoAccesoProfundo = Color(0xFF102E43);
  static const Color acento = Color(0xFFD6F36A);
  static const Color fondo = Color(0xFFEDF4F0);
  static const Color superficie = Color(0xFFFCFDF9);
  static const Color texto = Color(0xFF102E2A);
  static const Color textoSecundario = Color(0xFF52645B);
  static const Color borde = Color(0xFFD2E1D9);
  static const Color error = Color(0xFFB3261E);
  static const Color exito = Color(0xFF217A4B);
  static const Color aviso = Color(0xFF8A5600);
  static const Color exitoOscuro = Color(0xFF8BDCA7);
  static const Color avisoOscuro = Color(0xFFF3CA75);
  static const Color ocupado = Color(0xFF6B7280);
  static const Color sobrePrimario = Color(0xFFFFFFFF);
  static const Color disponibleDaltonismo = Color(0xFF1565C0);
  static const Color disponibleDaltonismoOscuro = Color(0xFF90CAF9);
  static const Color pendienteDaltonismo = Color(0xFFA64B00);
  static const Color pendienteDaltonismoOscuro = Color(0xFFFFB74D);
  static const Color canceladaDaltonismo = Color(0xFF6A1B9A);
  static const Color canceladaDaltonismoOscuro = Color(0xFFCE93D8);

  // Tonos de pista para fondos y superficies de la identidad del club.
  static const Color tintaClub = Color(0xFF102E2A);
  static const Color azulSuave = Color(0xFFE5EEFC);
  static const Color verdeSuave = Color(0xFFE0EEE5);
  static const Color accesoFondo = Color(0xFFEDF4F0);
  static const Color accesoTinta = Color(0xFF102E2A);
  static const Color accesoSuave = Color(0xFFE0EEE5);
  static const Color accesoBorde = Color(0xFFCCDCD2);
  static const Color accesoTextoSecundario = Color(0xFF69756E);
  static const Color verdeMenta = Color(0xFFD0E5D7);
  static const LinearGradient degradadoBarras = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [verdeMenta, fondo, verdeMenta],
  );
}
