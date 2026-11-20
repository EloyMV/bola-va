import 'package:flutter/foundation.dart';

import '../../domain/models/comentario.dart';
import '../../domain/models/espacio.dart';
import '../models/comentario_dto.dart';
import '../services/datos_simulados_service.dart';

class ComentariosRepository extends ChangeNotifier {
  ComentariosRepository(this.servicio) {
    servicio.addListener(notifyListeners);
  }
  final DatosSimuladosService servicio;
  List<Comentario> obtener(Espacio espacio) => List.unmodifiable(
    servicio.obtenerComentarios(espacio.id).map((dto) => dto.toDomain()),
  );
  void agregar(Espacio espacio, Comentario comentario) => servicio
      .agregarComentario(espacio.id, ComentarioDto.fromDomain(comentario));
  @override
  void dispose() {
    servicio.removeListener(notifyListeners);
    super.dispose();
  }
}
