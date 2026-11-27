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
    String nombreInicial = '',
    String correoInicial = '',
  }) : _nombre = nombreInicial,
       _correo = correoInicial,
       _nombreInicial = nombreInicial,
       _correoInicial = correoInicial;

  final UsuariosRepository _usuarios;
  final SesionViewModel _sesion;
  String _nombre;
  String _correo;
  String _nombreInicial;
  String _correoInicial;
  String? _error;
  String? _mensaje;
  bool _completado = false;

  String get nombre => _nombre;
  String get correo => _correo;
  String? get error => _error;
  String? get mensaje => _mensaje;
  bool get tieneCambios =>
      !_completado && (_nombre != _nombreInicial || _correo != _correoInicial);

  String? validarNombre(String? valor) => ReglasAcceso.validarNombre(valor);
  String? validarCorreo(String? valor) => ReglasAcceso.validarCorreo(valor);

  void cambiarNombre(String valor) {
    _nombre = valor;
    _error = null;
    _mensaje = null;
    notifyListeners();
  }

  void cambiarCorreo(String valor) {
    _correo = valor;
    _error = null;
    _mensaje = null;
    notifyListeners();
  }

  Usuario? entrar() {
    if (_completado ||
        validarNombre(_nombre) != null ||
        validarCorreo(_correo) != null) {
      return null;
    }
    final usuario = _usuarios.buscarUsuario(
      _nombre.trim(),
      ReglasAcceso.normalizarCorreo(_correo),
    );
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
    _nombre = _nombreInicial = usuario.nombre;
    _correo = _correoInicial = usuario.correo;
    _error = null;
    _mensaje = 'Cuenta creada. Ya puedes iniciar sesión';
    _completado = false;
    notifyListeners();
  }

  void limpiar() {
    _nombre = _nombreInicial = '';
    _correo = _correoInicial = '';
    _error = null;
    _mensaje = null;
    _completado = false;
    notifyListeners();
  }
}
