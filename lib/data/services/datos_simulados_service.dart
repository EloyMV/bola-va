import 'package:flutter/foundation.dart';

import '../models/espacio_dto.dart';
import '../models/usuario_dto.dart';
import '../models/reserva_dto.dart';
import '../models/comentario_dto.dart';
import '../models/disponibilidad_dia_dto.dart';
import 'datos_demo.dart';

/// Fuente local de DTO. Cada aplicación posee su instancia y su estado.
class DatosSimuladosService extends ChangeNotifier {
  DatosSimuladosService({DateTime Function()? reloj})
    : reloj = reloj ?? DateTime.now {
    restablecer();
  }
  final DateTime Function() reloj;
  late List<Map<String, Object?>> _espacios;
  late List<Map<String, Object?>> _usuarios;
  // Credenciales de esta sesión en memoria: nunca se incluyen en el DTO.
  late Map<String, String> _contrasenas;
  late List<Map<String, Object?>> _reservas;
  late Map<String, List<Map<String, Object?>>> _comentarios;
  int _secuencia = 0;
  int _secuenciaUsuarios = 0;
  void restablecer() {
    _espacios = DatosDemo.espacios
        .map((e) => EspacioDto.fromDomain(e).toMap())
        .toList();
    _usuarios = DatosDemo.usuarios
        .map((u) => UsuarioDto.fromDomain(u).toMap())
        .toList();
    _contrasenas = {
      for (final usuario in DatosDemo.usuarios)
        usuario.id: DatosDemo.contrasenaInicial,
    };
    _reservas = DatosDemo.reservasIniciales(reloj())
        .map((r) => ReservaDto.fromDomain(r).toMap())
        .toList();
    _comentarios = {
      for (final e in DatosDemo.espacios)
        e.id: e.opiniones
            .map((c) => ComentarioDto.fromDomain(c).toMap())
            .toList(),
    };
    _secuencia = 0;
    _secuenciaUsuarios = 0;
    notifyListeners();
  }

  List<EspacioDto> obtenerEspacios() =>
      _espacios.map(EspacioDto.fromMap).toList();
  List<UsuarioDto> obtenerUsuarios() =>
      _usuarios.map(UsuarioDto.fromMap).toList();
  UsuarioDto obtenerUsuario() => obtenerUsuarios().first;
  String siguienteUsuarioId() => 'usuario-${++_secuenciaUsuarios}';
  void guardarUsuario(UsuarioDto usuario, {required String contrasena}) {
    _contrasenas[usuario.id] = contrasena;
    _usuarios.add(usuario.toMap());
    notifyListeners();
  }

  bool comprobarContrasena(String usuarioId, String contrasena) =>
      _contrasenas[usuarioId] == contrasena;

  List<ReservaDto> obtenerReservas() =>
      _reservas.map(ReservaDto.fromMap).toList();
  String siguienteId() => 'reserva-${++_secuencia}';
  void guardarReserva(ReservaDto dto) {
    final indice = _reservas.indexWhere((r) => r['id'] == dto.id);
    if (indice < 0) {
      _reservas.add(dto.toMap());
    } else {
      _reservas[indice] = dto.toMap();
    }
    notifyListeners();
  }

  List<ComentarioDto> obtenerComentarios(String id) =>
      (_comentarios[id] ?? []).map(ComentarioDto.fromMap).toList();
  void agregarComentario(String id, ComentarioDto dto) {
    (_comentarios[id] ??= []).insert(0, dto.toMap());
    notifyListeners();
  }

  List<DisponibilidadDiaDto> disponibilidad(String id, DateTime fecha) =>
      DatosDemo.disponibilidadSemana(
        id,
        referencia: fecha,
      ).map(DisponibilidadDiaDto.fromDomain).toList();
}
