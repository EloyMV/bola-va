import 'package:flutter/foundation.dart';

import '../../domain/models/usuario.dart';
import '../../domain/validaciones/reglas_acceso.dart';
import '../models/usuario_dto.dart';
import '../services/datos_simulados_service.dart';

/// Catálogo de usuarios registrados. La sesión pertenece a presentación.
class UsuariosRepository extends ChangeNotifier {
  UsuariosRepository(this.servicio) {
    servicio.addListener(_actualizar);
  }

  final DatosSimuladosService servicio;
  List<Usuario> get todos => List.unmodifiable(
    servicio.obtenerUsuarios().map((dto) => dto.toDomain()),
  );
  Usuario get inicial => todos.first;

  Usuario? buscarPorId(String id) {
    for (final usuario in todos) {
      if (usuario.id == id) return usuario;
    }
    return null;
  }

  Usuario? buscarUsuario(String nombre, String correo) {
    final nombreBuscado = nombre.trim().toLowerCase();
    final correoBuscado = ReglasAcceso.normalizarCorreo(correo);
    for (final usuario in todos) {
      if (usuario.nombre.trim().toLowerCase() == nombreBuscado &&
          ReglasAcceso.normalizarCorreo(usuario.correo) == correoBuscado) {
        return usuario;
      }
    }
    return null;
  }

  bool correoRegistrado(String correo) => todos.any(
    (u) =>
        ReglasAcceso.normalizarCorreo(u.correo) ==
        ReglasAcceso.normalizarCorreo(correo),
  );

  bool nombreUsuarioRegistrado(String nombreUsuario) => todos.any(
    (usuario) =>
        ReglasAcceso.normalizarNombreUsuario(usuario.nombreUsuario) ==
        ReglasAcceso.normalizarNombreUsuario(nombreUsuario),
  );

  Usuario? buscarPorIdentificador(String identificador) {
    final valor = identificador.trim().toLowerCase();
    for (final usuario in todos) {
      if (ReglasAcceso.normalizarNombreUsuario(usuario.nombreUsuario) ==
              valor ||
          ReglasAcceso.normalizarCorreo(usuario.correo) == valor) {
        return usuario;
      }
    }
    return null;
  }

  Usuario? autenticar(String identificador, String contrasena) {
    final usuario = buscarPorIdentificador(identificador);
    return usuario != null &&
            servicio.comprobarContrasena(usuario.id, contrasena)
        ? usuario
        : null;
  }

  Usuario? registrar({
    required String nombre,
    required String nombreUsuario,
    required String correo,
    required String contrasena,
  }) {
    if (ReglasAcceso.validarNombre(nombre) != null ||
        ReglasAcceso.validarNombreUsuario(nombreUsuario) != null ||
        ReglasAcceso.validarCorreo(correo) != null ||
        ReglasAcceso.validarContrasena(contrasena) != null ||
        nombreUsuarioRegistrado(nombreUsuario) ||
        correoRegistrado(correo)) {
      return null;
    }
    final nombreLimpio = nombre.trim();
    final palabras = nombreLimpio.split(RegExp(r'\s+'));
    final usuario = Usuario(
      id: servicio.siguienteUsuarioId(),
      nombreUsuario: ReglasAcceso.normalizarNombreUsuario(nombreUsuario),
      nombre: nombreLimpio,
      correo: ReglasAcceso.normalizarCorreo(correo),
      iniciales: palabras
          .take(2)
          .map((p) => p.substring(0, 1))
          .join()
          .toUpperCase(),
    );
    servicio.guardarUsuario(
      UsuarioDto.fromDomain(usuario),
      contrasena: contrasena,
    );
    return usuario;
  }

  void _actualizar() {
    notifyListeners();
  }

  @override
  void dispose() {
    servicio.removeListener(_actualizar);
    super.dispose();
  }
}
