import '../../domain/models/contacto_local.dart';

class ContactoLocalDto {
  const ContactoLocalDto({
    required this.nombre,
    required this.telefono,
    required this.correo,
  });
  final String nombre;
  final String telefono;
  final String correo;
  factory ContactoLocalDto.fromMap(Map<String, Object?> map) =>
      ContactoLocalDto(
        nombre: map['nombre'] as String,
        telefono: map['telefono'] as String,
        correo: map['correo'] as String,
      );
  factory ContactoLocalDto.fromDomain(ContactoLocal value) => ContactoLocalDto(
    nombre: value.nombre,
    telefono: value.telefono,
    correo: value.correo,
  );
  Map<String, Object?> toMap() => {
    'nombre': nombre,
    'telefono': telefono,
    'correo': correo,
  };
  ContactoLocal toDomain() =>
      ContactoLocal(nombre: nombre, telefono: telefono, correo: correo);
}
