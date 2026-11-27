import 'package:flutter/foundation.dart';

import '../../data/repositories/usuarios_repository.dart';
import '../../domain/models/franja_disponibilidad.dart';
import '../../domain/models/usuario.dart';

/// Comparte la sesión de esta ejecución y el destino solicitado antes de entrar.
class SesionViewModel extends ChangeNotifier {
  SesionViewModel(this.usuarios) {
    usuarios.addListener(notifyListeners);
  }

  final UsuariosRepository usuarios;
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

  @override
  void dispose() {
    usuarios.removeListener(notifyListeners);
    super.dispose();
  }
}
