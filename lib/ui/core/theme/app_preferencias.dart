import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'preferencias_usuario.dart';

/// Ajustes del usuario activo; sin sesión se usan los valores iniciales.
/// Cada sesión conserva su instancia y expone valores de solo lectura a la UI.
class AppPreferencias {
  final _tema = ValueNotifier<ThemeMode>(ThemeMode.light);
  final _avisosReservas = ValueNotifier<bool>(false);
  final _horarioFavorito = ValueNotifier<String>('Tarde');
  final _escalaTexto = ValueNotifier<double>(1);
  final _apoyoDaltonismo = ValueNotifier<bool>(false);
  final _reducirEfectos = ValueNotifier<bool>(false);

  ValueListenable<ThemeMode> get tema => _tema;
  ValueListenable<bool> get avisosReservas => _avisosReservas;
  ValueListenable<String> get horarioFavorito => _horarioFavorito;
  ValueListenable<double> get escalaTexto => _escalaTexto;
  ValueListenable<bool> get apoyoDaltonismo => _apoyoDaltonismo;
  ValueListenable<bool> get reducirEfectos => _reducirEfectos;

  // El tema solo necesita reconstruirse al cambiar estas preferencias visuales.
  late final Listenable apariencia = Listenable.merge([
    _tema,
    _apoyoDaltonismo,
    _reducirEfectos,
  ]);
  late final Listenable accesibilidad = Listenable.merge([
    _escalaTexto,
    _reducirEfectos,
  ]);

  static const horariosFavoritos = ['Mañana', 'Tarde', 'Noche'];

  PreferenciasUsuario get actuales => PreferenciasUsuario(
    tema: tema.value,
    avisosReservas: avisosReservas.value,
    horarioFavorito: horarioFavorito.value,
    escalaTexto: escalaTexto.value,
    apoyoDaltonismo: apoyoDaltonismo.value,
    reducirEfectos: reducirEfectos.value,
  );

  void cambiarTema(ThemeMode valor) => _tema.value = valor;
  void cambiarAvisosReservas(bool valor) => _avisosReservas.value = valor;
  void cambiarHorarioFavorito(String valor) => _horarioFavorito.value = valor;
  void cambiarEscalaTexto(double valor) => _escalaTexto.value = valor;
  void cambiarApoyoDaltonismo(bool valor) => _apoyoDaltonismo.value = valor;
  void cambiarReducirEfectos(bool valor) => _reducirEfectos.value = valor;

  void restablecerAccesibilidad() {
    cambiarEscalaTexto(1);
    cambiarApoyoDaltonismo(false);
    cambiarReducirEfectos(false);
  }

  void aplicar(PreferenciasUsuario preferencias) {
    cambiarTema(preferencias.tema);
    cambiarAvisosReservas(preferencias.avisosReservas);
    cambiarHorarioFavorito(preferencias.horarioFavorito);
    cambiarEscalaTexto(preferencias.escalaTexto);
    cambiarApoyoDaltonismo(preferencias.apoyoDaltonismo);
    cambiarReducirEfectos(preferencias.reducirEfectos);
  }

  void dispose() {
    _tema.dispose();
    _avisosReservas.dispose();
    _horarioFavorito.dispose();
    _escalaTexto.dispose();
    _apoyoDaltonismo.dispose();
    _reducirEfectos.dispose();
  }
}
