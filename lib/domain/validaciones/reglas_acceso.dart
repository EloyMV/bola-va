/// Reglas comunes de los formularios y del repositorio de usuarios.
abstract final class ReglasAcceso {
  static String normalizarCorreo(String correo) => correo.trim().toLowerCase();

  static String normalizarNombreUsuario(String nombreUsuario) =>
      nombreUsuario.trim().toLowerCase();

  static String? validarNombreUsuario(String? nombreUsuario) {
    final valor = (nombreUsuario ?? '').trim();
    if (valor.isEmpty) return 'Introduce tu nombre de usuario';
    if (valor.length < 3 || valor.length > 20) {
      return 'El nombre de usuario debe tener entre 3 y 20 caracteres';
    }
    return RegExp(r'^[a-zA-Z0-9._]+$').hasMatch(valor)
        ? null
        : 'Usa solo letras, números, puntos o guiones bajos, sin espacios';
  }

  static String? validarIdentificador(String? identificador) {
    final valor = (identificador ?? '').trim();
    if (valor.isEmpty) {
      return 'Introduce tu nombre de usuario o correo electrónico';
    }
    return valor.contains('@')
        ? validarCorreo(valor)
        : validarNombreUsuario(valor);
  }

  static String? validarContrasena(String? contrasena) {
    final valor = contrasena ?? '';
    if (valor.trim().isEmpty) return 'Introduce tu contraseña';
    return valor.length >= 6
        ? null
        : 'La contraseña debe tener al menos 6 caracteres';
  }

  static String? validarContrasenaAcceso(String? contrasena) {
    final valor = contrasena ?? '';
    return valor.trim().isEmpty ? 'Introduce tu contraseña' : null;
  }

  static String? validarNombre(String? nombre) =>
      (nombre ?? '').trim().isEmpty ? 'Introduce tu nombre y apellidos' : null;

  static String? validarCorreo(String? correo) {
    final valor = (correo ?? '').trim();
    if (valor.isEmpty) return 'Introduce tu correo electrónico';
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(valor)
        ? null
        : 'Introduce un correo con formato nombre@dominio.ext';
  }
}
