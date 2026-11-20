import '../../domain/models/servicio_extra.dart';

class ServicioExtraDto {
  const ServicioExtraDto({
    required this.nombre,
    required this.icono,
    required this.precioCentimos,
  });
  final String nombre;
  final String icono;
  final int? precioCentimos;
  factory ServicioExtraDto.fromMap(Map<String, Object?> map) =>
      ServicioExtraDto(
        nombre: map['nombre'] as String,
        icono: map['icono'] as String,
        precioCentimos: map['precioCentimos'] as int?,
      );
  factory ServicioExtraDto.fromDomain(ServicioExtra value) => ServicioExtraDto(
    nombre: value.nombre,
    icono: value.icono,
    precioCentimos: value.precioCentimos,
  );
  Map<String, Object?> toMap() => {
    'nombre': nombre,
    'icono': icono,
    'precioCentimos': precioCentimos,
  };
  ServicioExtra toDomain() => ServicioExtra(
    nombre: nombre,
    icono: icono,
    precioCentimos: precioCentimos,
  );
}
