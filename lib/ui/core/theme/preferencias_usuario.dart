import 'package:flutter/material.dart';

/// Valores de un perfil durante esta ejecución, con los ajustes iniciales.
class PreferenciasUsuario {
  const PreferenciasUsuario({
    this.tema = ThemeMode.light,
    this.avisosReservas = false,
    this.horarioFavorito = 'Tarde',
    this.escalaTexto = 1,
    this.apoyoDaltonismo = false,
    this.reducirEfectos = false,
  });

  final ThemeMode tema;
  final bool avisosReservas;
  final String horarioFavorito;
  final double escalaTexto;
  final bool apoyoDaltonismo;
  final bool reducirEfectos;
}
