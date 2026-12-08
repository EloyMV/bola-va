import 'package:flutter/foundation.dart';

import '../../domain/models/espacio.dart';
import '../../domain/models/reserva.dart';
import '../../domain/models/servicio_extra.dart';
import '../../domain/models/servicio_contratado.dart';
import '../../domain/models/usuario.dart';
import '../../domain/validaciones/reglas_reserva.dart';
import '../models/reserva_dto.dart';
import '../services/datos_simulados_service.dart';
import 'espacios_repository.dart';
import 'usuarios_repository.dart';

class ReservasRepository extends ChangeNotifier {
  ReservasRepository(
    this.servicio,
    this.espacios,
    this.usuarios, {
    required Usuario? Function() usuarioActual,
    this.cambiosSesion,
  }) : _obtenerUsuarioActual = usuarioActual {
    servicio.addListener(notifyListeners);
    usuarios.addListener(notifyListeners);
    cambiosSesion?.addListener(notifyListeners);
  }
  final DatosSimuladosService servicio;
  final EspaciosRepository espacios;
  final UsuariosRepository usuarios;
  final Usuario? Function() _obtenerUsuarioActual;
  final Listenable? cambiosSesion;
  Usuario? get usuarioActual => _obtenerUsuarioActual();
  DateTime ahora() => servicio.reloj();
  List<Reserva> get todas => List.unmodifiable(
    servicio.obtenerReservas().map(
      (dto) => dto.toDomain(
        espacio: espacios.buscar(dto.espacioId)!,
        usuario: usuarios.buscarPorId(dto.usuarioId)!,
      ),
    ),
  );
  List<Reserva> get delUsuarioActual {
    final usuario = usuarioActual;
    if (usuario == null) return const [];
    return todas.where((reserva) => reserva.usuario.id == usuario.id).toList();
  }

  Reserva? buscarPropia(String id) {
    for (final reserva in delUsuarioActual) {
      if (reserva.id == id) return reserva;
    }
    return null;
  }

  List<Reserva> proximas({DateTime? fechaActual}) {
    final ahora = fechaActual ?? this.ahora();
    return delUsuarioActual
        .where(
          (r) =>
              r.estado != EstadoReserva.cancelada &&
              !r.inicio.isBefore(DateTime(ahora.year, ahora.month, ahora.day)),
        )
        .toList()
      ..sort((a, b) => a.inicio.compareTo(b.inicio));
  }

  bool haySolapamiento(String id, DateTime inicio, DateTime fin) => todas.any(
    (r) =>
        r.espacio.id == id &&
        r.estado != EstadoReserva.cancelada &&
        inicio.isBefore(r.fin) &&
        fin.isAfter(r.inicio),
  );
  bool estaLibre(String id, DateTime inicio, DateTime fin) {
    if (!fin.isAfter(inicio) ||
        !ReglasReserva.mismoDia(inicio, fin) ||
        espacios.buscar(id) == null ||
        haySolapamiento(id, inicio, fin)) {
      return false;
    }
    final dia = servicio.disponibilidad(id, inicio).first.toDomain();
    if (dia.franjas.any(
      (franja) =>
          !franja.libre &&
          inicio.isBefore(franja.fin) &&
          fin.isAfter(franja.inicio),
    )) {
      return false;
    }
    final libres = dia.franjas.where((franja) => franja.libre).toList()
      ..sort((a, b) => a.inicio.compareTo(b.inicio));
    var cubiertoHasta = inicio;
    for (final franja in libres) {
      if (!franja.fin.isAfter(cubiertoHasta)) continue;
      if (franja.inicio.isAfter(cubiertoHasta)) return false;
      cubiertoHasta = franja.fin;
      if (!cubiertoHasta.isBefore(fin)) return true;
    }
    return false;
  }

  Reserva? crear({
    required Espacio espacio,
    required Usuario usuario,
    required String actividad,
    required DateTime inicio,
    required DateTime fin,
    required List<String> asistentes,
    List<ServicioExtra> extras = const [],
    DateTime? fechaActual,
  }) {
    final pista = espacios.buscar(espacio.id);
    final usuarioActual = this.usuarioActual;
    if (pista == null ||
        usuarioActual == null ||
        usuario.id != usuarioActual.id ||
        asistentes.any((a) => a.trim().isEmpty) ||
        ReglasReserva.validar(
          espacio: pista,
          actividad: actividad,
          inicio: inicio,
          fin: fin,
          asistentes: asistentes.length.toString(),
          extras: extras,
          ahora: fechaActual ?? ahora(),
        ).isNotEmpty ||
        !estaLibre(pista.id, inicio, fin)) {
      return null;
    }
    final elegidos = ReglasReserva.extrasCanonicos(pista, extras);
    final reserva = Reserva(
      id: servicio.siguienteId(),
      espacio: pista,
      usuario: usuarioActual,
      actividad: actividad,
      inicio: inicio,
      fin: fin,
      asistentes: asistentes,
      extras: elegidos.map(ServicioContratado.desdeExtra).toList(),
    );
    servicio.guardarReserva(ReservaDto.fromDomain(reserva));
    return reserva;
  }

  void cancelar(String id) {
    for (final reserva in delUsuarioActual) {
      if (reserva.id == id && reserva.estado != EstadoReserva.cancelada) {
        servicio.guardarReserva(
          ReservaDto.fromDomain(reserva.conEstado(EstadoReserva.cancelada)),
        );
        return;
      }
    }
  }

  void restablecer() => servicio.restablecer();
  @override
  void dispose() {
    cambiosSesion?.removeListener(notifyListeners);
    servicio.removeListener(notifyListeners);
    usuarios.removeListener(notifyListeners);
    super.dispose();
  }
}
