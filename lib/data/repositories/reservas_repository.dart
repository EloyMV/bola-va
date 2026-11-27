import 'package:flutter/foundation.dart';

import '../../domain/models/espacio.dart';
import '../../domain/models/reserva.dart';
import '../../domain/models/servicio_extra.dart';
import '../../domain/models/servicio_contratado.dart';
import '../../domain/models/usuario.dart';
import '../models/reserva_dto.dart';
import '../services/datos_simulados_service.dart';
import 'espacios_repository.dart';
import 'usuarios_repository.dart';

class ReservasRepository extends ChangeNotifier {
  ReservasRepository(this.servicio, this.espacios, this.usuarios) {
    servicio.addListener(notifyListeners);
  }
  final DatosSimuladosService servicio;
  final EspaciosRepository espacios;
  final UsuariosRepository usuarios;
  DateTime ahora() => servicio.reloj();
  List<Reserva> get todas {
    final usuario = usuarios.actual;
    return List.unmodifiable(
      servicio
          .obtenerReservas()
          .where((dto) => dto.usuarioId == usuario.id)
          .map(
            (dto) => dto.toDomain(
              espacio: espacios.buscar(dto.espacioId)!,
              usuario: usuario,
            ),
          ),
    );
  }

  /// Devuelve solo reservas que pertenecen a la cuenta de demostración activa.
  Reserva? buscarPropia(String id) {
    final usuario = usuarios.actual;
    for (final dto in servicio.obtenerReservas()) {
      if (dto.id != id || dto.usuarioId != usuario.id) continue;
      final espacio = espacios.buscar(dto.espacioId);
      if (espacio == null) return null;
      return dto.toDomain(espacio: espacio, usuario: usuario);
    }
    return null;
  }

  List<Reserva> proximas({DateTime? fechaActual}) {
    final ahora = fechaActual ?? this.ahora();
    return todas
        .where(
          (r) =>
              r.estado != EstadoReserva.cancelada &&
              !r.inicio.isBefore(DateTime(ahora.year, ahora.month, ahora.day)),
        )
        .toList()
      ..sort((a, b) => a.inicio.compareTo(b.inicio));
  }

  bool haySolapamiento(String id, DateTime inicio, DateTime fin) => todas.any(
    (r) =>
        r.espacio.id == id &&
        r.estado != EstadoReserva.cancelada &&
        inicio.isBefore(r.fin) &&
        fin.isAfter(r.inicio),
  );
  bool estaLibre(String id, DateTime inicio, DateTime fin) {
    if (!fin.isAfter(inicio) || espacios.buscar(id) == null) return false;
    final dia = servicio.disponibilidad(id, inicio).first.toDomain();
    return dia.franjas.any(
          (f) => f.libre && !inicio.isBefore(f.inicio) && !fin.isAfter(f.fin),
        ) &&
        !haySolapamiento(id, inicio, fin);
  }

  Reserva? crear({
    required Espacio espacio,
    required Usuario usuario,
    required String actividad,
    required DateTime inicio,
    required DateTime fin,
    required List<String> asistentes,
    List<ServicioExtra> extras = const [],
    DateTime? fechaActual,
  }) {
    final pista = espacios.buscar(espacio.id);
    if (pista == null ||
        usuario.id != usuarios.actual.id ||
        !pista.actividades.contains(actividad) ||
        asistentes.isEmpty ||
        asistentes.length > pista.capacidad ||
        asistentes.any((a) => a.trim().isEmpty) ||
        inicio.isBefore(fechaActual ?? ahora()) ||
        !estaLibre(pista.id, inicio, fin)) {
      return null;
    }
    final nombres = extras.map((e) => e.nombre).toSet();
    final elegidos = pista.servicios
        .where((e) => e.precioCentimos != null && nombres.contains(e.nombre))
        .toList();
    if (elegidos.length != nombres.length) return null;
    final reserva = Reserva(
      id: servicio.siguienteId(),
      espacio: pista,
      usuario: usuarios.actual,
      actividad: actividad,
      inicio: inicio,
      fin: fin,
      asistentes: asistentes,
      extras: elegidos.map(ServicioContratado.desdeExtra).toList(),
    );
    servicio.guardarReserva(ReservaDto.fromDomain(reserva));
    return reserva;
  }

  void cancelar(String id) {
    for (final reserva in todas) {
      if (reserva.id == id && reserva.estado != EstadoReserva.cancelada) {
        servicio.guardarReserva(
          ReservaDto.fromDomain(reserva.conEstado(EstadoReserva.cancelada)),
        );
        return;
      }
    }
  }

  void restablecer() => servicio.restablecer();
  @override
  void dispose() {
    servicio.removeListener(notifyListeners);
    super.dispose();
  }
}
