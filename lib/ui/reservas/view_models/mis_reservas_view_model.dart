import 'package:flutter/foundation.dart';

import '../../../domain/models/reserva.dart';
import '../../../data/repositories/reservas_repository.dart';

class MisReservasViewModel extends ChangeNotifier {
  MisReservasViewModel(this.repository, {this.fechaActual}) {
    repository.addListener(notifyListeners);
  }
  final ReservasRepository repository;
  final DateTime? fechaActual;
  List<Reserva> get reservas => repository.proximas(fechaActual: fechaActual);
  void cancelar(String id) => repository.cancelar(id);
  @override
  void dispose() {
    repository.removeListener(notifyListeners);
    super.dispose();
  }
}
