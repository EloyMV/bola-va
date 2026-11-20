import '../../domain/models/comentario.dart';

class ComentarioDto {
  const ComentarioDto({
    required this.autor,
    required this.fecha,
    required this.texto,
    required this.puntuacion,
  });
  final String autor;
  final String fecha;
  final String texto;
  final int puntuacion;
  factory ComentarioDto.fromMap(Map<String, Object?> map) => ComentarioDto(
    autor: map['autor'] as String,
    fecha: map['fecha'] as String,
    texto: map['texto'] as String,
    puntuacion: map['puntuacion'] as int,
  );
  factory ComentarioDto.fromDomain(Comentario value) => ComentarioDto(
    autor: value.autor,
    fecha: value.fecha.toIso8601String(),
    texto: value.texto,
    puntuacion: value.puntuacion,
  );
  Map<String, Object?> toMap() => {
    'autor': autor,
    'fecha': fecha,
    'texto': texto,
    'puntuacion': puntuacion,
  };
  Comentario toDomain() => Comentario(
    autor: autor,
    fecha: DateTime.parse(fecha),
    texto: texto,
    puntuacion: puntuacion,
  );
}
