import '../../domain/models/usuario.dart';

class UsuarioDto {
  const UsuarioDto({
    required this.id,
    String? nombreUsuario,
    required this.nombre,
    required this.correo,
    required this.iniciales,
  }) : nombreUsuario = nombreUsuario ?? id;
  final String id;
  final String nombreUsuario;
  final String nombre;
  final String correo;
  final String iniciales;
  factory UsuarioDto.fromMap(Map<String, Object?> map) => UsuarioDto(
    id: map['id'] as String,
    nombreUsuario: map['nombreUsuario'] as String? ?? map['id'] as String,
    nombre: map['nombre'] as String,
    correo: map['correo'] as String,
    iniciales: map['iniciales'] as String,
  );
  factory UsuarioDto.fromDomain(Usuario value) => UsuarioDto(
    id: value.id,
    nombreUsuario: value.nombreUsuario,
    nombre: value.nombre,
    correo: value.correo,
    iniciales: value.iniciales,
  );
  Map<String, Object?> toMap() => {
    'id': id,
    'nombreUsuario': nombreUsuario,
    'nombre': nombre,
    'correo': correo,
    'iniciales': iniciales,
  };
  Usuario toDomain() => Usuario(
    id: id,
    nombreUsuario: nombreUsuario,
    nombre: nombre,
    correo: correo,
    iniciales: iniciales,
  );
}
