import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/data/repositories/usuarios_repository.dart';
import 'package:proyecto/data/services/datos_demo.dart';
import 'package:proyecto/data/services/datos_simulados_service.dart';
import 'package:proyecto/domain/validaciones/reglas_acceso.dart';
import 'package:proyecto/ui/core/sesion_view_model.dart';

void main() {
  late DatosSimuladosService servicio;
  late UsuariosRepository usuarios;
  late SesionViewModel sesion;

  setUp(() {
    servicio = DatosSimuladosService(reloj: () => DateTime(2026, 11, 27, 8));
    usuarios = UsuariosRepository(servicio);
    sesion = SesionViewModel(usuarios);
  });

  tearDown(() {
    sesion.dispose();
    usuarios.dispose();
    servicio.dispose();
  });

  test('Comprueba los nombres iniciales sin distinguir mayúsculas', () {
    expect(usuarios.nombreUsuarioRegistrado('  ALEX '), isTrue);
    expect(usuarios.nombreUsuarioRegistrado('Marta'), isTrue);
    expect(usuarios.nombreUsuarioRegistrado('libre_27'), isFalse);
    expect(usuarios.buscarPorIdentificador(' ALEX ')?.id, 'alex');
    expect(
      usuarios.buscarPorIdentificador(' ALEX.GARCIA@BOLAVA.ES ')?.id,
      'alex',
    );
  });

  test('El acceso admite nombre de usuario o correo y exige su contraseña', () {
    for (final identificador in [' ALEX ', ' ALEX.GARCIA@BOLAVA.ES ']) {
      expect(
        usuarios.autenticar(identificador, DatosDemo.contrasenaInicial)?.id,
        'alex',
      );
      expect(usuarios.autenticar(identificador, 'incorrecta'), isNull);
      expect(
        usuarios.autenticar(identificador, '${DatosDemo.contrasenaInicial} '),
        isNull,
      );
    }
    expect(
      usuarios.autenticar('desconocido', DatosDemo.contrasenaInicial),
      isNull,
    );
    expect(sesion.usuario, isNull);
  });

  test('La cuenta de demostración admin inicia sesión con admin', () {
    expect(usuarios.buscarPorIdentificador('admin')?.id, 'admin');
    expect(usuarios.autenticar('admin', 'admin')?.id, 'admin');
    expect(usuarios.autenticar('admin', 'incorrecta'), isNull);
  });

  test('El alta normaliza el alias y correo y los reserva inmediatamente', () {
    final nueva = usuarios.registrar(
      nombre: '  Lola Torres  ',
      nombreUsuario: '  Lola.Padel  ',
      correo: '  LOLA@BOLAVA.ES  ',
      contrasena: 'MiClave12',
    );
    expect(nueva, isNotNull);
    expect(nueva!.nombre, 'Lola Torres');
    expect(nueva.nombreUsuario, 'lola.padel');
    expect(nueva.correo, 'lola@bolava.es');
    expect(nueva.iniciales, 'LT');
    expect(usuarios.nombreUsuarioRegistrado('LOLA.PADEL'), isTrue);
    expect(usuarios.correoRegistrado('LOLA@BOLAVA.ES'), isTrue);
    expect(usuarios.autenticar('LOLA.PADEL', 'MiClave12')?.id, nueva.id);
    expect(usuarios.autenticar('lola@bolava.es', 'MiClave12')?.id, nueva.id);
    expect(usuarios.autenticar('lola.padel', 'miclave12'), isNull);
    expect(sesion.iniciar(nueva), isTrue);
    expect(sesion.usuario?.nombreUsuario, 'lola.padel');
    sesion.cerrar();
    expect(sesion.usuario, isNull);
  });

  test('El alta impide nombres y correos duplicados por separado', () {
    final iniciales = usuarios.todos.length;
    expect(
      usuarios.registrar(
        nombre: 'Otra Persona',
        nombreUsuario: ' ALEX ',
        correo: 'otro@bolava.es',
        contrasena: 'clave123',
      ),
      isNull,
    );
    expect(
      usuarios.registrar(
        nombre: 'Otra Persona',
        nombreUsuario: 'otro',
        correo: ' ALEX.GARCIA@BOLAVA.ES ',
        contrasena: 'clave123',
      ),
      isNull,
    );
    expect(usuarios.todos.length, iniciales);
  });

  test('No admite un alta con alias, correo o contraseña no válidos', () {
    for (final alias in ['', 'ab', 'a@b', 'con espacio', 'álex', 'a' * 21]) {
      expect(
        usuarios.registrar(
          nombre: 'Lola Torres',
          nombreUsuario: alias,
          correo: 'lola@bolava.es',
          contrasena: 'clave123',
        ),
        isNull,
      );
    }
    expect(
      usuarios.registrar(
        nombre: 'Lola Torres',
        nombreUsuario: 'lola',
        correo: 'sin-correo',
        contrasena: 'clave123',
      ),
      isNull,
    );
    for (final contrasena in ['', '      ', '12345']) {
      expect(
        usuarios.registrar(
          nombre: 'Lola Torres',
          nombreUsuario: 'lola',
          correo: 'lola@bolava.es',
          contrasena: contrasena,
        ),
        isNull,
      );
    }
    expect(usuarios.todos.length, DatosDemo.usuarios.length);
  });

  test('La contraseña mantiene sus espacios y nunca forma parte del DTO', () {
    final nueva = usuarios.registrar(
      nombre: 'Lola Torres',
      nombreUsuario: 'lola',
      correo: 'lola@bolava.es',
      contrasena: ' clave123 ',
    )!;
    expect(usuarios.autenticar('lola', ' clave123 ')?.id, nueva.id);
    expect(usuarios.autenticar('lola', 'clave123'), isNull);
    final mapa = servicio.obtenerUsuarios().last.toMap();
    expect(mapa.keys, isNot(contains('contrasena')));
    expect(mapa.values, isNot(contains(' clave123 ')));
  });

  test('Restablecer elimina cuentas y contraseñas creadas en memoria', () {
    final nueva = usuarios.registrar(
      nombre: 'Lola Torres',
      nombreUsuario: 'lola',
      correo: 'lola@bolava.es',
      contrasena: 'clave123',
    )!;
    sesion.iniciar(nueva);
    servicio.restablecer();
    expect(sesion.usuario, isNull);
    expect(usuarios.nombreUsuarioRegistrado('lola'), isFalse);
    expect(usuarios.autenticar('lola', 'clave123'), isNull);
    expect(servicio.comprobarContrasena(nueva.id, 'clave123'), isFalse);
    expect(
      usuarios.autenticar('alex', DatosDemo.contrasenaInicial)?.id,
      'alex',
    );
  });

  test(
    'Las reglas distinguen identificadores y respetan la contraseña exacta',
    () {
      expect(ReglasAcceso.validarNombreUsuario('Pista_01.abc'), isNull);
      expect(ReglasAcceso.validarIdentificador('marta'), isNull);
      expect(ReglasAcceso.validarIdentificador('marta@bolava.es'), isNull);
      expect(ReglasAcceso.validarIdentificador('marta@'), isNotNull);
      expect(ReglasAcceso.validarIdentificador(''), isNotNull);
      expect(ReglasAcceso.validarContrasena(' abcde'), isNull);
      expect(ReglasAcceso.validarContrasena('      '), isNotNull);
    },
  );
}
