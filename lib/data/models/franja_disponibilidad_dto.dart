import '../../domain/models/franja_disponibilidad.dart';

class FranjaDisponibilidadDto {
  const FranjaDisponibilidadDto({
    required this.inicio,
    required this.fin,
    required this.libre,
  });
  final String inicio;
  final String fin;
  final bool libre;
  factory FranjaDisponibilidadDto.fromMap(Map<String, Object?> map) =>
      FranjaDisponibilidadDto(
        inicio: map['inicio'] as String,
        fin: map['fin'] as String,
        libre: map['libre'] as bool,
      );
  factory FranjaDisponibilidadDto.fromDomain(FranjaDisponibilidad value) =>
      FranjaDisponibilidadDto(
        inicio: value.inicio.toIso8601String(),
        fin: value.fin.toIso8601String(),
        libre: value.libre,
      );
  Map<String, Object?> toMap() => {
    'inicio': inicio,
    'fin': fin,
    'libre': libre,
  };
  FranjaDisponibilidad toDomain() => FranjaDisponibilidad(
    inicio: DateTime.parse(inicio),
    fin: DateTime.parse(fin),
    libre: libre,
  );
}
