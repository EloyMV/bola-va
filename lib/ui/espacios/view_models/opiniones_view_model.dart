import 'package:flutter/foundation.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/usuario.dart';
import '../../../domain/models/comentario.dart';
import '../../../data/repositories/comentarios_repository.dart';

class OpinionesViewModel extends ChangeNotifier {
  OpinionesViewModel(this.espacio, this.usuario, this.repository) {
    repository.addListener(notifyListeners);
  }
  final Espacio espacio;
  final Usuario? usuario;
  final ComentariosRepository repository;
  List<Comentario> get opiniones => repository.obtener(espacio);
  double get media => opiniones.isEmpty
      ? 0
      : opiniones.fold<int>(0, (s, c) => s + c.puntuacion) / opiniones.length;
  bool agregar(String texto, int puntuacion) {
    if (usuario == null ||
        texto.trim().isEmpty ||
        puntuacion < 1 ||
        puntuacion > 5) {
      return false;
    }
    repository.agregar(
      espacio,
      Comentario(
        autor: usuario!.nombre,
        fecha: repository.servicio.reloj(),
        texto: texto.trim(),
        puntuacion: puntuacion,
      ),
    );
    return true;
  }

  @override
  void dispose() {
    repository.removeListener(notifyListeners);
    super.dispose();
  }
}
