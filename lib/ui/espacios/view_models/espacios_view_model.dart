import 'package:flutter/foundation.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../../domain/models/disponibilidad_dia.dart';
import '../../../data/repositories/reservas_repository.dart';
import '../../../data/repositories/disponibilidad_repository.dart';

import '../../../data/repositories/espacios_repository.dart';
import '../../core/sesion_view_model.dart';

class EspaciosViewModel extends ChangeNotifier {
  EspaciosViewModel(
    this.catalogo,
    this.disponibilidad,
    this.reservas,
    this.sesion,
  ) {
    referencia = reservas.ahora();
    _fechaSeleccionada = DateTime(
      referencia.year,
      referencia.month,
      referencia.day,
    );
    reservas.addListener(notifyListeners);
    sesion.addListener(notifyListeners);
  }
  final EspaciosRepository catalogo;
  final DisponibilidadRepository disponibilidad;
  final ReservasRepository reservas;
  final SesionViewModel sesion;
  late final DateTime referencia;
  late DateTime _fechaSeleccionada;
  int _indiceTurno = 0;
  DateTime get fechaSeleccionada => _fechaSeleccionada;
  int get indiceTurno => _indiceTurno;
  List<Espacio> get espacios => catalogo.todos;
  Espacio? buscar(String id) => catalogo.buscar(id);
  String get nombreUsuario => sesion.usuario?.nombre ?? '';
  List<DisponibilidadDia> get semana => espacios.isEmpty
      ? const []
      : List.unmodifiable(
          disponibilidad
              .disponibilidadSemana(espacios.first.id, referencia: referencia)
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
  bool estaLibre(Espacio espacio) {
    final franjas = disponibilidad
        .disponibilidadSemana(espacio.id, referencia: referencia)
        .where((d) => d.fecha == fechaSeleccionada)
        .expand((d) => d.franjas)
        .toList();
    return indiceTurno < franjas.length && franjas[indiceTurno].libre;
  }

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
    sesion.removeListener(notifyListeners);
    super.dispose();
  }
}
