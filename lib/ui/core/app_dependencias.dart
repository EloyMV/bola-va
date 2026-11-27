import '../../data/services/datos_simulados_service.dart';
import '../../data/repositories/espacios_repository.dart';
import '../../data/repositories/usuarios_repository.dart';
import '../../data/repositories/reservas_repository.dart';
import '../../data/repositories/disponibilidad_repository.dart';
import '../../data/repositories/comentarios_repository.dart';
import '../../domain/models/espacio.dart';
import '../../domain/models/franja_disponibilidad.dart';
import 'sesion_usuario.dart';
import '../espacios/view_models/espacios_view_model.dart';
import '../espacios/view_models/detalle_espacio_view_model.dart';
import '../espacios/view_models/opiniones_view_model.dart';
import '../reservas/view_models/nueva_reserva_view_model.dart';
import '../reservas/view_models/mis_reservas_view_model.dart';
import '../perfil/view_models/perfil_view_model.dart';

/// Punto de composición: una sola fuente compartida por sesión, sin singletons.
class AppDependencias {
  AppDependencias({DateTime Function()? reloj}) {
    servicio = DatosSimuladosService(reloj: reloj);
    espaciosRepository = EspaciosRepository(servicio);
    usuariosRepository = UsuariosRepository(servicio);
    reservasRepository = ReservasRepository(
      servicio,
      espaciosRepository,
      usuariosRepository,
    );
    disponibilidadRepository = DisponibilidadRepository(reservasRepository);
    comentariosRepository = ComentariosRepository(servicio);
    espacios = EspaciosViewModel(
      espaciosRepository,
      disponibilidadRepository,
      reservasRepository,
      usuariosRepository,
    );
    reservas = MisReservasViewModel(reservasRepository);
    perfil = PerfilViewModel(
      usuariosRepository,
      espaciosRepository,
      reservasRepository,
    );
  }
  late final DatosSimuladosService servicio;
  late final EspaciosRepository espaciosRepository;
  late final UsuariosRepository usuariosRepository;
  late final ReservasRepository reservasRepository;
  late final DisponibilidadRepository disponibilidadRepository;
  late final ComentariosRepository comentariosRepository;
  final SesionUsuario sesion = SesionUsuario();
  late final EspaciosViewModel espacios;
  late final MisReservasViewModel reservas;
  late final PerfilViewModel perfil;
  DetalleEspacioViewModel crearDetalle(
    Espacio espacio, {
    FranjaDisponibilidad? turnoInicial,
  }) => DetalleEspacioViewModel(
    espacio,
    disponibilidadRepository,
    reservasRepository,
    turnoInicial: turnoInicial,
  );
  NuevaReservaViewModel crearNuevaReserva(
    Espacio espacio, {
    DateTime? fechaActual,
    FranjaDisponibilidad? turnoInicial,
    String horarioFavorito = 'Tarde',
  }) => NuevaReservaViewModel(
    espacio,
    usuariosRepository.actual,
    disponibilidadRepository,
    reservasRepository,
    fechaActual: fechaActual,
    turnoInicial: turnoInicial,
    horarioFavorito: horarioFavorito,
  );
  OpinionesViewModel crearOpiniones(Espacio espacio) => OpinionesViewModel(
    espacio,
    usuariosRepository.actual,
    comentariosRepository,
  );
  MisReservasViewModel crearMisReservas({DateTime? fechaActual}) =>
      MisReservasViewModel(reservasRepository, fechaActual: fechaActual);
  void dispose() {
    espacios.dispose();
    reservas.dispose();
    perfil.dispose();
    reservasRepository.dispose();
    comentariosRepository.dispose();
    sesion.dispose();
    servicio.dispose();
  }
}
