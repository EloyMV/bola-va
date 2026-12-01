import 'package:flutter/material.dart';

import 'preferencias_usuario.dart';

/// Ajustes del usuario activo; sin sesión se usan los valores iniciales.
/// ValueNotifier avisa a las pantallas cuando cambia uno de estos valores.
abstract final class AppPreferencias {
  static final tema = ValueNotifier<ThemeMode>(ThemeMode.light);
  static final avisosReservas = ValueNotifier<bool>(false);
  static final horarioFavorito = ValueNotifier<String>('Tarde');
  static final escalaTexto = ValueNotifier<double>(1);
  static final apoyoDaltonismo = ValueNotifier<bool>(false);
  static final reducirEfectos = ValueNotifier<bool>(false);

  // El tema solo necesita reconstruirse al cambiar estas preferencias visuales.
  static final apariencia = Listenable.merge([
    tema,
    apoyoDaltonismo,
    reducirEfectos,
  ]);
  static final accesibilidad = Listenable.merge([escalaTexto, reducirEfectos]);

  static const horariosFavoritos = ['Mañana', 'Tarde', 'Noche'];

  static PreferenciasUsuario get actuales => PreferenciasUsuario(
    tema: tema.value,
    avisosReservas: avisosReservas.value,
    horarioFavorito: horarioFavorito.value,
    escalaTexto: escalaTexto.value,
    apoyoDaltonismo: apoyoDaltonismo.value,
    reducirEfectos: reducirEfectos.value,
  );

  static void aplicar(PreferenciasUsuario preferencias) {
    tema.value = preferencias.tema;
    avisosReservas.value = preferencias.avisosReservas;
    horarioFavorito.value = preferencias.horarioFavorito;
    escalaTexto.value = preferencias.escalaTexto;
    apoyoDaltonismo.value = preferencias.apoyoDaltonismo;
    reducirEfectos.value = preferencias.reducirEfectos;
  }
}
