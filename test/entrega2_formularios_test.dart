import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/acceso/ui/login_screen.dart';
import 'package:proyecto/ui/acceso/ui/registro_screen.dart';
import 'package:proyecto/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:proyecto/ui/espacios/ui/espacios_screen.dart';
import 'package:proyecto/ui/perfil/ui/perfil_screen.dart';
import 'package:proyecto/ui/reservas/ui/nueva_reserva_screen.dart';
import 'package:proyecto/ui/reservas/ui/mis_reservas_screen.dart';
import 'package:proyecto/ui/reservas/ui/revision_reserva_screen.dart';
import 'package:proyecto/ui/core/ui/reserva_tarjeta.dart';

import 'soporte/aplicacion_prueba.dart';

Future<void> pulsar(WidgetTester tester, Finder control) async {
  await tester.ensureVisible(control);
  await tester.tap(control);
  await tester.pumpAndSettle();
}

Future<void> escribir(
  WidgetTester tester,
  String etiqueta,
  String texto,
) async {
  final campo = find.widgetWithText(TextFormField, etiqueta);
  await tester.ensureVisible(campo);
  await tester.enterText(campo, texto);
  await tester.pumpAndSettle();
}

void elegirTurnoLibre() {
  final catalogo = datosPrueba.espacios;
  for (final dia in catalogo.semana) {
    final indice = dia.franjas.indexWhere((f) => f.libre && f.fin.minute == 0);
    if (indice >= 0) {
      catalogo.seleccionarDia(dia.fecha);
      catalogo.seleccionarTurno(indice);
      return;
    }
  }
  fail('Falta una franja libre en los datos iniciales.');
}

void main() {
  setUp(() => prepararDatos(iniciarSesion: false));

  testWidgets(
    'Explorar, registrar, recuperar reserva pendiente y guardar solo para la cuenta nueva',
    (tester) async {
      elegirTurnoLibre();
      await pumpApp(tester, const MyApp());
      await pulsar(tester, find.text('Explorar espacios'));
      expect(find.byType(EspaciosScreen), findsOneWidget);
      expect(datosPrueba.sesion.iniciada, isFalse);
      await pulsar(tester, find.byKey(const ValueKey('espacio-card-central')));
      await pulsar(tester, find.widgetWithText(FilledButton, 'Reservar'));
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(datosPrueba.sesion.destinoPendiente, '/espacios/central/reservar');
      await pulsar(tester, find.text('Registrarse'));
      expect(find.byType(RegistroScreen), findsOneWidget);
      await escribir(tester, 'Nombre y apellidos', 'Eva Pons');
      await escribir(tester, 'Nombre de usuario', 'eva.pons');
      await escribir(tester, 'Correo electrónico', ' eva@bolava.es ');
      await escribir(tester, 'Contraseña', 'partida123');
      await pulsar(
        tester,
        find.widgetWithText(CheckboxListTile, 'Acepto las condiciones de uso'),
      );
      await pulsar(tester, find.widgetWithText(FilledButton, 'Crear cuenta'));
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        find.text('Cuenta creada. Ya puedes iniciar sesión'),
        findsOneWidget,
      );
      expect(datosPrueba.sesion.iniciada, isFalse);
      expect(datosPrueba.sesion.destinoPendiente, '/espacios/central/reservar');
      await escribir(tester, 'Contraseña', 'partida123');
      await pulsar(tester, find.widgetWithText(FilledButton, 'Entrar'));
      expect(find.byType(NuevaReservaScreen), findsOneWidget);
      expect(datosPrueba.sesion.usuario!.nombre, 'Eva Pons');
      expect(datosPrueba.reservasRepository.delUsuarioActual, isEmpty);
      await escribir(tester, 'Número de asistentes', '2');
      await pulsar(
        tester,
        find.widgetWithText(CheckboxListTile, 'Alquiler de raquetas'),
      );
      await pulsar(tester, find.widgetWithText(FilledButton, 'Continuar'));
      expect(find.byType(RevisionReservaScreen), findsOneWidget);
      expect(datosPrueba.reservasRepository.delUsuarioActual, isEmpty);
      await pulsar(tester, find.text('Volver a editar'));
      expect(
        tester
            .widget<CheckboxListTile>(
              find.widgetWithText(CheckboxListTile, 'Alquiler de raquetas'),
            )
            .value,
        isTrue,
      );
      expect(
        tester
            .widget<TextFormField>(
              find.widgetWithText(TextFormField, 'Número de asistentes'),
            )
            .controller!
            .text,
        '2',
      );
      await pulsar(tester, find.widgetWithText(FilledButton, 'Continuar'));
      await pulsar(
        tester,
        find.widgetWithText(FilledButton, 'Confirmar reserva'),
      );
      expect(find.text('Reserva confirmada'), findsOneWidget);
      expect(find.byType(RevisionReservaScreen), findsNothing);
      expect(find.byType(NuevaReservaScreen), findsNothing);
      expect(datosPrueba.reservasRepository.delUsuarioActual, hasLength(1));
      final guardada = datosPrueba.reservasRepository.delUsuarioActual.single;
      expect(guardada.usuario.nombre, 'Eva Pons');
      expect(guardada.asistentes, hasLength(2));
      expect(guardada.extras, hasLength(1));
      expect(
        Navigator.of(tester.element(find.text('Reserva confirmada'))).canPop(),
        isTrue,
      );
      await pulsar(tester, find.text('Ver mis reservas'));
      expect(
        Navigator.of(tester.element(find.byType(MisReservasScreen))).canPop(),
        isFalse,
      );
      expect(find.byType(ReservaTarjeta), findsOneWidget);
      await pulsar(tester, find.text('Perfil'));
      expect(find.byType(PerfilScreen), findsOneWidget);
      expect(find.text('Eva Pons'), findsOneWidget);
      expect(find.text('@eva.pons'), findsOneWidget);
      expect(find.text('eva@bolava.es'), findsOneWidget);
      await pulsar(
        tester,
        find.widgetWithText(OutlinedButton, 'Cerrar sesión'),
      );
      await pulsar(tester, find.widgetWithText(FilledButton, 'Cerrar sesión'));
      expect(datosPrueba.sesion.usuario, isNull);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        Navigator.of(tester.element(find.byType(LoginScreen))).canPop(),
        isFalse,
      );
      for (final campo in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(campo.controller!.text, isEmpty);
      }
      await rellenarAcceso(tester);
      await pulsar(tester, find.widgetWithText(FilledButton, 'Entrar'));
      expect(datosPrueba.sesion.usuario!.id, 'alex');
      expect(datosPrueba.reservasRepository.delUsuarioActual, hasLength(2));
      expect(datosPrueba.reservasRepository.buscarPropia(guardada.id), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Atrás desde una reserva recuperada vuelve al detalle y protege cambios',
    (tester) async {
      elegirTurnoLibre();
      datosPrueba.sesion.solicitarDestino(
        '/espacios/central/reservar',
        turno: datosPrueba.espacios.turno,
      );
      await pumpApp(tester, const MyApp());
      await rellenarAcceso(tester);
      await pulsar(tester, find.widgetWithText(FilledButton, 'Entrar'));
      expect(find.byType(NuevaReservaScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(EspacioDetalleScreen), findsOneWidget);
      await pulsar(tester, find.widgetWithText(FilledButton, 'Reservar'));
      await escribir(tester, 'Número de asistentes', '1');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar los cambios?'), findsOneWidget);
      await pulsar(tester, find.text('Seguir editando'));
      expect(find.byType(NuevaReservaScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await pulsar(tester, find.text('Descartar cambios'));
      expect(find.byType(EspacioDetalleScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
