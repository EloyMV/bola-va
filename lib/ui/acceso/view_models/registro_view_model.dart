import 'package:flutter/foundation.dart';

import '../../../data/repositories/usuarios_repository.dart';
import '../../../domain/models/usuario.dart';
import '../../../domain/validaciones/reglas_acceso.dart';

/// El alta es local: usa el mismo repositorio que consulta el acceso.
class RegistroViewModel extends ChangeNotifier {
  RegistroViewModel(this._usuarios);

  final UsuariosRepository _usuarios;
  String _nombre = '';
  String _correo = '';
  String _confirmacionCorreo = '';
  bool _condiciones = false;
  bool _enviando = false;
  Usuario? _creado;
  String? _error;

  String get nombre => _nombre;
  String get correo => _correo;
  String get confirmacionCorreo => _confirmacionCorreo;
  bool get condiciones => _condiciones;
  bool get enviando => _enviando || _creado != null;
  String? get error => _error;
  bool get tieneCambios =>
      _creado == null &&
      (_nombre.isNotEmpty ||
          _correo.isNotEmpty ||
          _confirmacionCorreo.isNotEmpty ||
          _condiciones);

  String? validarNombre(String? valor) => ReglasAcceso.validarNombre(valor);
  String? validarCorreo(String? valor) {
    final formato = ReglasAcceso.validarCorreo(valor);
    if (formato != null) return formato;
    return _usuarios.correoRegistrado(ReglasAcceso.normalizarCorreo(valor!))
        ? 'Este correo ya está registrado'
        : null;
  }

  String? validarConfirmacion(String? valor) {
    if ((valor ?? '').trim().isEmpty) return 'Confirma el correo electrónico';
    return ReglasAcceso.normalizarCorreo(valor!) ==
            ReglasAcceso.normalizarCorreo(_correo)
        ? null
        : 'Los correos no coinciden';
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

  void cambiarConfirmacionCorreo(String valor) {
    _confirmacionCorreo = valor;
    _avisar();
  }

  void cambiarCondiciones(bool valor) {
    _condiciones = valor;
    _avisar();
  }

  Usuario? registrar() {
    if (enviando ||
        validarNombre(_nombre) != null ||
        validarCorreo(_correo) != null ||
        validarConfirmacion(_confirmacionCorreo) != null ||
        validarCondiciones(_condiciones) != null) {
      return null;
    }
    _enviando = true;
    notifyListeners();
    final usuario = _usuarios.registrar(
      nombre: _nombre.trim(),
      correo: ReglasAcceso.normalizarCorreo(_correo),
    );
    _enviando = false;
    if (usuario == null) {
      _error = 'Este correo ya está registrado';
    } else {
      _creado = usuario;
      _error = null;
    }
    notifyListeners();
    return usuario;
  }

  void limpiar() {
    _nombre = '';
    _correo = '';
    _confirmacionCorreo = '';
    _condiciones = false;
    _enviando = false;
    _creado = null;
    _error = null;
    notifyListeners();
  }
}
