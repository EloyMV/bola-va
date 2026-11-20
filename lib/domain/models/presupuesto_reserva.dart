import 'servicio_contratado.dart';

/// Única regla de cálculo para el formulario y la reserva confirmada.
class PresupuestoReserva {
  PresupuestoReserva({
    required this.tarifaHoraCentimos,
    required this.inicio,
    required this.fin,
    List<ServicioContratado> extras = const [],
  }) : extras = List.unmodifiable(extras) {
    if (tarifaHoraCentimos < 0 || !fin.isAfter(inicio)) {
      throw ArgumentError(
        'La tarifa debe ser positiva y el final posterior al inicio.',
      );
    }
  }
  final int tarifaHoraCentimos;
  final DateTime inicio;
  final DateTime fin;
  final List<ServicioContratado> extras;
  Duration get duracion => fin.difference(inicio);
  int get subtotalAlquilerCentimos =>
      (tarifaHoraCentimos * duracion.inMicroseconds + 1800000000) ~/ 3600000000;
  int get subtotalExtrasCentimos =>
      extras.fold(0, (suma, extra) => suma + extra.totalCentimos);
  int get totalCentimos => subtotalAlquilerCentimos + subtotalExtrasCentimos;
}
