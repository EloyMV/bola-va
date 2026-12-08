import 'package:flutter/foundation.dart';

import '../../data/repositories/usuarios_repository.dart';
import '../../domain/models/franja_disponibilidad.dart';
import '../../domain/models/usuario.dart';
import 'theme/app_preferencias.dart';
import 'theme/preferencias_usuario.dart';

/// Comparte la sesión de esta ejecución y el destino solicitado antes de entrar.
class SesionViewModel extends ChangeNotifier {
  SesionViewModel(this._usuarios) {
    _usuarios.addListener(_actualizarUsuario);
  }

  final UsuariosRepository _usuarios;
  final AppPreferencias preferencias = AppPreferencias();
  final Map<String, PreferenciasUsuario> _preferenciasPorUsuario = {};
  String? _usuarioId;
  bool _bloquearRetornoTrasCierre = false;
  Usuario? get usuario =>
      _usuarioId == null ? null : _usuarios.buscarPorId(_usuarioId!);
  bool get iniciada => usuario != null;
  bool get bloquearRetornoTrasCierre => _bloquearRetornoTrasCierre;
  String? _destinoPendiente;
  FranjaDisponibilidad? _turnoPendiente;
  String? get destinoPendiente => _destinoPendiente;
  FranjaDisponibilidad? get turnoPendiente => _turnoPendiente;

  bool iniciar(Usuario candidato) {
    final registrado = _usuarios.buscarPorId(candidato.id);
    if (registrado == null ||
        registrado.nombre != candidato.nombre ||
        registrado.correo != candidato.correo ||
        registrado.nombreUsuario != candidato.nombreUsuario) {
      return false;
    }
    if (_usuarioId != registrado.id) {
      _guardarPreferencias();
      _usuarioId = registrado.id;
      preferencias.aplicar(
        _preferenciasPorUsuario[registrado.id] ?? const PreferenciasUsuario(),
      );
      _bloquearRetornoTrasCierre = false;
      notifyListeners();
    }
    return true;
  }

  void solicitarDestino(String destino, {FranjaDisponibilidad? turno}) {
    _bloquearRetornoTrasCierre = false;
    _destinoPendiente = destino;
    _turnoPendiente = turno;
  }

  void limpiarDestino() {
    _destinoPendiente = null;
    _turnoPendiente = null;
  }

  void cerrar() {
    _guardarPreferencias();
    _usuarioId = null;
    _bloquearRetornoTrasCierre = true;
    limpiarDestino();
    preferencias.aplicar(const PreferenciasUsuario());
    notifyListeners();
  }

  void _guardarPreferencias() {
    final id = _usuarioId;
    if (id != null && _usuarios.buscarPorId(id) != null) {
      _preferenciasPorUsuario[id] = preferencias.actuales;
    }
  }

  void _actualizarUsuario() {
    _preferenciasPorUsuario.removeWhere(
      (id, preferencias) => _usuarios.buscarPorId(id) == null,
    );
    if (_usuarioId != null && usuario == null) cerrar();
  }

  @override
  void dispose() {
    _usuarios.removeListener(_actualizarUsuario);
    preferencias.dispose();
    super.dispose();
  }
}
