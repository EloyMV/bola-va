import '../../domain/models/espacio.dart';
import '../services/datos_simulados_service.dart';

class EspaciosRepository {
  EspaciosRepository(this.servicio);
  final DatosSimuladosService servicio;
  List<Espacio> get todos => List.unmodifiable(
    servicio.obtenerEspacios().map((dto) => dto.toDomain()),
  );
  Espacio? buscar(String id) {
    for (final espacio in todos) {
      if (espacio.id == id) return espacio;
    }
    return null;
  }
}
