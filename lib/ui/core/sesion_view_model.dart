import 'package:flutter/foundation.dart';

import '../../data/repositories/usuarios_repository.dart';
import '../../domain/models/franja_disponibilidad.dart';
import '../../domain/models/usuario.dart';
import 'theme/app_preferencias.dart';
import 'theme/preferencias_usuario.dart';

/// Comparte la sesión de esta ejecución y el destino solicitado antes de entrar.
class SesionViewModel extends ChangeNotifier {
  SesionViewModel(this.usuarios) {
    _usuarioId = usuario?.id;
    AppPreferencias.aplicar(const PreferenciasUsuario());
    usuarios.addListener(_actualizarUsuario);
  }

  final UsuariosRepository usuarios;
  final Map<String, PreferenciasUsuario> _preferenciasPorUsuario = {};
  String? _usuarioId;
  Usuario? get usuario => usuarios.actual;
  bool get iniciada => usuario != null;
  String? destinoPendiente;
  FranjaDisponibilidad? turnoPendiente;

  void iniciar(Usuario usuario) => usuarios.iniciarSesion(usuario);

  void solicitarDestino(String destino, {FranjaDisponibilidad? turno}) {
    destinoPendiente = destino;
    turnoPendiente = turno;
  }

  void limpiarDestino() {
    destinoPendiente = null;
    turnoPendiente = null;
  }

  void cerrar() {
    limpiarDestino();
    usuarios.cerrarSesion();
  }

  void _actualizarUsuario() {
    // Un alta o una reserva puede avisar al repositorio sin cambiar la sesión.
    // En ese caso conservamos los ajustes que se están usando.
    _preferenciasPorUsuario.removeWhere(
      (id, preferencias) => usuarios.buscarPorId(id) == null,
    );
    final nuevoId = usuario?.id;
    if (nuevoId != _usuarioId) {
      final anteriorId = _usuarioId;
      if (anteriorId != null && usuarios.buscarPorId(anteriorId) != null) {
        _preferenciasPorUsuario[anteriorId] = AppPreferencias.actuales;
      }
      _usuarioId = nuevoId;
      AppPreferencias.aplicar(
        _preferenciasPorUsuario[nuevoId] ?? const PreferenciasUsuario(),
      );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    usuarios.removeListener(_actualizarUsuario);
    super.dispose();
  }
}
