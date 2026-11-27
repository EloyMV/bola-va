import 'package:flutter/foundation.dart';

import '../../domain/models/usuario.dart';

/// Estado de acceso temporal para la cuenta fija de demostración.
class SesionUsuario extends ChangeNotifier {
  Usuario? _usuarioActual;
  bool _bloquearRetornoTrasCierre = false;

  Usuario? get usuarioActual => _usuarioActual;
  bool get iniciada => _usuarioActual != null;
  bool get bloquearRetornoTrasCierre => _bloquearRetornoTrasCierre;

  void iniciar(Usuario usuario) {
    _usuarioActual = usuario;
    _bloquearRetornoTrasCierre = false;
    notifyListeners();
  }

  void cerrar() {
    _usuarioActual = null;
    _bloquearRetornoTrasCierre = true;
    notifyListeners();
  }
}
