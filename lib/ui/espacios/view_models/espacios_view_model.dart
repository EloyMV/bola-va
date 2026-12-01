import 'package:flutter/foundation.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../../domain/models/disponibilidad_dia.dart';
import '../../../data/repositories/reservas_repository.dart';
import '../../../data/repositories/disponibilidad_repository.dart';

import '../../../data/repositories/espacios_repository.dart';
import '../../../data/repositories/usuarios_repository.dart';

class EspaciosViewModel extends ChangeNotifier {
  EspaciosViewModel(
    this.catalogo,
    this.disponibilidad,
    this.reservas,
    this.usuarios,
  ) {
    referencia = reservas.ahora();
    fechaSeleccionada = DateTime(
      referencia.year,
      referencia.month,
      referencia.day,
    );
    reservas.addListener(notifyListeners);
    usuarios.addListener(notifyListeners);
  }
  final EspaciosRepository catalogo;
  final DisponibilidadRepository disponibilidad;
  final ReservasRepository reservas;
  final UsuariosRepository usuarios;
  late final DateTime referencia;
  late DateTime fechaSeleccionada;
  int indiceTurno = 0;
  List<Espacio> get espacios => catalogo.todos;
  Espacio? buscar(String id) => catalogo.buscar(id);
  String get nombreUsuario => usuarios.actual?.nombre ?? '';
  List<DisponibilidadDia> get semana => disponibilidad.disponibilidadSemana(
    espacios.first.id,
    referencia: referencia,
  );
  List<FranjaDisponibilidad> get turnos =>
      semana.firstWhere((d) => d.fecha == fechaSeleccionada).franjas;
  FranjaDisponibilidad get turno => turnos[indiceTurno];
  bool estaLibre(Espacio espacio) => disponibilidad
      .disponibilidadSemana(espacio.id, referencia: referencia)
      .firstWhere((d) => d.fecha == fechaSeleccionada)
      .franjas[indiceTurno]
      .libre;
  void seleccionarDia(DateTime fecha) {
    fechaSeleccionada = fecha;
    notifyListeners();
  }

  void seleccionarTurno(int indice) {
    indiceTurno = indice;
    notifyListeners();
  }

  @override
  void dispose() {
    reservas.removeListener(notifyListeners);
    usuarios.removeListener(notifyListeners);
    super.dispose();
  }
}
