import '../models/espacio.dart';
import '../models/servicio_extra.dart';

/// Reglas compartidas por el formulario y el guardado de una nueva reserva.
abstract final class ReglasReserva {
  static Map<String, String> validar({
    required Espacio espacio,
    required String actividad,
    required DateTime? inicio,
    required DateTime? fin,
    required String asistentes,
    required List<ServicioExtra> extras,
    required DateTime ahora,
  }) {
    final errores = <String, String>{};
    if (!espacio.actividades.contains(actividad)) {
      errores['actividad'] = 'Selecciona una actividad de este espacio.';
    }
    final cantidad = int.tryParse(asistentes.trim());
    if (!RegExp(r'^\d+$').hasMatch(asistentes.trim()) ||
        cantidad == null ||
        cantidad < 1 ||
        cantidad > espacio.capacidad) {
      errores['asistentes'] =
          'Introduce un número entero entre 1 y ${espacio.capacidad}.';
    }
    if (inicio == null) {
      errores['fecha'] = 'Selecciona la fecha de la reserva.';
      errores['inicio'] = 'Selecciona la hora de inicio.';
    } else if (!esHoraEnPunto(inicio)) {
      errores['inicio'] = 'El inicio debe ser una hora en punto.';
    } else if (!inicio.isAfter(ahora)) {
      errores['inicio'] = 'El inicio debe ser posterior al momento actual.';
    }
    if (fin == null) {
      errores['fin'] = 'Selecciona la hora de fin.';
    } else if (!esHoraEnPunto(fin)) {
      errores['fin'] = 'El fin debe ser una hora en punto.';
    }
    if (inicio != null && fin != null) {
      if (!mismoDia(inicio, fin)) {
        errores['fecha'] = 'El inicio y el fin deben ser del mismo día.';
      }
      if (!fin.isAfter(inicio) ||
          fin.difference(inicio) < const Duration(hours: 1)) {
        errores['fin'] = 'La reserva debe durar al menos una hora completa.';
      }
    }
    final nombres = <String>{};
    for (final extra in extras) {
      if (!nombres.add(extra.nombre)) {
        errores['extras'] = 'Cada extra se puede seleccionar una sola vez.';
        break;
      }
      if (!espacio.servicios.any(
        (ofrecido) =>
            ofrecido.nombre == extra.nombre &&
            ofrecido.precioCentimos != null &&
            ofrecido.precioCentimos! >= 0,
      )) {
        errores['extras'] =
            'El extra «${extra.nombre}» no está disponible en este espacio.';
        break;
      }
    }
    return errores;
  }

  static bool mismoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool esHoraEnPunto(DateTime fecha) =>
      fecha.minute == 0 &&
      fecha.second == 0 &&
      fecha.millisecond == 0 &&
      fecha.microsecond == 0;

  /// Después de validar, toma siempre los precios originales del catálogo.
  static List<ServicioExtra> extrasCanonicos(
    Espacio espacio,
    List<ServicioExtra> elegidos,
  ) => [
    for (final extra in elegidos)
      espacio.servicios.firstWhere(
        (ofrecido) => ofrecido.nombre == extra.nombre,
      ),
  ];
}
