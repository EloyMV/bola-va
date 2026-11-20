import '../../domain/models/usuario.dart';

class UsuarioDto {
  const UsuarioDto({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.iniciales,
  });
  final String id;
  final String nombre;
  final String correo;
  final String iniciales;
  factory UsuarioDto.fromMap(Map<String, Object?> map) => UsuarioDto(
    id: map['id'] as String,
    nombre: map['nombre'] as String,
    correo: map['correo'] as String,
    iniciales: map['iniciales'] as String,
  );
  factory UsuarioDto.fromDomain(Usuario value) => UsuarioDto(
    id: value.id,
    nombre: value.nombre,
    correo: value.correo,
    iniciales: value.iniciales,
  );
  Map<String, Object?> toMap() => {
    'id': id,
    'nombre': nombre,
    'correo': correo,
    'iniciales': iniciales,
  };
  Usuario toDomain() =>
      Usuario(id: id, nombre: nombre, correo: correo, iniciales: iniciales);
}
