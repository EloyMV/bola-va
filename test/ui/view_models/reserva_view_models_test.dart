import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/ui/core/app_dependencias.dart';

void main() {
  late AppDependencias app;
  setUp(() => app = AppDependencias(reloj: () => DateTime(2026, 11, 13, 8)));
  tearDown(() => app.dispose());
  test('El catálogo cambia día y hora y conserva libres y ocupadas', () {
    final vm = app.espacios;
    vm.seleccionarDia(vm.semana.last.fecha);
    vm.seleccionarTurno(1);
    expect(vm.turno.inicio.day, 19);
    expect(vm.turno.duracion.inMinutes, 90);
    expect(vm.espacios.where(vm.estaLibre), isNotEmpty);
    expect(vm.espacios.where((e) => !vm.estaLibre(e)), isNotEmpty);
  });
  test('Extras reversibles se conservan al cambiar día y duración', () {
    final vm = app.crearNuevaReserva(app.espacios.espacios.first);
    addTearDown(vm.dispose);
    final extra = vm.extrasDisponibles.first;
    vm.cambiarExtra(extra, true);
    expect(vm.presupuesto!.subtotalExtrasCentimos, 400);
    vm.seleccionarDia(vm.semana.last.fecha);
    expect(vm.extraSeleccionado(extra), isTrue);
    final libre = vm.turnos.firstWhere((f) => f.libre);
    vm.seleccionarTurno(libre);
    expect(vm.presupuesto!.duracion, libre.duracion);
    vm.cambiarExtra(extra, false);
    expect(vm.presupuesto!.subtotalExtrasCentimos, 0);
  });
  test('Confirmar conserva la actividad y usuario, notifica y no duplica', () {
    final vm = app.crearNuevaReserva(app.espacios.espacios.first);
    addTearDown(vm.dispose);
    vm.seleccionarActividad('Clases');
    vm.cambiarAsistentes(2);
    var avisos = 0;
    app.reservas.addListener(() => avisos++);
    final previo = vm.presupuesto!.totalCentimos;
    final reserva = vm.confirmar()!;
    expect(reserva.actividad, 'Clases');
    expect(reserva.usuario.id, app.perfil.usuario.id);
    expect(reserva.totalCentimos, previo);
    expect(reserva.asistentes, hasLength(2));
    expect(avisos, greaterThan(0));
    expect(vm.confirmar(), isNull);
    expect(
      app.reservas.reservas.where((r) => r.id == reserva.id),
      hasLength(1),
    );
    app.reservas.cancelar(reserva.id);
    expect(app.reservas.reservas.any((r) => r.id == reserva.id), isFalse);
  });
  test('Revalida el reloj al confirmar un turno que ya ha pasado', () {
    var reloj = DateTime(2026, 11, 13, 8);
    final otra = AppDependencias(reloj: () => reloj);
    addTearDown(otra.dispose);
    final vm = otra.crearNuevaReserva(otra.espacios.espacios.first);
    addTearDown(vm.dispose);
    reloj = vm.turno!.fin.add(const Duration(minutes: 1));
    expect(vm.confirmar(), isNull);
    expect(vm.error, isNotNull);
    expect(otra.reservasRepository.todas, hasLength(2));
  });
}
