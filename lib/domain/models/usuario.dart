/// Información pública del usuario. Las contraseñas no forman parte del modelo.
class Usuario {
  const Usuario({
    this.id = 'alex',
    String? nombreUsuario,
    required this.nombre,
    required this.correo,
    required this.iniciales,
  }) : nombreUsuario = nombreUsuario ?? id;

  final String nombre;
  final String id;
  final String nombreUsuario;
  final String correo;
  final String iniciales;
}
