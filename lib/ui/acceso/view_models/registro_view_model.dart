import 'package:flutter/foundation.dart';

import '../../../data/repositories/usuarios_repository.dart';
import '../../../domain/models/usuario.dart';
import '../../../domain/validaciones/reglas_acceso.dart';

/// El alta es local: usa el mismo repositorio que consulta el acceso.
class RegistroViewModel extends ChangeNotifier {
  RegistroViewModel(this._usuarios);

  final UsuariosRepository _usuarios;
  String _nombre = '';
  String _nombreUsuario = '';
  String _correo = '';
  String _contrasena = '';
  bool _condiciones = false;
  bool _enviando = false;
  Usuario? _creado;
  String? _error;

  String get nombre => _nombre;
  String get nombreUsuario => _nombreUsuario;
  String get correo => _correo;
  String get contrasena => _contrasena;
  bool get nombreUsuarioDisponible =>
      _nombreUsuario.trim().isNotEmpty &&
      validarNombreUsuario(_nombreUsuario) == null;
  bool get condiciones => _condiciones;
  bool get enviando => _enviando || _creado != null;
  String? get error => _error;
  bool get tieneCambios =>
      _creado == null &&
      (_nombre.isNotEmpty ||
          _nombreUsuario.isNotEmpty ||
          _correo.isNotEmpty ||
          _contrasena.isNotEmpty ||
          _condiciones);

  String? validarNombre(String? valor) => ReglasAcceso.validarNombre(valor);
  String? validarNombreUsuario(String? valor) {
    final formato = ReglasAcceso.validarNombreUsuario(valor);
    if (formato != null) return formato;
    return _usuarios.nombreUsuarioRegistrado(valor!)
        ? 'Este nombre de usuario ya está registrado'
        : null;
  }

  String? validarContrasena(String? valor) =>
      ReglasAcceso.validarContrasena(valor);

  String? validarCorreo(String? valor) {
    final formato = ReglasAcceso.validarCorreo(valor);
    if (formato != null) return formato;
    return _usuarios.correoRegistrado(ReglasAcceso.normalizarCorreo(valor!))
        ? 'Este correo ya está registrado'
        : null;
  }

  String? validarCondiciones(bool? valor) => valor == true
      ? null
      : 'Debes aceptar las condiciones para crear la cuenta';

  void _avisar() {
    _error = null;
    notifyListeners();
  }

  void cambiarNombre(String valor) {
    _nombre = valor;
    _avisar();
  }

  void cambiarCorreo(String valor) {
    _correo = valor;
    _avisar();
  }

  void cambiarNombreUsuario(String valor) {
    _nombreUsuario = valor;
    _avisar();
  }

  void cambiarContrasena(String valor) {
    _contrasena = valor;
    _avisar();
  }

  void cambiarCondiciones(bool valor) {
    _condiciones = valor;
    _avisar();
  }

  Usuario? registrar() {
    if (enviando ||
        validarNombre(_nombre) != null ||
        validarNombreUsuario(_nombreUsuario) != null ||
        validarCorreo(_correo) != null ||
        validarContrasena(_contrasena) != null ||
        validarCondiciones(_condiciones) != null) {
      return null;
    }
    _enviando = true;
    notifyListeners();
    final usuario = _usuarios.registrar(
      nombre: _nombre.trim(),
      nombreUsuario: ReglasAcceso.normalizarNombreUsuario(_nombreUsuario),
      correo: ReglasAcceso.normalizarCorreo(_correo),
      contrasena: _contrasena,
    );
    _enviando = false;
    if (usuario == null) {
      _error =
          validarNombreUsuario(_nombreUsuario) ??
          validarCorreo(_correo) ??
          'No se ha podido crear la cuenta. Revisa los datos';
    } else {
      _creado = usuario;
      _error = null;
    }
    notifyListeners();
    return usuario;
  }

  void limpiar() {
    _nombre = '';
    _nombreUsuario = '';
    _correo = '';
    _contrasena = '';
    _condiciones = false;
    _enviando = false;
    _creado = null;
    _error = null;
    notifyListeners();
  }
}
