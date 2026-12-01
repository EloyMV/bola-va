import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/ui/core/app_dependencias.dart';

void main() {
  late AppDependencias app;

  setUp(() => app = AppDependencias(reloj: () => DateTime(2026, 11, 13, 8)));
  tearDown(() => app.dispose());

  test('El acceso comienza sin credenciales ni cambios pendientes', () {
    final vm = app.crearLogin();
    addTearDown(vm.dispose);
    expect(vm.identificador, isEmpty);
    expect(vm.contrasena, isEmpty);
    expect(vm.tieneCambios, isFalse);
    expect(vm.entrar(), isNull);
    expect(app.sesion.iniciada, isFalse);
  });

  test('Contraseña incorrecta conserva los campos y el destino pendiente', () {
    final vm = app.crearLogin();
    addTearDown(vm.dispose);
    app.sesion.destinoPendiente = '/reservas';
    vm.cambiarIdentificador('alex');
    vm.cambiarContrasena('incorrecta');
    expect(vm.entrar(), isNull);
    expect(vm.error, 'Los datos de acceso no son correctos');
    expect(app.sesion.iniciada, isFalse);
    expect(app.sesion.destinoPendiente, '/reservas');
    expect(vm.contrasena, 'incorrecta');
    vm.limpiar();
    expect(vm.identificador, isEmpty);
    expect(vm.contrasena, isEmpty);
    expect(vm.error, isNull);
    expect(app.sesion.destinoPendiente, '/reservas');
  });

  for (final identificador in [' ALEX ', ' ALEX.GARCIA@BOLAVA.ES ']) {
    test('Acceso con usuario o correo normalizado: $identificador', () {
      final vm = app.crearLogin(
        identificadorInicial: identificador,
        contrasenaInicial: 'padel1234',
      );
      addTearDown(vm.dispose);
      expect(vm.entrar()?.id, app.usuariosRepository.inicial.id);
      expect(app.sesion.iniciada, isTrue);
    });
  }

  test('Registro comprueba contraseña y condiciones antes de guardar', () {
    final vm = app.crearRegistro();
    addTearDown(vm.dispose);
    final cantidad = app.usuariosRepository.todos.length;
    vm.cambiarNombre('María Pérez');
    vm.cambiarNombreUsuario('maria');
    vm.cambiarCorreo('maria@bolava.es');
    vm.cambiarContrasena('123');
    vm.cambiarCondiciones(true);
    expect(vm.registrar(), isNull);
    vm.cambiarContrasena('clave1234');
    vm.cambiarCondiciones(false);
    expect(vm.registrar(), isNull);
    expect(app.usuariosRepository.todos, hasLength(cantidad));
    expect(app.sesion.iniciada, isFalse);
  });

  test(
    'Alta normalizada requiere escribir la contraseña de nuevo para entrar',
    () {
      final registro = app.crearRegistro();
      addTearDown(registro.dispose);
      final cantidad = app.usuariosRepository.todos.length;
      registro.cambiarNombre(' María Pérez ');
      registro.cambiarNombreUsuario(' MARIA.PEREZ ');
      registro.cambiarCorreo(' MARIA@bolava.es ');
      registro.cambiarContrasena('clave1234');
      registro.cambiarCondiciones(true);
      final usuario = registro.registrar()!;
      expect(usuario.nombre, 'María Pérez');
      expect(usuario.nombreUsuario, 'maria.perez');
      expect(usuario.correo, 'maria@bolava.es');
      expect(usuario.id, isNot(app.usuariosRepository.inicial.id));
      expect(registro.registrar(), isNull);
      expect(app.usuariosRepository.todos, hasLength(cantidad + 1));
      expect(app.sesion.iniciada, isFalse);

      final login = app.crearLogin();
      addTearDown(login.dispose);
      login.cargarUsuario(usuario);
      expect(login.mensaje, 'Cuenta creada. Ya puedes iniciar sesión');
      expect(login.identificador, 'maria.perez');
      expect(login.contrasena, isEmpty);
      expect(login.entrar(), isNull);
      login.cambiarContrasena('clave1234');
      expect(login.entrar()!.id, usuario.id);
      expect(app.sesion.usuario!.id, usuario.id);
    },
  );

  test('Disponibilidad detecta usuarios iniciales y nuevos sin distinguir mayúsculas', () {
    final registro = app.crearRegistro();
    addTearDown(registro.dispose);
    registro.cambiarNombreUsuario(' ALEX ');
    expect(registro.nombreUsuarioDisponible, isFalse);
    expect(
      registro.validarNombreUsuario(registro.nombreUsuario),
      'Este nombre de usuario ya está registrado',
    );
    registro.cambiarNombreUsuario('otro_usuario');
    expect(registro.nombreUsuarioDisponible, isTrue);
    app.usuariosRepository.registrar(
      nombre: 'Otra persona',
      nombreUsuario: 'otro_usuario',
      correo: 'otra@bolava.es',
      contrasena: 'clave1234',
    );
    expect(
      registro.validarNombreUsuario(' OTRO_USUARIO '),
      'Este nombre de usuario ya está registrado',
    );
    expect(
      registro.validarCorreo(' OTRA@bolava.es '),
      'Este correo ya está registrado',
    );
    registro.cambiarNombre('María');
    registro.cambiarCorreo('maria@bolava.es');
    registro.cambiarContrasena('clave1234');
    registro.cambiarCondiciones(true);
    expect(registro.registrar(), isNull);
  });

  test('Limpiar registro restablece todos los valores y la disponibilidad', () {
    final registro = app.crearRegistro();
    addTearDown(registro.dispose);
    registro.cambiarNombre('María');
    registro.cambiarNombreUsuario('maria');
    registro.cambiarCorreo('maria@bolava.es');
    registro.cambiarContrasena('clave1234');
    registro.cambiarCondiciones(true);
    expect(registro.tieneCambios, isTrue);
    registro.limpiar();
    expect(registro.nombre, isEmpty);
    expect(registro.nombreUsuario, isEmpty);
    expect(registro.correo, isEmpty);
    expect(registro.contrasena, isEmpty);
    expect(registro.condiciones, isFalse);
    expect(registro.nombreUsuarioDisponible, isFalse);
    expect(registro.tieneCambios, isFalse);
  });
}
