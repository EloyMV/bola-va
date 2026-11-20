import '../../domain/models/servicio_contratado.dart';

class ServicioContratadoDto {
  const ServicioContratadoDto({
    required this.nombre,
    required this.icono,
    required this.precioUnitarioCentimos,
    required this.cantidad,
  });
  final String nombre;
  final String icono;
  final int precioUnitarioCentimos;
  final int cantidad;
  factory ServicioContratadoDto.fromMap(Map<String, Object?> map) =>
      ServicioContratadoDto(
        nombre: map['nombre'] as String,
        icono: map['icono'] as String,
        precioUnitarioCentimos: map['precioUnitarioCentimos'] as int,
        cantidad: map['cantidad'] as int,
      );
  factory ServicioContratadoDto.fromDomain(ServicioContratado value) =>
      ServicioContratadoDto(
        nombre: value.nombre,
        icono: value.icono,
        precioUnitarioCentimos: value.precioUnitarioCentimos,
        cantidad: value.cantidad,
      );
  Map<String, Object?> toMap() => {
    'nombre': nombre,
    'icono': icono,
    'precioUnitarioCentimos': precioUnitarioCentimos,
    'cantidad': cantidad,
  };
  ServicioContratado toDomain() => ServicioContratado(
    nombre: nombre,
    icono: icono,
    precioUnitarioCentimos: precioUnitarioCentimos,
    cantidad: cantidad,
  );
}
