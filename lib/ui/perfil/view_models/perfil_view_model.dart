import 'package:flutter/foundation.dart';

import '../../../domain/models/usuario.dart';
import '../../../data/repositories/usuarios_repository.dart';
import '../../../data/repositories/espacios_repository.dart';
import '../../../data/repositories/reservas_repository.dart';

class PerfilViewModel extends ChangeNotifier {
  PerfilViewModel(this.usuarios, this.espacios, this.reservas) {
    reservas.addListener(notifyListeners);
    usuarios.addListener(notifyListeners);
  }
  final UsuariosRepository usuarios;
  final EspaciosRepository espacios;
  final ReservasRepository reservas;
  Usuario? get usuario => usuarios.actual;
  int get cantidadPistas => espacios.todos.length;
  int get cantidadReservas => reservas.proximas().length;
  @override
  void dispose() {
    reservas.removeListener(notifyListeners);
    usuarios.removeListener(notifyListeners);
    super.dispose();
  }
}
