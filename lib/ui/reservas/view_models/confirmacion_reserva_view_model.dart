import 'package:flutter/foundation.dart';

import '../../../data/repositories/reservas_repository.dart';
import '../../../domain/models/reserva.dart';

/// Solo permite consultar reservas propias de la sesión actual.
class ConfirmacionReservaViewModel extends ChangeNotifier {
  ConfirmacionReservaViewModel(this.repository, {required this.reservaId}) {
    repository.addListener(notifyListeners);
    repository.usuarios.addListener(notifyListeners);
  }
  final ReservasRepository repository;
  final String reservaId;
  Reserva? get reserva => repository.buscarPropia(reservaId);

  @override
  void dispose() {
    repository.removeListener(notifyListeners);
    repository.usuarios.removeListener(notifyListeners);
    super.dispose();
  }
}
