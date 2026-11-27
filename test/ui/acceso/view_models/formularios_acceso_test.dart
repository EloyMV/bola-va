import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/ui/core/app_dependencias.dart';

void main() {
  late AppDependencias app;

  setUp(() => app = AppDependencias(reloj: () => DateTime(2026, 11, 13, 8)));
  tearDown(() => app.dispose());

  test('Acceso inválido conserva el destino y no inventa un usuario', () {
    final vm = app.crearLogin();
    addTearDown(vm.dispose);
    app.sesion.destinoPendiente = '/reservas';
    vm.cambiarNombre('Otra persona');
    expect(vm.entrar(), isNull);
    expect(vm.error, 'Los datos de acceso no son correctos');
    expect(app.sesion.iniciada, isFalse);
    expect(app.sesion.destinoPendiente, '/reservas');
    vm.limpiar();
    expect(vm.nombre, isEmpty);
    expect(vm.correo, isEmpty);
    expect(vm.error, isNull);
    expect(app.sesion.destinoPendiente, '/reservas');
  });

  test('Registro comprueba confirmación y condiciones antes de guardar', () {
    final vm = app.crearRegistro();
    addTearDown(vm.dispose);
    final cantidad = app.usuariosRepository.todos.length;
    vm.cambiarNombre('María Pérez');
    vm.cambiarCorreo('maria@bolava.es');
    vm.cambiarConfirmacionCorreo('otra@bolava.es');
    expect(vm.registrar(), isNull);
    vm.cambiarConfirmacionCorreo('maria@bolava.es');
    expect(vm.registrar(), isNull);
    expect(app.usuariosRepository.todos, hasLength(cantidad));
    expect(app.sesion.iniciada, isFalse);
  });

  test(
    'Alta única normaliza datos y permite acceder desde el mismo repositorio',
    () {
      final registro = app.crearRegistro();
      addTearDown(registro.dispose);
      final cantidad = app.usuariosRepository.todos.length;
      registro.cambiarNombre(' María Pérez ');
      registro.cambiarCorreo(' MARIA@bolava.es ');
      registro.cambiarConfirmacionCorreo(' maria@BOLAVA.ES ');
      registro.cambiarCondiciones(true);
      final usuario = registro.registrar()!;
      expect(usuario.nombre, 'María Pérez');
      expect(usuario.correo, 'maria@bolava.es');
      expect(usuario.id, isNot(app.usuariosRepository.inicial.id));
      expect(registro.registrar(), isNull);
      expect(app.usuariosRepository.todos, hasLength(cantidad + 1));
      expect(app.sesion.iniciada, isFalse);

      final login = app.crearLogin();
      addTearDown(login.dispose);
      login.cargarUsuario(usuario);
      expect(login.mensaje, 'Cuenta creada. Ya puedes iniciar sesión');
      expect(login.entrar()!.id, usuario.id);
      expect(app.sesion.usuario!.id, usuario.id);
    },
  );

  test(
    'Registro rechaza duplicados iniciales y creados ignorando mayúsculas',
    () {
      final primero = app.crearRegistro();
      addTearDown(primero.dispose);
      expect(
        primero.validarCorreo(
          ' ${app.usuariosRepository.inicial.correo.toUpperCase()} ',
        ),
        'Este correo ya está registrado',
      );
      app.usuariosRepository.registrar(
        nombre: 'Otra persona',
        correo: 'otra@bolava.es',
      );
      expect(
        primero.validarCorreo(' OTRA@bolava.es '),
        'Este correo ya está registrado',
      );
    },
  );

  test('Limpiar registro retira los cambios y restablece la casilla', () {
    final registro = app.crearRegistro();
    addTearDown(registro.dispose);
    registro.cambiarNombre('María');
    registro.cambiarCorreo('maria@bolava.es');
    registro.cambiarConfirmacionCorreo('maria@bolava.es');
    registro.cambiarCondiciones(true);
    expect(registro.tieneCambios, isTrue);
    registro.limpiar();
    expect(registro.nombre, isEmpty);
    expect(registro.correo, isEmpty);
    expect(registro.confirmacionCorreo, isEmpty);
    expect(registro.condiciones, isFalse);
    expect(registro.tieneCambios, isFalse);
  });
}
