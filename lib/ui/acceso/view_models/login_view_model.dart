import 'package:flutter/foundation.dart';

import '../../../data/repositories/usuarios_repository.dart';
import '../../../domain/models/usuario.dart';
import '../../../domain/validaciones/reglas_acceso.dart';
import '../../core/sesion_view_model.dart';

/// Conserva los datos del acceso y consulta al usuario real del repositorio.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel(
    this._usuarios,
    this._sesion, {
    String identificadorInicial = '',
    String contrasenaInicial = '',
  }) : _identificador = identificadorInicial,
       _contrasena = contrasenaInicial,
       _identificadorInicial = identificadorInicial,
       _contrasenaInicial = contrasenaInicial;

  final UsuariosRepository _usuarios;
  final SesionViewModel _sesion;
  String _identificador;
  String _contrasena;
  String _identificadorInicial;
  String _contrasenaInicial;
  String? _error;
  String? _mensaje;
  bool _completado = false;

  String get identificador => _identificador;
  String get contrasena => _contrasena;
  String? get error => _error;
  String? get mensaje => _mensaje;
  bool get tieneCambios =>
      !_completado &&
      (_identificador != _identificadorInicial ||
          _contrasena != _contrasenaInicial);

  String? validarIdentificador(String? valor) =>
      ReglasAcceso.validarIdentificador(valor);
  String? validarContrasena(String? valor) =>
      ReglasAcceso.validarContrasenaAcceso(valor);

  void cambiarIdentificador(String valor) {
    _identificador = valor;
    _error = null;
    _mensaje = null;
    notifyListeners();
  }

  void cambiarContrasena(String valor) {
    _contrasena = valor;
    _error = null;
    _mensaje = null;
    notifyListeners();
  }

  Usuario? entrar() {
    if (_completado ||
        validarIdentificador(_identificador) != null ||
        validarContrasena(_contrasena) != null) {
      return null;
    }
    final usuario = _usuarios.autenticar(_identificador, _contrasena);
    if (usuario == null) {
      _error = 'Los datos de acceso no son correctos';
      notifyListeners();
      return null;
    }
    _sesion.iniciar(usuario);
    _completado = true;
    _error = null;
    notifyListeners();
    return usuario;
  }

  void cargarUsuario(Usuario usuario) {
    _identificador = _identificadorInicial = usuario.nombreUsuario.isEmpty
        ? usuario.correo
        : usuario.nombreUsuario;
    _contrasena = _contrasenaInicial = '';
    _error = null;
    _mensaje = 'Cuenta creada. Ya puedes iniciar sesión';
    _completado = false;
    notifyListeners();
  }

  void limpiar() {
    _identificador = _identificadorInicial = '';
    _contrasena = _contrasenaInicial = '';
    _error = null;
    _mensaje = null;
    _completado = false;
    notifyListeners();
  }
}
