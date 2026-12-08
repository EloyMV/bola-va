import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/domain/models/franja_disponibilidad.dart';
import 'package:proyecto/domain/models/espacio.dart';
import 'package:proyecto/domain/models/reserva.dart';
import 'package:proyecto/ui/reservas/view_models/nueva_reserva_view_model.dart';
import 'package:proyecto/domain/models/servicio_extra.dart';
import 'package:proyecto/ui/core/app_dependencias.dart';

void main() {
  late AppDependencias app;
  setUp(() {
    app = AppDependencias(reloj: () => DateTime(2026, 11, 13, 8));
    app.sesion.iniciar(app.usuariosRepository.inicial);
  });
  tearDown(() => app.dispose());

  test(
    'El catálogo conserva los siete días y las pistas libres y ocupadas',
    () {
      final vm = app.espacios;
      vm.seleccionarDia(vm.semana.last.fecha);
      vm.seleccionarTurno(1);
      expect(vm.turno.inicio.day, 19);
      expect(vm.espacios.where(vm.estaLibre), isNotEmpty);
      expect(vm.espacios.where((e) => !vm.estaLibre(e)), isNotEmpty);
    },
  );

  test('Extras reversibles y horas completas reutilizan el presupuesto', () {
    final vm = app.crearNuevaReserva(app.espacios.espacios.first);
    addTearDown(vm.dispose);
    final extra = vm.extrasDisponibles.first;
    vm.cambiarExtra(extra, true);
    vm.cambiarExtra(extra, true);
    expect(vm.extrasSeleccionados, hasLength(1));
    expect(vm.presupuesto!.subtotalExtrasCentimos, 400);
    vm.cambiarAsistentes(1);
    expect(vm.presupuesto!.subtotalExtrasCentimos, 400);
    vm.cambiarExtra(extra, false);
    expect(vm.presupuesto!.subtotalExtrasCentimos, 0);
    expect(vm.presupuesto!.duracion.inMinutes % 60, 0);
  });

  test('No permite continuar ni mostrar un total con datos inválidos', () {
    final vm = app.crearNuevaReserva(app.espacios.espacios.first);
    addTearDown(vm.dispose);
    for (final valor in ['', '0', '5', '1.5', '-2', 'hola']) {
      vm.cambiarAsistentesTexto(valor);
      expect(vm.presupuesto, isNull, reason: valor);
      expect(vm.continuar(), isFalse, reason: valor);
      expect(vm.errores['asistentes'], isNotNull);
    }
    vm.cambiarAsistentes(2);
    vm.seleccionarActividad('Actividad inexistente');
    expect(vm.continuar(), isFalse);
    expect(vm.errores['actividad'], isNotNull);
    vm.seleccionarActividad('Pádel');
    vm.seleccionarTurno(
      FranjaDisponibilidad(
        inicio: DateTime(2026, 11, 14, 12, 30),
        fin: DateTime(2026, 11, 14, 13, 30),
        libre: true,
      ),
    );
    expect(vm.continuar(), isFalse);
    expect(vm.errores['inicio'], isNotNull);
    expect(vm.presupuesto, isNull);
    vm.seleccionarTurno(
      FranjaDisponibilidad(
        inicio: DateTime(2026, 11, 14, 23),
        fin: DateTime(2026, 11, 15, 1),
        libre: true,
      ),
    );
    expect(vm.continuar(), isFalse);
    expect(vm.errores['fecha'], isNotNull);
    vm.cambiarExtra(
      const ServicioExtra(
        nombre: 'Extra ajeno',
        icono: 'add',
        precioCentimos: 100,
      ),
      true,
    );
    expect(vm.continuar(), isFalse);
    expect(vm.errores['extras'], isNotNull);
  });

  test(
    'Revisar no guarda; confirmar conserva autor, actividad y evita duplicados',
    () {
      final vm = app.crearNuevaReserva(app.espacios.espacios.first);
      addTearDown(vm.dispose);
      vm.seleccionarActividad('Clases');
      vm.cambiarAsistentes(2);
      final cantidadInicial = app.reservasRepository.todas.length;
      final precio = vm.presupuesto!.totalCentimos;
      expect(vm.continuar(), isTrue);
      expect(app.reservasRepository.todas, hasLength(cantidadInicial));
      final reserva = vm.confirmar()!;
      expect(reserva.actividad, 'Clases');
      expect(reserva.usuario.id, app.sesion.usuario!.id);
      expect(reserva.totalCentimos, precio);
      expect(reserva.asistentes, hasLength(2));
      expect(vm.confirmar(), isNull);
      expect(
        app.reservas.reservas.where((r) => r.id == reserva.id),
        hasLength(1),
      );
      app.reservas.cancelar(reserva.id);
      expect(
        app.reservas.reservas.singleWhere((r) => r.id == reserva.id).estado,
        EstadoReserva.cancelada,
      );
    },
  );

  test('El presupuesto utiliza siempre la tarifa vigente del repositorio', () {
    final original = app.espacios.espacios.first;
    final alterado = Espacio(
      id: original.id,
      nombre: original.nombre,
      ubicacion: original.ubicacion,
      capacidad: original.capacidad,
      actividades: original.actividades,
      imagenUrl: original.imagenUrl,
      descripcion: original.descripcion,
      tarifaHoraCentimos: 1,
    );
    final vm = NuevaReservaViewModel(
      alterado,
      app.sesion.usuario!,
      app.disponibilidadRepository,
      app.reservasRepository,
    );
    addTearDown(vm.dispose);
    expect(vm.presupuesto!.tarifaHoraCentimos, original.tarifaHoraCentimos);
    expect(vm.continuar(), isTrue);
    expect(
      vm.confirmar()!.totalCentimos,
      original.tarifaHoraCentimos * vm.fin!.difference(vm.inicio!).inHours,
    );
  });

  test('Limpiar restablece el borrador inicial y sus errores', () {
    final vm = app.crearNuevaReserva(app.espacios.espacios.first);
    addTearDown(vm.dispose);
    final inicioInicial = vm.inicio;
    final actividadInicial = vm.actividad;
    expect(vm.tieneCambios, isFalse);
    vm.cambiarAsistentesTexto('0');
    vm.seleccionarActividad('Clases');
    vm.cambiarExtra(vm.extrasDisponibles.first, true);
    expect(vm.continuar(), isFalse);
    expect(vm.tieneCambios, isTrue);
    vm.limpiar();
    expect(vm.tieneCambios, isFalse);
    expect(vm.errores, isEmpty);
    expect(vm.error, isNull);
    expect(vm.inicio, inicioInicial);
    expect(vm.actividad, actividadInicial);
    expect(vm.extrasSeleccionados, isEmpty);
  });

  test('Confirma con el reloj actual y conserva los datos si falla', () {
    var reloj = DateTime(2026, 11, 13, 8);
    final otra = AppDependencias(reloj: () => reloj);
    addTearDown(otra.dispose);
    otra.sesion.iniciar(otra.usuariosRepository.inicial);
    final vm = otra.crearNuevaReserva(otra.espacios.espacios.first);
    addTearDown(vm.dispose);
    expect(vm.continuar(), isTrue);
    final inicio = vm.inicio;
    reloj = vm.fin!.add(const Duration(minutes: 1));
    expect(vm.confirmar(), isNull);
    expect(vm.errores['inicio'], isNotNull);
    expect(vm.inicio, inicio);
    expect(otra.reservasRepository.todas, hasLength(2));
  });

  test(
    'Una sesión distinta no puede confirmar un borrador de otro usuario',
    () {
      final vm = app.crearNuevaReserva(app.espacios.espacios.first);
      addTearDown(vm.dispose);
      expect(vm.continuar(), isTrue);
      final nueva = app.usuariosRepository.registrar(
        nombre: 'Otra Persona',
        nombreUsuario: 'otra_persona',
        correo: 'otra@correo.es',
        contrasena: 'padel5678',
      )!;
      app.sesion.iniciar(nueva);
      expect(vm.confirmar(), isNull);
      expect(vm.error, contains('sesión'));
      expect(app.reservasRepository.delUsuarioActual, isEmpty);
      expect(app.reservasRepository.todas, hasLength(2));
    },
  );
}
