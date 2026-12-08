import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:proyecto/main.dart';

import 'package:proyecto/ui/acceso/ui/login_screen.dart';

import 'package:proyecto/ui/core/theme/app_colores.dart';
import 'package:proyecto/ui/core/theme/app_tema.dart';

import 'package:proyecto/ui/core/ui/reserva_tarjeta.dart';

import 'package:proyecto/ui/inicio/ui/inicio_screen.dart';

import 'package:proyecto/ui/perfil/ui/perfil_screen.dart';

import 'package:proyecto/ui/reservas/ui/nueva_reserva_screen.dart';
import 'package:proyecto/ui/reservas/ui/revision_reserva_screen.dart';
import 'package:proyecto/ui/reservas/ui/mis_reservas_screen.dart';

void restaurarPreferencias() {
  datosPrueba.sesion.preferencias.cambiarTema(ThemeMode.light);

  datosPrueba.sesion.preferencias.cambiarAvisosReservas(false);

  datosPrueba.sesion.preferencias.cambiarHorarioFavorito('Tarde');

  datosPrueba.sesion.preferencias.cambiarEscalaTexto(1);

  datosPrueba.sesion.preferencias.cambiarApoyoDaltonismo(false);

  datosPrueba.sesion.preferencias.cambiarReducirEfectos(false);
}

Future<void> pulsar(WidgetTester tester, String texto) async {
  final boton = find.text(texto);

  await tester.ensureVisible(boton);

  await tester.tap(boton);

  await tester.pumpAndSettle();
}

Future<void> elegir<T>(WidgetTester tester, String opcion) async {
  final campo = find.byType(DropdownButtonFormField<T>);

  await tester.ensureVisible(campo);

  await tester.tap(campo);

  await tester.pumpAndSettle();

  await tester.tap(find.text(opcion).last);

  await tester.pumpAndSettle();
}

Future<void> abrirPerfil(WidgetTester tester) async {
  datosPrueba.sesion.cerrar();
  await pumpApp(tester, const MyApp());

  await rellenarAcceso(tester);

  await pulsar(tester, 'Entrar');

  await pulsar(tester, 'Perfil');
}

Future<void> prepararReserva(WidgetTester tester) async {
  await pulsar(tester, 'Explorar');

  final catalogo = datosPrueba.espacios;
  for (final dia in catalogo.semana) {
    final indices = dia.franjas.asMap().entries.where(
      (e) =>
          e.value.libre &&
          (datosPrueba.sesion.preferencias.horarioFavorito.value == 'Noche'
              ? e.value.inicio.hour >= 18
              : (datosPrueba.sesion.preferencias.horarioFavorito.value ==
                        'Mañana'
                    ? e.value.inicio.hour < 12
                    : e.value.inicio.hour >= 12 && e.value.inicio.hour < 18)),
    );
    if (indices.isNotEmpty) {
      catalogo.seleccionarDia(dia.fecha);
      catalogo.seleccionarTurno(indices.first.key);
      break;
    }
  }
  await tester.pumpAndSettle();
  final pista = find.byKey(const ValueKey<String>('espacio-card-central'));

  await tester.ensureVisible(pista);

  await tester.tap(pista);

  await tester.pumpAndSettle();

  final reservar = find.widgetWithText(FilledButton, 'Reservar').first;

  await tester.ensureVisible(reservar);

  await tester.tap(reservar);

  await tester.pumpAndSettle();

  expect(find.byType(NuevaReservaScreen), findsOneWidget);
}

void comprobarHorario(String horario) {
  expect(
    find.descendant(
      of: find.byType(DropdownButtonFormField<String>),

      matching: find.text(horario),
    ),

    findsOneWidget,
  );
}

void comprobarHoraInicio(WidgetTester tester, int hora) {
  final selector = find.byWidgetPredicate(
    (w) =>
        w is DropdownButtonFormField<int> &&
        w.decoration.labelText == 'Hora de inicio',
  );
  expect(
    tester.widget<DropdownButtonFormField<int>>(selector).initialValue,
    hora,
  );
}

Future<void> cerrarSesion(WidgetTester tester) async {
  await pulsar(tester, 'Cerrar sesión');
  expect(find.byType(AlertDialog), findsOneWidget);
  await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
  await tester.pumpAndSettle();
}

void comprobarPreferencias({
  ThemeMode tema = ThemeMode.light,
  bool avisos = false,
  String horario = 'Tarde',
  double escala = 1,
  bool daltonismo = false,
  bool reducirEfectos = false,
}) {
  expect(datosPrueba.sesion.preferencias.tema.value, tema);
  expect(datosPrueba.sesion.preferencias.avisosReservas.value, avisos);
  expect(datosPrueba.sesion.preferencias.horarioFavorito.value, horario);
  expect(datosPrueba.sesion.preferencias.escalaTexto.value, escala);
  expect(datosPrueba.sesion.preferencias.apoyoDaltonismo.value, daltonismo);
  expect(datosPrueba.sesion.preferencias.reducirEfectos.value, reducirEfectos);
}

void comprobarAccesoLimpio(WidgetTester tester) {
  expect(find.byType(LoginScreen), findsOneWidget);
  expect(datosPrueba.sesion.usuario, isNull);
  expect(
    tester
        .widgetList<TextFormField>(find.byType(TextFormField))
        .map((campo) => campo.controller!.text),
    ['', ''],
  );
  comprobarPreferencias();
  final contexto = tester.element(find.byType(LoginScreen));
  expect(Theme.of(contexto).brightness, Brightness.light);
  expect(MediaQuery.textScalerOf(contexto).scale(10), closeTo(12, 0.001));
  expect(MediaQuery.disableAnimationsOf(contexto), isFalse);
  expect(Navigator.of(contexto).canPop(), isFalse);
}

Future<void> iniciarSesionEnPerfil(
  WidgetTester tester,
  String identificador,
) async {
  await rellenarAcceso(tester, identificador: identificador);
  await pulsar(tester, 'Entrar');
  await pulsar(tester, 'Perfil');
  expect(find.byType(PerfilScreen), findsOneWidget);
}

void main() {
  setUp(prepararDatos);

  setUp(restaurarPreferencias);

  tearDown(restaurarPreferencias);

  testWidgets(
    'Cada perfil recupera sus seis ajustes sin aplicarlos al acceso',
    (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      tester.platformDispatcher.textScaleFactorTestValue = 1.2;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      datosPrueba.sesion.cerrar();
      await pumpApp(tester, const MyApp());
      comprobarAccesoLimpio(tester);

      await iniciarSesionEnPerfil(tester, 'alex');
      comprobarPreferencias();
      await elegir<ThemeMode>(tester, 'Oscuro');
      await elegir<String>(tester, 'Noche');
      await tester.ensureVisible(find.byType(CheckboxListTile));
      await tester.tap(find.byType(CheckboxListTile));
      tester.widget<Slider>(find.byType(Slider)).onChanged!(1.4);
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.widgetWithText(SwitchListTile, 'Apoyo para daltonismo rojo-verde'),
      );
      await tester.tap(
        find.widgetWithText(SwitchListTile, 'Apoyo para daltonismo rojo-verde'),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('reducir-efectos')));
      await tester.tap(find.byKey(const Key('reducir-efectos')));
      await tester.pumpAndSettle();

      void comprobarAlex() => comprobarPreferencias(
        tema: ThemeMode.dark,
        avisos: true,
        horario: 'Noche',
        escala: 1.4,
        daltonismo: true,
        reducirEfectos: true,
      );

      comprobarAlex();
      await pulsar(tester, 'Cerrar sesión');
      await pulsar(tester, 'Cancelar');
      expect(datosPrueba.sesion.usuario!.id, 'alex');
      comprobarAlex();
      await cerrarSesion(tester);
      comprobarAccesoLimpio(tester);

      await iniciarSesionEnPerfil(tester, 'marta.soler@bolava.es');
      expect(datosPrueba.sesion.usuario!.id, 'marta');
      comprobarPreferencias();
      await elegir<ThemeMode>(tester, 'Sistema');
      await elegir<String>(tester, 'Mañana');
      tester.widget<Slider>(find.byType(Slider)).onChanged!(0.9);
      await tester.pumpAndSettle();

      void comprobarMarta() => comprobarPreferencias(
        tema: ThemeMode.system,
        horario: 'Mañana',
        escala: 0.9,
      );

      comprobarMarta();
      await cerrarSesion(tester);
      comprobarAccesoLimpio(tester);

      await iniciarSesionEnPerfil(tester, 'alex.garcia@bolava.es');
      comprobarAlex();
      final contextoAlex = tester.element(find.byType(PerfilScreen));
      expect(Theme.of(contextoAlex).brightness, Brightness.dark);
      expect(
        MediaQuery.textScalerOf(contextoAlex).scale(10),
        closeTo(16.8, 0.001),
      );
      expect(MediaQuery.disableAnimationsOf(contextoAlex), isTrue);
      expect(tester.widget<Slider>(find.byType(Slider)).value, 1.4);
      comprobarHorario('Noche');
      await cerrarSesion(tester);
      comprobarAccesoLimpio(tester);

      await iniciarSesionEnPerfil(tester, 'marta');
      comprobarMarta();
      final contextoMarta = tester.element(find.byType(PerfilScreen));
      expect(Theme.of(contextoMarta).brightness, Brightness.dark);
      expect(
        MediaQuery.textScalerOf(contextoMarta).scale(10),
        closeTo(10.8, 0.001),
      );
      expect(MediaQuery.disableAnimationsOf(contextoMarta), isFalse);
      comprobarHorario('Mañana');
      await cerrarSesion(tester);
      comprobarAccesoLimpio(tester);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('La apariencia se conserva al navegar y se retira al salir', (
    tester,
  ) async {
    await abrirPerfil(tester);

    await elegir<ThemeMode>(tester, 'Oscuro');

    expect(
      Theme.of(tester.element(find.byType(PerfilScreen))).brightness,

      Brightness.dark,
    );

    await pulsar(tester, 'Inicio');

    expect(
      Theme.of(tester.element(find.byType(InicioScreen))).brightness,

      Brightness.dark,
    );

    await pulsar(tester, 'Perfil');

    await elegir<String>(tester, 'Noche');
    datosPrueba.sesion.preferencias.cambiarAvisosReservas(true);
    await pulsar(tester, 'Cerrar sesión');
    expect(find.byType(AlertDialog), findsOneWidget);
    await pulsar(tester, 'Cancelar');
    expect(find.byType(PerfilScreen), findsOneWidget);
    expect(datosPrueba.sesion.usuario, isNotNull);
    expect(datosPrueba.sesion.preferencias.horarioFavorito.value, 'Noche');
    expect(datosPrueba.sesion.preferencias.avisosReservas.value, isTrue);
    await cerrarSesion(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(datosPrueba.sesion.usuario, isNull);
    expect(datosPrueba.sesion.preferencias.horarioFavorito.value, 'Tarde');
    expect(datosPrueba.sesion.preferencias.avisosReservas.value, isFalse);

    expect(
      Theme.of(tester.element(find.byType(TextFormField).first)).brightness,

      Brightness.light,
    );

    expect(
      Navigator.of(tester.element(find.byType(LoginScreen))).canPop(),

      isFalse,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('La apariencia Sistema sigue los cambios del dispositivo', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;

    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await abrirPerfil(tester);

    expect(
      Theme.of(tester.element(find.byType(PerfilScreen))).brightness,

      Brightness.light,
    );

    await elegir<ThemeMode>(tester, 'Sistema');

    expect(
      Theme.of(tester.element(find.byType(PerfilScreen))).brightness,

      Brightness.dark,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;

    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(PerfilScreen))).brightness,

      Brightness.light,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('El tamaño de texto se aplica a toda la aplicación', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.2;

    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    datosPrueba.sesion.cerrar();
    await pumpApp(tester, const MyApp());

    expect(
      MediaQuery.textScalerOf(tester.element(find.byType(LoginScreen)))
          .scale(10),

      12,
    );

    await abrirPerfil(tester);

    final controlTexto = tester.widget<Slider>(find.byType(Slider));

    controlTexto.onChanged!(1.4);

    await tester.pumpAndSettle();

    expect(datosPrueba.sesion.preferencias.escalaTexto.value, 1.4);

    expect(
      MediaQuery.textScalerOf(tester.element(find.byType(PerfilScreen)))
          .scale(10),

      closeTo(16.8, 0.0001),
    );

    expect(find.text('Tamaño del texto: 140 %'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('El apoyo para daltonismo cambia los colores de los estados', (
    tester,
  ) async {
    await pumpApp(
      tester,

      MaterialApp(
        theme: AppTema.claro,

        home: const ReservaTarjeta(
          nombreEspacio: 'Pista Central',

          fecha: 'Hoy',

          hora: '18:00',
        ),
      ),
    );

    final chipAntes = tester.widget<Chip>(find.byType(Chip));

    expect(chipAntes.labelStyle?.color, AppColores.exito);

    datosPrueba.sesion.preferencias.cambiarApoyoDaltonismo(true);

    await pumpApp(
      tester,

      MaterialApp(
        theme: AppTema.claroAccesible,

        home: const ReservaTarjeta(
          nombreEspacio: 'Pista Central',

          fecha: 'Hoy',

          hora: '18:00',
        ),
      ),
    );

    await tester.pumpAndSettle();
    final chipDespues = tester.widget<Chip>(find.byType(Chip));

    expect(chipDespues.labelStyle?.color, AppColores.disponibleDaltonismo);

    expect(find.text('Confirmada'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Horario y avisos se aplican al formulario y se conservan al revisar',

    (tester) async {
      await abrirPerfil(tester);

      await elegir<String>(tester, 'Noche');

      final avisos = find.byType(CheckboxListTile);

      await tester.ensureVisible(avisos);

      await tester.tap(avisos);

      await tester.pumpAndSettle();

      expect(tester.widget<CheckboxListTile>(avisos).value, isTrue);

      final sugerencia = datosPrueba.crearNuevaReservaPorId(
        'central',
        horarioFavorito: datosPrueba.sesion.preferencias.horarioFavorito.value,
      )!;
      expect(sugerencia.horario, 'Noche');
      sugerencia.dispose();

      await prepararReserva(tester);

      comprobarHoraInicio(tester, 18);

      expect(find.byKey(const Key('aviso-reserva')), findsOneWidget);

      expect(
        find.text('Comprueba el horario y las condiciones antes de reservar.'),

        findsOneWidget,
      );

      final selectorInicio = find.byWidgetPredicate(
        (w) =>
            w is DropdownButtonFormField<int> &&
            w.decoration.labelText == 'Hora de inicio',
      );
      await tester.ensureVisible(selectorInicio);
      await tester.tap(selectorInicio);
      await tester.pumpAndSettle();
      await tester.tap(find.text('19:00').last);
      await tester.pumpAndSettle();
      comprobarHoraInicio(tester, 19);

      await tester.pageBack();

      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await pulsar(tester, 'Seguir editando');
      comprobarHoraInicio(tester, 19);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await pulsar(tester, 'Descartar cambios');

      await tester.pageBack();

      await tester.pumpAndSettle();

      await pulsar(tester, 'Perfil');

      comprobarHorario('Noche');

      expect(tester.widget<CheckboxListTile>(avisos).value, isTrue);

      await tester.ensureVisible(avisos);

      await tester.tap(avisos);

      await tester.pumpAndSettle();

      await prepararReserva(tester);

      comprobarHoraInicio(tester, 18);

      expect(find.byKey(const Key('aviso-reserva')), findsNothing);

      final reservasAntes =
          datosPrueba.reservasRepository.delUsuarioActual.length;
      await pulsar(tester, 'Continuar');
      expect(find.byType(RevisionReservaScreen), findsOneWidget);
      expect(
        datosPrueba.reservasRepository.delUsuarioActual,
        hasLength(reservasAntes),
      );
      await pulsar(tester, 'Confirmar reserva');
      expect(find.byType(ConfirmacionReservaScreen), findsOneWidget);
      expect(
        datosPrueba.reservasRepository.delUsuarioActual,
        hasLength(reservasAntes + 1),
      );
      expect(
        datosPrueba.reservasRepository.delUsuarioActual.last.inicio.hour,
        18,
      );
      await pulsar(tester, 'Ver mis reservas');
      expect(find.byType(MisReservasScreen), findsOneWidget);
      await pulsar(tester, 'Perfil');
      comprobarHorario('Noche');
      expect(datosPrueba.sesion.preferencias.avisosReservas.value, isFalse);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Acceso, registro y perfil no muestran etiquetas de ejemplo', (
    tester,
  ) async {
    final etiquetas = find.textContaining(
      RegExp(
        r'\b(demo|demostración|simulad[oa]s?|ejemplo|fictici[oa]|de prueba)\b',

        caseSensitive: false,
      ),
    );

    datosPrueba.sesion.cerrar();
    await pumpApp(tester, const MyApp());

    expect(etiquetas, findsNothing);

    await pulsar(tester, 'Registrarse');

    expect(etiquetas, findsNothing);

    final crearCuenta = find.widgetWithText(FilledButton, 'Crear cuenta');

    await tester.ensureVisible(crearCuenta);

    await tester.tap(crearCuenta);

    await tester.pumpAndSettle();

    expect(etiquetas, findsNothing);

    await pulsar(tester, 'Volver al inicio de sesión');

    await rellenarAcceso(tester);

    await pulsar(tester, 'Entrar');

    expect(etiquetas, findsNothing);

    await pulsar(tester, 'Perfil');

    expect(etiquetas, findsNothing);

    expect(tester.takeException(), isNull);
  });
}
