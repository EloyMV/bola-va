import 'package:flutter/foundation.dart';

import '../../../domain/models/usuario.dart';
import '../../core/sesion_view_model.dart';
import '../../../data/repositories/espacios_repository.dart';
import '../../../data/repositories/reservas_repository.dart';

class PerfilViewModel extends ChangeNotifier {
  PerfilViewModel(this.sesion, this.espacios, this.reservas) {
    reservas.addListener(notifyListeners);
    sesion.addListener(notifyListeners);
  }
  final SesionViewModel sesion;
  final EspaciosRepository espacios;
  final ReservasRepository reservas;
  Usuario? get usuario => sesion.usuario;
  int get cantidadPistas => espacios.todos.length;
  int get cantidadReservas => reservas.proximas().length;
  @override
  void dispose() {
    reservas.removeListener(notifyListeners);
    sesion.removeListener(notifyListeners);
    super.dispose();
  }
}
