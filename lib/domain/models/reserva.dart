import 'espacio.dart';
import 'usuario.dart';
import 'presupuesto_reserva.dart';

enum EstadoReserva { confirmada, pendiente, cancelada }

/// Una reserva mantiene juntos el turno, los asistentes y su precio.
class Reserva extends PresupuestoReserva {
  Reserva({
    required this.id,
    required this.espacio,
    required this.usuario,
    required this.actividad,
    required super.inicio,
    required super.fin,
    required List<String> asistentes,
    super.extras,
    int? tarifaHoraCentimos,
    this.estado = EstadoReserva.confirmada,
  }) : asistentes = List.unmodifiable(asistentes),
       super(
         tarifaHoraCentimos: tarifaHoraCentimos ?? espacio.tarifaHoraCentimos,
       );

  final String id;
  final Espacio espacio;
  final Usuario usuario;
  final String actividad;
  final List<String> asistentes;
  final EstadoReserva estado;

  Reserva conEstado(EstadoReserva nuevoEstado) => Reserva(
    id: id,
    espacio: espacio,
    usuario: usuario,
    actividad: actividad,
    tarifaHoraCentimos: tarifaHoraCentimos,
    inicio: inicio,
    fin: fin,
    asistentes: asistentes,
    extras: extras,
    estado: nuevoEstado,
  );
}
