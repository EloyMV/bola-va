import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/ui/core/app_dependencias.dart';
import 'package:proyecto/ui/core/app_version.dart';
import 'package:proyecto/ui/core/formatters/formatos.dart';
import 'package:proyecto/domain/models/presupuesto_reserva.dart';
import 'package:proyecto/domain/models/servicio_contratado.dart';
import 'package:proyecto/domain/models/reserva.dart';
import 'package:proyecto/domain/models/usuario.dart';
import 'package:proyecto/data/models/espacio_dto.dart';
import 'package:proyecto/data/models/reserva_dto.dart';
import 'package:proyecto/data/models/usuario_dto.dart';
import 'package:proyecto/data/models/comentario_dto.dart';
import 'package:proyecto/data/models/servicio_extra_dto.dart';
import 'package:proyecto/data/models/servicio_contratado_dto.dart';
import 'package:proyecto/data/models/contacto_local_dto.dart';
import 'package:proyecto/data/models/disponibilidad_dia_dto.dart';
import 'package:proyecto/data/models/franja_disponibilidad_dto.dart';

void main() {
  for (final minutos in [30, 60, 90, 120]) {
    test('Presupuesto para $minutos minutos usa céntimos y duración real', () {
      final inicio = DateTime(2026, 11, 20, 10);
      final p = PresupuestoReserva(
        tarifaHoraCentimos: 2400,
        inicio: inicio,
        fin: inicio.add(Duration(minutes: minutos)),
        extras: [
          const ServicioContratado(
            nombre: 'Raquetas',
            icono: 'x',
            precioUnitarioCentimos: 400,
            cantidad: 2,
          ),
        ],
      );
      expect(p.subtotalAlquilerCentimos, 40 * minutos);
      expect(p.subtotalExtrasCentimos, 800);
      expect(p.totalCentimos, 40 * minutos + 800);
    });
  }
  test(
    'Redondeo, formato de dinero y duración no utilizan decimales binarios',
    () {
      final inicio = DateTime(2026, 11, 20);
      final p = PresupuestoReserva(
        tarifaHoraCentimos: 100,
        inicio: inicio,
        fin: inicio.add(const Duration(minutes: 1)),
      );
      expect(p.totalCentimos, 2);
      expect(formatearPrecio(101), '1,01');
      expect(formatearPrecio(-101), '-1,01');
      expect(formatearDuracion(const Duration(minutes: 90)), '1 h 30 min');
      expect(formatearDuracion(const Duration(hours: 2)), '2 horas');
      expect(
        () => PresupuestoReserva(
          tarifaHoraCentimos: 100,
          inicio: inicio,
          fin: inicio,
        ),
        throwsArgumentError,
      );
    },
  );
  test('Los nueve DTO convierten fechas, relaciones, precios y cantidades', () {
    final app = AppDependencias(reloj: () => DateTime(2026, 11, 13, 8));
    addTearDown(app.dispose);
    final e = app.espacios.espacios.first;
    final r = app.reservasRepository.todas.first;
    final espacio = EspacioDto.fromMap(EspacioDto.fromDomain(e).toMap())
        .toDomain();
    expect(espacio.tarifaHoraCentimos, e.tarifaHoraCentimos);
    expect(espacio.opiniones.first.fecha, e.opiniones.first.fecha);
    expect(
      UsuarioDto.fromMap(UsuarioDto.fromDomain(r.usuario).toMap())
          .toDomain()
          .id,
      r.usuario.id,
    );
    expect(
      UsuarioDto.fromMap(UsuarioDto.fromDomain(r.usuario).toMap())
          .toDomain()
          .nombreUsuario,
      r.usuario.nombreUsuario,
    );
    expect(
      ComentarioDto.fromMap(ComentarioDto.fromDomain(e.opiniones.first).toMap())
          .toDomain()
          .texto,
      e.opiniones.first.texto,
    );
    expect(
      ServicioExtraDto.fromMap(
        ServicioExtraDto.fromDomain(e.servicios.last).toMap(),
      ).toDomain().precioCentimos,
      300,
    );
    expect(
      ServicioContratadoDto.fromMap(
        ServicioContratadoDto.fromDomain(r.extras.first).toMap(),
      ).toDomain().cantidad,
      1,
    );
    expect(
      ContactoLocalDto.fromMap(ContactoLocalDto.fromDomain(e.contacto!).toMap())
          .toDomain()
          .nombre,
      e.contacto!.nombre,
    );
    final dia = app.disponibilidadRepository.disponibilidadSemana(e.id).first;
    expect(
      DisponibilidadDiaDto.fromMap(DisponibilidadDiaDto.fromDomain(dia).toMap())
          .toDomain()
          .franjas
          .length,
      5,
    );
    expect(
      FranjaDisponibilidadDto.fromMap(
        FranjaDisponibilidadDto.fromDomain(dia.franjas.first).toMap(),
      ).toDomain().inicio,
      dia.franjas.first.inicio,
    );
    final dto = ReservaDto.fromMap(ReservaDto.fromDomain(r).toMap());
    final vuelta = dto.toDomain(espacio: r.espacio, usuario: r.usuario);
    expect(vuelta.totalCentimos, r.totalCentimos);
    expect(vuelta.actividad, r.actividad);
    expect(
      vuelta.conEstado(EstadoReserva.cancelada).extras.first.totalCentimos,
      r.extras.first.totalCentimos,
    );
    expect(
      () => dto.toDomain(espacio: e, usuario: r.usuario),
      throwsArgumentError,
    );
  });
  test('Usuario y su DTO conservan el alias sin incluir contraseñas', () {
    const usuario = Usuario(
      id: 'usuario-9',
      nombreUsuario: 'lola.padel',
      nombre: 'Lola Torres',
      correo: 'lola@bolava.es',
      iniciales: 'LT',
    );
    final mapa = UsuarioDto.fromDomain(usuario).toMap();
    expect(mapa.keys.toSet(), {
      'id',
      'nombreUsuario',
      'nombre',
      'correo',
      'iniciales',
    });
    expect(UsuarioDto.fromMap(mapa).toDomain().nombreUsuario, 'lola.padel');
    mapa.remove('nombreUsuario');
    expect(UsuarioDto.fromMap(mapa).toDomain().nombreUsuario, 'usuario-9');
  });
  test('La versión mostrada coincide con pubspec.yaml', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('version: ${AppVersion.nombre}+${AppVersion.compilacion}'),
    );
  });
}
