import '../../domain/models/espacio.dart';
import 'comentario_dto.dart';
import 'contacto_local_dto.dart';
import 'servicio_extra_dto.dart';

class EspacioDto {
  const EspacioDto({
    required this.id,
    required this.nombre,
    required this.ubicacion,
    required this.capacidad,
    required this.actividades,
    required this.imagenUrl,
    required this.descripcion,
    required this.disponible,
    required this.imagenesUrl,
    required this.servicios,
    required this.tarifaHoraCentimos,
    required this.contacto,
    required this.condicionesUso,
    required this.horarioUso,
    required this.sitioWeb,
    required this.opiniones,
  });
  final String id;
  final String nombre;
  final String ubicacion;
  final int capacidad;
  final List<String> actividades;
  final String imagenUrl;
  final String descripcion;
  final bool disponible;
  final List<String> imagenesUrl;
  final List<ServicioExtraDto> servicios;
  final int tarifaHoraCentimos;
  final ContactoLocalDto? contacto;
  final String condicionesUso;
  final String horarioUso;
  final String? sitioWeb;
  final List<ComentarioDto> opiniones;
  factory EspacioDto.fromMap(Map<String, Object?> map) => EspacioDto(
    id: map['id'] as String,
    nombre: map['nombre'] as String,
    ubicacion: map['ubicacion'] as String,
    capacidad: map['capacidad'] as int,
    actividades: List<String>.from(map['actividades'] as List),
    imagenUrl: map['imagenUrl'] as String,
    descripcion: map['descripcion'] as String,
    disponible: map['disponible'] as bool,
    imagenesUrl: List<String>.from(map['imagenesUrl'] as List),
    servicios: (map['servicios'] as List)
        .map(
          (item) =>
              ServicioExtraDto.fromMap(Map<String, Object?>.from(item as Map)),
        )
        .toList(),
    tarifaHoraCentimos: map['tarifaHoraCentimos'] as int,
    contacto: map['contacto'] == null
        ? null
        : ContactoLocalDto.fromMap(
            Map<String, Object?>.from(map['contacto'] as Map),
          ),
    condicionesUso: map['condicionesUso'] as String,
    horarioUso: map['horarioUso'] as String,
    sitioWeb: map['sitioWeb'] as String?,
    opiniones: (map['opiniones'] as List)
        .map(
          (item) =>
              ComentarioDto.fromMap(Map<String, Object?>.from(item as Map)),
        )
        .toList(),
  );
  factory EspacioDto.fromDomain(Espacio value) => EspacioDto(
    id: value.id,
    nombre: value.nombre,
    ubicacion: value.ubicacion,
    capacidad: value.capacidad,
    actividades: List.unmodifiable(value.actividades),
    imagenUrl: value.imagenUrl,
    descripcion: value.descripcion,
    disponible: value.disponible,
    imagenesUrl: List.unmodifiable(value.imagenesUrl),
    servicios: value.servicios.map(ServicioExtraDto.fromDomain).toList(),
    tarifaHoraCentimos: value.tarifaHoraCentimos,
    contacto: value.contacto == null
        ? null
        : ContactoLocalDto.fromDomain(value.contacto!),
    condicionesUso: value.condicionesUso,
    horarioUso: value.horarioUso,
    sitioWeb: value.sitioWeb,
    opiniones: value.opiniones.map(ComentarioDto.fromDomain).toList(),
  );
  Map<String, Object?> toMap() => {
    'id': id,
    'nombre': nombre,
    'ubicacion': ubicacion,
    'capacidad': capacidad,
    'actividades': List<String>.of(actividades),
    'imagenUrl': imagenUrl,
    'descripcion': descripcion,
    'disponible': disponible,
    'imagenesUrl': List<String>.of(imagenesUrl),
    'servicios': servicios.map((item) => item.toMap()).toList(),
    'tarifaHoraCentimos': tarifaHoraCentimos,
    'contacto': contacto?.toMap(),
    'condicionesUso': condicionesUso,
    'horarioUso': horarioUso,
    'sitioWeb': sitioWeb,
    'opiniones': opiniones.map((item) => item.toMap()).toList(),
  };
  Espacio toDomain() => Espacio(
    id: id,
    nombre: nombre,
    ubicacion: ubicacion,
    capacidad: capacidad,
    actividades: List.unmodifiable(actividades),
    imagenUrl: imagenUrl,
    descripcion: descripcion,
    disponible: disponible,
    imagenesUrl: List.unmodifiable(imagenesUrl),
    servicios: List.unmodifiable(servicios.map((item) => item.toDomain())),
    tarifaHoraCentimos: tarifaHoraCentimos,
    contacto: contacto?.toDomain(),
    condicionesUso: condicionesUso,
    horarioUso: horarioUso,
    sitioWeb: sitioWeb,
    opiniones: List.unmodifiable(opiniones.map((item) => item.toDomain())),
  );
}
