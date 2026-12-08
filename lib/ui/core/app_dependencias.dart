import '../../data/services/datos_simulados_service.dart';
import '../../data/repositories/espacios_repository.dart';
import '../../data/repositories/usuarios_repository.dart';
import '../../data/repositories/reservas_repository.dart';
import '../../data/repositories/disponibilidad_repository.dart';
import '../../data/repositories/comentarios_repository.dart';
import '../../domain/models/espacio.dart';
import '../../domain/models/franja_disponibilidad.dart';
import '../espacios/view_models/espacios_view_model.dart';
import '../espacios/view_models/detalle_espacio_view_model.dart';
import '../espacios/view_models/opiniones_view_model.dart';
import '../reservas/view_models/nueva_reserva_view_model.dart';
import '../reservas/view_models/mis_reservas_view_model.dart';
import '../reservas/view_models/confirmacion_reserva_view_model.dart';
import '../perfil/view_models/perfil_view_model.dart';
import '../acceso/view_models/login_view_model.dart';
import '../acceso/view_models/registro_view_model.dart';
import 'sesion_view_model.dart';

/// Punto de composición: una sola fuente compartida por sesión, sin singletons.
class AppDependencias {
  AppDependencias({DateTime Function()? reloj}) {
    servicio = DatosSimuladosService(reloj: reloj);
    espaciosRepository = EspaciosRepository(servicio);
    usuariosRepository = UsuariosRepository(servicio);
    sesion = SesionViewModel(usuariosRepository);
    reservasRepository = ReservasRepository(
      servicio,
      espaciosRepository,
      usuariosRepository,
      usuarioActual: () => sesion.usuario,
      cambiosSesion: sesion,
    );
    disponibilidadRepository = DisponibilidadRepository(reservasRepository);
    comentariosRepository = ComentariosRepository(servicio);
    espacios = EspaciosViewModel(
      espaciosRepository,
      disponibilidadRepository,
      reservasRepository,
      sesion,
    );
    reservas = MisReservasViewModel(reservasRepository);
    perfil = PerfilViewModel(sesion, espaciosRepository, reservasRepository);
  }
  late final DatosSimuladosService servicio;
  late final EspaciosRepository espaciosRepository;
  late final UsuariosRepository usuariosRepository;
  late final SesionViewModel sesion;
  late final ReservasRepository reservasRepository;
  late final DisponibilidadRepository disponibilidadRepository;
  late final ComentariosRepository comentariosRepository;
  late final EspaciosViewModel espacios;
  late final MisReservasViewModel reservas;
  late final PerfilViewModel perfil;
  LoginViewModel crearLogin({
    String identificadorInicial = '',
    String contrasenaInicial = '',
  }) {
    return LoginViewModel(
      usuariosRepository,
      sesion,
      identificadorInicial: identificadorInicial,
      contrasenaInicial: contrasenaInicial,
    );
  }

  RegistroViewModel crearRegistro() => RegistroViewModel(usuariosRepository);
  DetalleEspacioViewModel crearDetalle(
    String espacioId, {
    FranjaDisponibilidad? turnoInicial,
  }) => DetalleEspacioViewModel(
    espacioId,
    espaciosRepository,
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
    sesion.usuario ?? (throw StateError('Inicia sesión para reservar.')),
    disponibilidadRepository,
    reservasRepository,
    fechaActual: fechaActual,
    turnoInicial: turnoInicial,
    horarioFavorito: horarioFavorito,
  );
  NuevaReservaViewModel? crearNuevaReservaPorId(
    String espacioId, {
    DateTime? fechaActual,
    FranjaDisponibilidad? turnoInicial,
    String horarioFavorito = 'Tarde',
  }) {
    final usuario = sesion.usuario;
    if (usuario == null) return null;
    return NuevaReservaViewModel.crearPorId(
      espacioId,
      usuario,
      disponibilidadRepository,
      reservasRepository,
      espaciosRepository,
      fechaActual: fechaActual,
      turnoInicial: turnoInicial,
      horarioFavorito: horarioFavorito,
    );
  }

  OpinionesViewModel crearOpiniones(Espacio espacio) =>
      OpinionesViewModel(espacio, sesion.usuario, comentariosRepository);
  MisReservasViewModel crearMisReservas({DateTime? fechaActual}) =>
      MisReservasViewModel(reservasRepository, fechaActual: fechaActual);
  ConfirmacionReservaViewModel crearConfirmacionReserva(String id) =>
      ConfirmacionReservaViewModel(reservasRepository, reservaId: id);
  void dispose() {
    espacios.dispose();
    reservas.dispose();
    perfil.dispose();
    reservasRepository.dispose();
    comentariosRepository.dispose();
    sesion.dispose();
    usuariosRepository.dispose();
    servicio.dispose();
  }
}
