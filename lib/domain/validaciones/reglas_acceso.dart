/// Reglas comunes de los formularios y del repositorio de usuarios.
abstract final class ReglasAcceso {
  static String normalizarCorreo(String correo) => correo.trim().toLowerCase();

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
