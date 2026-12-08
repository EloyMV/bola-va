import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/ui/core/app_dependencias.dart';
import 'package:proyecto/ui/core/theme/preferencias_usuario.dart';

void comprobarAjustes(AppDependencias app, PreferenciasUsuario esperados) {
  final actuales = app.sesion.preferencias.actuales;
  expect(actuales.tema, esperados.tema);
  expect(actuales.avisosReservas, esperados.avisosReservas);
  expect(actuales.horarioFavorito, esperados.horarioFavorito);
  expect(actuales.escalaTexto, esperados.escalaTexto);
  expect(actuales.apoyoDaltonismo, esperados.apoyoDaltonismo);
  expect(actuales.reducirEfectos, esperados.reducirEfectos);
}

void main() {
  late AppDependencias app;
  const ajustesAlex = PreferenciasUsuario(
    tema: ThemeMode.dark,
    avisosReservas: true,
    horarioFavorito: 'Noche',
    escalaTexto: 1.5,
    apoyoDaltonismo: true,
    reducirEfectos: true,
  );

  setUp(() {
    app = AppDependencias(reloj: () => DateTime(2026, 11, 13, 8));
  });
  tearDown(() {
    app.dispose();
  });

  test(
    'Cambiar de sesión intercambia únicamente los ajustes de cada usuario',
    () {
      final usuarios = app.usuariosRepository;
      final alex = usuarios.buscarPorId('alex')!;
      final marta = usuarios.buscarPorId('marta')!;
      app.sesion.iniciar(alex);
      app.sesion.preferencias.aplicar(ajustesAlex);

      // Repetir el usuario activo no debe reemplazar sus cambios por un valor viejo.
      app.sesion.iniciar(alex);
      comprobarAjustes(app, ajustesAlex);
      app.sesion.iniciar(marta);
      comprobarAjustes(app, const PreferenciasUsuario());
      app.sesion.preferencias.cambiarHorarioFavorito('Mañana');
      app.sesion.cerrar();
      comprobarAjustes(app, const PreferenciasUsuario());

      app.sesion.iniciar(alex);
      comprobarAjustes(app, ajustesAlex);
      app.sesion.iniciar(marta);
      comprobarAjustes(
        app,
        const PreferenciasUsuario(horarioFavorito: 'Mañana'),
      );
    },
  );

  test('Registrar otra cuenta no reinicia los ajustes del usuario activo', () {
    final usuarios = app.usuariosRepository;
    app.sesion.iniciar(usuarios.inicial);
    app.sesion.preferencias.aplicar(ajustesAlex);
    final nuevoUsuario = usuarios.registrar(
      nombre: 'Eva Pons',
      nombreUsuario: 'eva.pons',
      correo: 'eva.pons@correo.es',
      contrasena: 'partida123',
    )!;

    expect(app.sesion.usuario!.id, 'alex');
    comprobarAjustes(app, ajustesAlex);
    app.sesion.iniciar(nuevoUsuario);
    comprobarAjustes(app, const PreferenciasUsuario());
    app.sesion.iniciar(usuarios.inicial);
    comprobarAjustes(app, ajustesAlex);
  });

  test('Una cuenta nueva no hereda ajustes de un identificador eliminado', () {
    final usuarios = app.usuariosRepository;
    final anterior = usuarios.registrar(
      nombre: 'Eva Pons',
      nombreUsuario: 'eva.pons',
      correo: 'eva.pons@correo.es',
      contrasena: 'partida123',
    )!;
    app.sesion.iniciar(anterior);
    app.sesion.preferencias.aplicar(ajustesAlex);
    app.sesion.cerrar();
    comprobarAjustes(app, const PreferenciasUsuario());

    app.servicio.restablecer();
    expect(usuarios.buscarPorId(anterior.id), isNull);
    final nueva = usuarios.registrar(
      nombre: 'Lucía Gil',
      nombreUsuario: 'lucia.gil',
      correo: 'lucia.gil@correo.es',
      contrasena: 'partida456',
    )!;
    expect(nueva.id, anterior.id);
    app.sesion.iniciar(nueva);
    comprobarAjustes(app, const PreferenciasUsuario());
  });
}
