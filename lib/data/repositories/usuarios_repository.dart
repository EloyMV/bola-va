import '../../domain/models/usuario.dart';
import '../services/datos_simulados_service.dart';

class UsuariosRepository {
  UsuariosRepository(this.servicio);
  final DatosSimuladosService servicio;
  Usuario get actual => servicio.obtenerUsuario().toDomain();
}
