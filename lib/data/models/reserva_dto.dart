import '../../domain/models/espacio.dart';
import '../../domain/models/reserva.dart';
import '../../domain/models/usuario.dart';
import 'servicio_contratado_dto.dart';

class ReservaDto {
  const ReservaDto({
    required this.id,
    required this.espacioId,
    required this.usuarioId,
    required this.actividad,
    required this.inicio,
    required this.fin,
    required this.asistentes,
    required this.extras,
    required this.tarifaHoraCentimos,
    required this.estado,
  });
  final String id;
  final String espacioId;
  final String usuarioId;
  final String actividad;
  final String inicio;
  final String fin;
  final List<String> asistentes;
  final List<ServicioContratadoDto> extras;
  final int tarifaHoraCentimos;
  final String estado;
  factory ReservaDto.fromMap(Map<String, Object?> map) => ReservaDto(
    id: map['id'] as String,
    espacioId: map['espacioId'] as String,
    usuarioId: map['usuarioId'] as String,
    actividad: map['actividad'] as String,
    inicio: map['inicio'] as String,
    fin: map['fin'] as String,
    asistentes: List<String>.from(map['asistentes'] as List),
    extras: (map['extras'] as List)
        .map(
          (item) => ServicioContratadoDto.fromMap(
            Map<String, Object?>.from(item as Map),
          ),
        )
        .toList(),
    tarifaHoraCentimos: map['tarifaHoraCentimos'] as int,
    estado: map['estado'] as String,
  );
  factory ReservaDto.fromDomain(Reserva value) => ReservaDto(
    id: value.id,
    espacioId: value.espacio.id,
    usuarioId: value.usuario.id,
    actividad: value.actividad,
    inicio: value.inicio.toIso8601String(),
    fin: value.fin.toIso8601String(),
    asistentes: List.unmodifiable(value.asistentes),
    extras: value.extras.map(ServicioContratadoDto.fromDomain).toList(),
    tarifaHoraCentimos: value.tarifaHoraCentimos,
    estado: value.estado.name,
  );
  Map<String, Object?> toMap() => {
    'id': id,
    'espacioId': espacioId,
    'usuarioId': usuarioId,
    'actividad': actividad,
    'inicio': inicio,
    'fin': fin,
    'asistentes': List<String>.of(asistentes),
    'extras': extras.map((item) => item.toMap()).toList(),
    'tarifaHoraCentimos': tarifaHoraCentimos,
    'estado': estado,
  };
  Reserva toDomain({required Espacio espacio, required Usuario usuario}) {
    if (espacio.id != espacioId || usuario.id != usuarioId) {
      throw ArgumentError('Referencias de reserva inconsistentes');
    }
    return Reserva(
      id: id,
      actividad: actividad,
      inicio: DateTime.parse(inicio),
      fin: DateTime.parse(fin),
      asistentes: List.unmodifiable(asistentes),
      extras: List.unmodifiable(extras.map((item) => item.toDomain())),
      tarifaHoraCentimos: tarifaHoraCentimos,
      estado: EstadoReserva.values.byName(estado),
      espacio: espacio,
      usuario: usuario,
    );
  }
}
