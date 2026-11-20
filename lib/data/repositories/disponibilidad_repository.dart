import '../../domain/models/disponibilidad_dia.dart';
import '../../domain/models/franja_disponibilidad.dart';
import 'reservas_repository.dart';

class DisponibilidadRepository {
  DisponibilidadRepository(this.reservas);
  final ReservasRepository reservas;
  List<DisponibilidadDia> disponibilidadSemana(
    String id, {
    DateTime? referencia,
  }) {
    final ahora = referencia ?? reservas.ahora();
    return [
      for (final dto in reservas.servicio.disponibilidad(id, ahora))
        DisponibilidadDia(
          fecha: DateTime.parse(dto.fecha),
          franjas: [
            for (final f in dto.toDomain().franjas)
              FranjaDisponibilidad(
                inicio: f.inicio,
                fin: f.fin,
                libre:
                    f.libre &&
                    !f.inicio.isBefore(ahora) &&
                    !reservas.haySolapamiento(id, f.inicio, f.fin),
              ),
          ],
        ),
    ];
  }
}
