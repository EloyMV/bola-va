import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/data/repositories/espacios_repository.dart';
import 'package:proyecto/data/repositories/reservas_repository.dart';
import 'package:proyecto/data/repositories/usuarios_repository.dart';
import 'package:proyecto/data/services/datos_simulados_service.dart';
import 'package:proyecto/domain/models/espacio.dart';
import 'package:proyecto/domain/models/reserva.dart';
import 'package:proyecto/domain/models/servicio_extra.dart';
import 'package:proyecto/domain/models/usuario.dart';
import 'package:proyecto/ui/core/sesion_view_model.dart';

void main() {
  late DatosSimuladosService servicio;
  late EspaciosRepository espacios;
  late UsuariosRepository usuarios;
  late SesionViewModel sesion;
  late ReservasRepository reservas;
  late Espacio central;
  final inicio = DateTime(2026, 11, 13, 14);
  final fin = DateTime(2026, 11, 13, 15);

  setUp(() {
    servicio = DatosSimuladosService(reloj: () => DateTime(2026, 11, 13, 8));
    espacios = EspaciosRepository(servicio);
    usuarios = UsuariosRepository(servicio);
    sesion = SesionViewModel(usuarios);
    reservas = ReservasRepository(
      servicio,
      espacios,
      usuarios,
      usuarioActual: () => sesion.usuario,
      cambiosSesion: sesion,
    );
    sesion.iniciar(usuarios.inicial);
    central = espacios.buscar('central')!;
  });
  tearDown(() {
    reservas.dispose();
    sesion.dispose();
    usuarios.dispose();
    servicio.dispose();
  });

  Reserva? crear({
    Usuario? usuario,
    String actividad = 'Pádel',
    DateTime? desde,
    DateTime? hasta,
    List<String> asistentes = const ['Álex'],
    List<ServicioExtra> extras = const [],
    DateTime? fechaActual,
  }) => reservas.crear(
    espacio: central,
    usuario: usuario ?? usuarios.inicial,
    actividad: actividad,
    inicio: desde ?? inicio,
    fin: hasta ?? fin,
    asistentes: asistentes,
    extras: extras,
    fechaActual: fechaActual,
  );

  test('Conserva reservas iniciales de 90 minutos y sus relaciones DTO', () {
    expect(reservas.todas.map((r) => r.totalCentimos), [5000, 2600]);
    expect(reservas.todas.first.duracion, const Duration(minutes: 90));
    for (final reserva in reservas.todas) {
      expect(reserva.usuario.id, usuarios.inicial.id);
      expect(reserva.actividad, 'Pádel');
    }
    sesion.cerrar();
    expect(reservas.todas, hasLength(2));
    expect(reservas.delUsuarioActual, isEmpty);
    expect(reservas.proximas(), isEmpty);
  });

  test('Crear bloquea solapes y cancelar libera el turno de su usuario', () {
    final reserva = crear()!;
    expect(reservas.estaLibre(central.id, inicio, fin), isFalse);
    expect(crear(), isNull);
    expect(
      reservas.haySolapamiento(
        central.id,
        inicio.add(const Duration(minutes: 15)),
        fin,
      ),
      isTrue,
    );
    reservas.cancelar(reserva.id);
    expect(reservas.buscarPropia(reserva.id)!.estado, EstadoReserva.cancelada);
    expect(reservas.estaLibre(central.id, inicio, fin), isTrue);
  });

  test(
    'La disponibilidad cubre franjas contiguas sin saltar huecos u ocupadas',
    () {
      final tresHoras = DateTime(2026, 11, 13, 17);
      // 14–16 y 16–17 son dos franjas libres contiguas del viernes.
      expect(reservas.estaLibre(central.id, inicio, tresHoras), isTrue);
      // 12–13:30 no cubre el hueco hasta las 14.
      expect(
        reservas.estaLibre(central.id, DateTime(2026, 11, 13, 12), fin),
        isFalse,
      );
      // 10–11 está marcada como ocupada en los datos del viernes.
      expect(
        reservas.estaLibre(
          central.id,
          DateTime(2026, 11, 13, 10),
          DateTime(2026, 11, 13, 11),
        ),
        isFalse,
      );
      final reserva = crear(hasta: tresHoras)!;
      expect(reserva.duracion, const Duration(hours: 3));
      expect(reserva.subtotalAlquilerCentimos, 7200);
      expect(reservas.estaLibre(central.id, fin, tresHoras), isFalse);
    },
  );

  test(
    'El alquiler se calcula por horas y cada extra se cobra una sola vez',
    () {
      final reserva = crear(
        actividad: 'Clases',
        hasta: DateTime(2026, 11, 13, 17),
        asistentes: ['Álex', 'Lucía', 'David', 'Sara'],
        extras: const [
          ServicioExtra(
            nombre: 'Alquiler de raquetas',
            icono: 'x',
            precioCentimos: 1,
          ),
          ServicioExtra(
            nombre: 'Cesta de bolas',
            icono: 'x',
            precioCentimos: 1,
          ),
        ],
      )!;
      expect(reserva.actividad, 'Clases');
      expect(reserva.usuario.id, sesion.usuario!.id);
      expect(reserva.tarifaHoraCentimos, 2400);
      expect(reserva.subtotalAlquilerCentimos, 7200);
      expect(reserva.subtotalExtrasCentimos, 700);
      expect(reserva.extras.map((extra) => extra.cantidad), [1, 1]);
      expect(reserva.totalCentimos, 7900);
      expect(reservas.buscarPropia(reserva.id)!.totalCentimos, 7900);
    },
  );

  test('Rechaza actividades, aforo, nombres vacíos y extras no permitidos', () {
    expect(crear(actividad: 'Fútbol'), isNull);
    expect(crear(asistentes: []), isNull);
    expect(crear(asistentes: List.filled(5, 'Álex')), isNull);
    expect(crear(asistentes: [' ']), isNull);
    expect(crear(extras: [central.servicios.first]), isNull);
    expect(
      crear(
        extras: const [
          ServicioExtra(nombre: 'Extra ajeno', icono: 'x', precioCentimos: 1),
        ],
      ),
      isNull,
    );
    final raquetas = central.servicios.firstWhere(
      (extra) => extra.nombre == 'Alquiler de raquetas',
    );
    expect(crear(extras: [raquetas, raquetas]), isNull);
    expect(
      crear(
        extras: [
          raquetas,
          const ServicioExtra(
            nombre: 'Alquiler de raquetas',
            icono: 'otro',
            precioCentimos: 2,
          ),
        ],
      ),
      isNull,
    );
    expect(reservas.todas, hasLength(2));
  });

  test('Al guardar vuelve a exigir futuro, horas enteras y el mismo día', () {
    expect(crear(fechaActual: inicio), isNull);
    expect(crear(fechaActual: inicio.add(const Duration(seconds: 1))), isNull);
    expect(crear(desde: inicio.add(const Duration(minutes: 30))), isNull);
    expect(crear(desde: inicio.add(const Duration(seconds: 1))), isNull);
    expect(crear(desde: inicio.add(const Duration(milliseconds: 1))), isNull);
    expect(crear(desde: inicio.add(const Duration(microseconds: 1))), isNull);
    expect(crear(hasta: inicio.add(const Duration(minutes: 30))), isNull);
    expect(crear(hasta: fin.add(const Duration(seconds: 1))), isNull);
    expect(crear(hasta: inicio), isNull);
    expect(crear(hasta: inicio.add(const Duration(days: 1))), isNull);
    // Una hora completa dentro de la franja antigua de 90 minutos es válida.
    expect(
      crear(
        desde: DateTime(2026, 11, 13, 12),
        hasta: DateTime(2026, 11, 13, 13),
      ),
      isNotNull,
    );
  });

  test(
    'Solo la sesión actual crea, consulta y cancela sus propias reservas',
    () {
      final alex = usuarios.inicial;
      final marta = usuarios.todos.firstWhere(
        (usuario) => usuario.id != alex.id,
      );
      final deAlex = crear()!;
      sesion.iniciar(marta);
      expect(reservas.delUsuarioActual, isEmpty);
      expect(reservas.proximas(), isEmpty);
      expect(reservas.buscarPropia(deAlex.id), isNull);
      expect(crear(usuario: alex), isNull);
      reservas.cancelar(deAlex.id);
      expect(reservas.todas.last.estado, EstadoReserva.confirmada);
      // La disponibilidad tiene en cuenta a todos los usuarios.
      expect(reservas.estaLibre(central.id, inicio, fin), isFalse);
      final deMarta = crear(
        usuario: marta,
        desde: fin,
        hasta: DateTime(2026, 11, 13, 16),
      )!;
      expect(reservas.delUsuarioActual.single.id, deMarta.id);
      expect(reservas.proximas().single.usuario.id, marta.id);
      sesion.iniciar(alex);
      expect(reservas.buscarPropia(deMarta.id), isNull);
      reservas.cancelar(deMarta.id);
      expect(reservas.todas.last.estado, EstadoReserva.confirmada);
      expect(reservas.todas.last.usuario.id, marta.id);
      sesion.cerrar();
      expect(reservas.buscarPropia(deAlex.id), isNull);
      expect(crear(usuario: alex), isNull);
      reservas.cancelar(deAlex.id);
      expect(
        reservas.todas.firstWhere((r) => r.id == deAlex.id).estado,
        EstadoReserva.confirmada,
      );
    },
  );

  test(
    'Las sesiones notifican cambios sin compartir estado con otras instancias',
    () {
      var avisos = 0;
      reservas.addListener(() => avisos++);
      sesion.cerrar();
      expect(avisos, greaterThan(0));
      final otraFuente = DatosSimuladosService(reloj: servicio.reloj);
      final otrosUsuarios = UsuariosRepository(otraFuente);
      final otraSesion = SesionViewModel(otrosUsuarios);
      final otrasReservas = ReservasRepository(
        otraFuente,
        EspaciosRepository(otraFuente),
        otrosUsuarios,
        usuarioActual: () => otraSesion.usuario,
        cambiosSesion: otraSesion,
      );
      addTearDown(() {
        otrasReservas.dispose();
        otraSesion.dispose();
        otrosUsuarios.dispose();
        otraFuente.dispose();
      });
      sesion.iniciar(usuarios.inicial);
      reservas.cancelar('panoramica');
      expect(otrasReservas.todas.first.estado, EstadoReserva.confirmada);
      expect(otraSesion.usuario, isNull);
    },
  );
}
