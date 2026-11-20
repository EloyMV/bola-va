import '../../domain/models/disponibilidad_dia.dart';
import 'franja_disponibilidad_dto.dart';

class DisponibilidadDiaDto {
  const DisponibilidadDiaDto({required this.fecha, required this.franjas});
  final String fecha;
  final List<FranjaDisponibilidadDto> franjas;
  factory DisponibilidadDiaDto.fromMap(Map<String, Object?> map) =>
      DisponibilidadDiaDto(
        fecha: map['fecha'] as String,
        franjas: (map['franjas'] as List)
            .map(
              (item) => FranjaDisponibilidadDto.fromMap(
                Map<String, Object?>.from(item as Map),
              ),
            )
            .toList(),
      );
  factory DisponibilidadDiaDto.fromDomain(DisponibilidadDia value) =>
      DisponibilidadDiaDto(
        fecha: value.fecha.toIso8601String(),
        franjas: value.franjas.map(FranjaDisponibilidadDto.fromDomain).toList(),
      );
  Map<String, Object?> toMap() => {
    'fecha': fecha,
    'franjas': franjas.map((item) => item.toMap()).toList(),
  };
  DisponibilidadDia toDomain() => DisponibilidadDia(
    fecha: DateTime.parse(fecha),
    franjas: List.unmodifiable(franjas.map((item) => item.toDomain())),
  );
}
