import 'package:flutter/foundation.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../../domain/models/disponibilidad_dia.dart';
import '../../../data/repositories/reservas_repository.dart';
import '../../../data/repositories/disponibilidad_repository.dart';

import '../../../domain/models/reserva.dart';
import '../../../domain/models/usuario.dart';
import '../../../domain/models/servicio_extra.dart';
import '../../../domain/models/servicio_contratado.dart';
import '../../../domain/models/presupuesto_reserva.dart';

class NuevaReservaViewModel extends ChangeNotifier {
  NuevaReservaViewModel(
    this.espacio,
    this.usuario,
    this.disponibilidad,
    this.reservas, {
    this.fechaActual,
    FranjaDisponibilidad? turnoInicial,
    String horarioFavorito = 'Tarde',
  }) {
    referencia = fechaActual ?? reservas.ahora();
    horario = horarioFavorito;
    actividad = espacio.actividades.first;
    numeroAsistentes = espacio.capacidad.clamp(1, 4);
    fechaSeleccionada = semana.first.fecha;
    final libres = [
      for (final d in semana)
        for (final f in d.franjas)
          if (f.libre) f,
    ];
    final preferidos = libres
        .where((f) => periodo(f) == horarioFavorito)
        .toList();
    turno = preferidos.isNotEmpty
        ? preferidos.first
        : (libres.isEmpty ? null : libres.first);
    if (turnoInicial != null &&
        libres.any(
          (f) => f.inicio == turnoInicial.inicio && f.fin == turnoInicial.fin,
        )) {
      turno = turnoInicial;
    }
    if (turno != null) {
      fechaSeleccionada = DateTime(
        turno!.inicio.year,
        turno!.inicio.month,
        turno!.inicio.day,
      );
    }
    reservas.addListener(notifyListeners);
  }
  final Espacio espacio;
  final Usuario usuario;
  final DisponibilidadRepository disponibilidad;
  final ReservasRepository reservas;
  final DateTime? fechaActual;
  late final DateTime referencia;
  late DateTime fechaSeleccionada;
  late String actividad;
  String horario = 'Tarde';
  late int numeroAsistentes;
  FranjaDisponibilidad? turno;
  final Set<String> _extras = {};
  Reserva? confirmada;
  String? error;
  List<DisponibilidadDia> get semana =>
      disponibilidad.disponibilidadSemana(espacio.id, referencia: referencia);
  List<FranjaDisponibilidad> get turnos =>
      semana.firstWhere((d) => d.fecha == fechaSeleccionada).franjas;
  List<ServicioExtra> get extrasDisponibles =>
      espacio.servicios.where((s) => s.precioCentimos != null).toList();
  List<ServicioExtra> get extrasSeleccionados =>
      extrasDisponibles.where((s) => _extras.contains(s.nombre)).toList();
  bool extraSeleccionado(ServicioExtra extra) => _extras.contains(extra.nombre);
  PresupuestoReserva? get presupuesto => turno == null
      ? null
      : PresupuestoReserva(
          tarifaHoraCentimos: espacio.tarifaHoraCentimos,
          inicio: turno!.inicio,
          fin: turno!.fin,
          extras: extrasSeleccionados
              .map(ServicioContratado.desdeExtra)
              .toList(),
        );
  String periodo(FranjaDisponibilidad f) =>
      f.inicio.hour < 12 ? 'Mañana' : (f.inicio.hour < 18 ? 'Tarde' : 'Noche');
  void seleccionarDia(DateTime fecha) {
    fechaSeleccionada = fecha;
    final libres = turnos.where((f) => f.libre);
    turno = libres.isEmpty ? null : libres.first;
    error = null;
    notifyListeners();
  }

  void seleccionarTurno(FranjaDisponibilidad? f) {
    turno = f;
    if (f != null) horario = periodo(f);
    error = null;
    notifyListeners();
  }

  void seleccionarActividad(String valor) {
    if (espacio.actividades.contains(valor)) {
      actividad = valor;
      notifyListeners();
    }
  }

  void seleccionarPeriodo(String valor) {
    horario = valor;
    final libres = turnos.where((f) => f.libre && periodo(f) == valor);
    turno = libres.isEmpty ? null : libres.first;
    error = null;
    notifyListeners();
  }

  void cambiarAsistentes(int cantidad) {
    numeroAsistentes = cantidad;
    notifyListeners();
  }

  void cambiarExtra(ServicioExtra extra, bool seleccionado) {
    if (seleccionado) {
      _extras.add(extra.nombre);
    } else {
      _extras.remove(extra.nombre);
    }
    notifyListeners();
  }

  Reserva? confirmar() {
    if (confirmada != null) return null;
    if (turno == null) {
      error = 'Selecciona un turno disponible.';
      notifyListeners();
      return null;
    }
    final resultado = reservas.crear(
      espacio: espacio,
      usuario: usuario,
      actividad: actividad,
      inicio: turno!.inicio,
      fin: turno!.fin,
      asistentes: [
        usuario.nombre,
        for (var i = 2; i <= numeroAsistentes; i++) 'Invitado $i',
      ],
      extras: extrasSeleccionados,
      fechaActual: fechaActual,
    );
    if (resultado == null) {
      error = 'El turno ya no está disponible. Elige otro horario.';
    } else {
      confirmada = resultado;
      error = null;
    }
    notifyListeners();
    return resultado;
  }

  @override
  void dispose() {
    reservas.removeListener(notifyListeners);
    super.dispose();
  }
}
