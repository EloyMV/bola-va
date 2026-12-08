import 'package:flutter/foundation.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../../domain/models/disponibilidad_dia.dart';
import '../../../data/repositories/reservas_repository.dart';
import '../../../data/repositories/disponibilidad_repository.dart';
import '../../../data/repositories/espacios_repository.dart';

class DetalleEspacioViewModel extends ChangeNotifier {
  DetalleEspacioViewModel(
    this.espacioId,
    this.catalogo,
    this.disponibilidad,
    this.reservas, {
    DateTime? fechaActual,
    FranjaDisponibilidad? turnoInicial,
  }) {
    referencia = fechaActual ?? reservas.ahora();
    _fechaSeleccionada = semana.isEmpty
        ? DateTime(referencia.year, referencia.month, referencia.day)
        : semana.first.fecha;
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
      _fechaSeleccionada = DateTime(
        turnoInicial.inicio.year,
        turnoInicial.inicio.month,
        turnoInicial.inicio.day,
      );
      final indice = turnos.indexWhere((f) => f.inicio == turnoInicial.inicio);
      if (indice >= 0) _indiceTurno = indice;
    }
    reservas.addListener(notifyListeners);
  }
  final String espacioId;
  final EspaciosRepository catalogo;
  Espacio? get espacio => catalogo.buscar(espacioId);
  final DisponibilidadRepository disponibilidad;
  final ReservasRepository reservas;
  late final DateTime referencia;
  late DateTime _fechaSeleccionada;
  int _indiceTurno = 0;
  DateTime get fechaSeleccionada => _fechaSeleccionada;
  int get indiceTurno => _indiceTurno;
  List<DisponibilidadDia> get semana => espacio == null
      ? const []
      : List.unmodifiable(
          disponibilidad
              .disponibilidadSemana(espacioId, referencia: referencia)
              .map(
                (dia) => DisponibilidadDia(
                  fecha: dia.fecha,
                  franjas: List.unmodifiable(dia.franjas),
                ),
              ),
        );
  List<FranjaDisponibilidad> get turnos => List.unmodifiable(
    semana.where((d) => d.fecha == fechaSeleccionada).expand((d) => d.franjas),
  );
  FranjaDisponibilidad get turno => turnos[indiceTurno];
  void seleccionarDia(DateTime fecha) {
    if (fecha == fechaSeleccionada || !semana.any((d) => d.fecha == fecha)) {
      return;
    }
    _fechaSeleccionada = fecha;
    _indiceTurno = 0;
    notifyListeners();
  }

  void seleccionarTurno(int indice) {
    if (indice < 0 || indice >= turnos.length || indice == indiceTurno) return;
    _indiceTurno = indice;
    notifyListeners();
  }

  @override
  void dispose() {
    reservas.removeListener(notifyListeners);
    super.dispose();
  }
}
