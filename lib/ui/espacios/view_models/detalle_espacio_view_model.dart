import 'package:flutter/foundation.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../../domain/models/disponibilidad_dia.dart';
import '../../../data/repositories/reservas_repository.dart';
import '../../../data/repositories/disponibilidad_repository.dart';

class DetalleEspacioViewModel extends ChangeNotifier {
  DetalleEspacioViewModel(
    this.espacio,
    this.disponibilidad,
    this.reservas, {
    DateTime? fechaActual,
    FranjaDisponibilidad? turnoInicial,
  }) {
    referencia = fechaActual ?? reservas.ahora();
    fechaSeleccionada = semana.first.fecha;
    if (turnoInicial != null &&
        semana.any(
          (d) =>
              d.fecha ==
              DateTime(
                turnoInicial.inicio.year,
                turnoInicial.inicio.month,
                turnoInicial.inicio.day,
              ),
        )) {
      fechaSeleccionada = DateTime(
        turnoInicial.inicio.year,
        turnoInicial.inicio.month,
        turnoInicial.inicio.day,
      );
      indiceTurno = turnos.indexWhere((f) => f.inicio == turnoInicial.inicio);
      if (indiceTurno < 0) indiceTurno = 0;
    }
    reservas.addListener(notifyListeners);
  }
  final Espacio espacio;
  final DisponibilidadRepository disponibilidad;
  final ReservasRepository reservas;
  late final DateTime referencia;
  late DateTime fechaSeleccionada;
  int indiceTurno = 0;
  List<DisponibilidadDia> get semana =>
      disponibilidad.disponibilidadSemana(espacio.id, referencia: referencia);
  List<FranjaDisponibilidad> get turnos =>
      semana.firstWhere((d) => d.fecha == fechaSeleccionada).franjas;
  FranjaDisponibilidad get turno => turnos[indiceTurno];
  void seleccionarDia(DateTime fecha) {
    fechaSeleccionada = fecha;
    indiceTurno = 0;
    notifyListeners();
  }

  void seleccionarTurno(int indice) {
    indiceTurno = indice;
    notifyListeners();
  }

  @override
  void dispose() {
    reservas.removeListener(notifyListeners);
    super.dispose();
  }
}
