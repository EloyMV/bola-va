import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/ui/core/app_dependencias.dart';
import 'package:proyecto/domain/models/servicio_extra.dart';
import 'package:proyecto/domain/models/reserva.dart';

void main() {
  late AppDependencias app;
  setUp(() => app = AppDependencias(reloj: () => DateTime(2026, 11, 13, 8)));
  tearDown(() => app.dispose());
  test('La semilla pasa por DTO y conserva usuario, actividad e importes', () {
    expect(app.reservasRepository.todas.map((r) => r.totalCentimos), [
      5000,
      2600,
    ]);
    for (final r in app.reservasRepository.todas) {
      expect(r.usuario.id, app.usuariosRepository.actual.id);
      expect(r.actividad, 'Pádel');
    }
  });
  test(
    'Disponibilidad de siete días con horas tipadas y duraciones variadas',
    () {
      final dias = app.disponibilidadRepository.disponibilidadSemana('central');
      expect(dias, hasLength(7));
      expect(
        dias.first.franjas.map((f) => f.duracion.inMinutes).toSet(),
        containsAll([60, 90, 120]),
      );
      expect(dias.last.fecha.difference(dias.first.fecha).inDays, 6);
    },
  );
  test(
    'Crear bloquea solapamientos y cancelar libera solo el turno propio',
    () {
      final vm = app.crearNuevaReserva(app.espacios.espacios.first);
      addTearDown(vm.dispose);
      final f = vm.turno!;
      final r = vm.confirmar()!;
      expect(
        app.reservasRepository.estaLibre('central', f.inicio, f.fin),
        isFalse,
      );
      expect(
        app.reservasRepository.haySolapamiento(
          'central',
          f.inicio.add(const Duration(minutes: 15)),
          f.fin,
        ),
        isTrue,
      );
      app.reservasRepository.cancelar(r.id);
      expect(
        app.reservasRepository.estaLibre('central', f.inicio, f.fin),
        isTrue,
      );
      expect(app.reservasRepository.todas.last.estado, EstadoReserva.cancelada);
    },
  );
  test(
    'Rechaza actividad, aforo y extras ajenos y usa precios del catálogo',
    () {
      final e = app.espacios.espacios.first;
      final u = app.usuariosRepository.actual;
      final f = app.disponibilidadRepository
          .disponibilidadSemana(e.id)
          .expand((d) => d.franjas)
          .firstWhere((f) => f.libre);
      final repo = app.reservasRepository;
      expect(
        repo.crear(
          espacio: e,
          usuario: u,
          actividad: 'Fútbol',
          inicio: f.inicio,
          fin: f.fin,
          asistentes: [u.nombre],
        ),
        isNull,
      );
      expect(
        repo.crear(
          espacio: e,
          usuario: u,
          actividad: 'Pádel',
          inicio: f.inicio,
          fin: f.fin,
          asistentes: List.filled(5, u.nombre),
        ),
        isNull,
      );
      expect(
        repo.crear(
          espacio: e,
          usuario: u,
          actividad: 'Pádel',
          inicio: f.inicio,
          fin: f.fin,
          asistentes: [u.nombre],
          extras: [
            const ServicioExtra(
              nombre: 'Extra ajeno',
              icono: 'x',
              precioCentimos: 1,
            ),
          ],
        ),
        isNull,
      );
      final r = repo.crear(
        espacio: e,
        usuario: u,
        actividad: 'Clases',
        inicio: f.inicio,
        fin: f.fin,
        asistentes: [u.nombre],
        extras: [
          const ServicioExtra(
            nombre: 'Alquiler de raquetas',
            icono: 'x',
            precioCentimos: 1,
          ),
        ],
      )!;
      expect(r.extras.single.precioUnitarioCentimos, 400);
      expect(r.actividad, 'Clases');
    },
  );
  test('Las instancias no comparten reservas ni opiniones globales', () {
    final otra = AppDependencias(reloj: () => DateTime(2026, 11, 13, 8));
    addTearDown(otra.dispose);
    app.reservasRepository.cancelar('panoramica');
    expect(
      otra.reservasRepository.todas.first.estado,
      EstadoReserva.confirmada,
    );
  });
}
