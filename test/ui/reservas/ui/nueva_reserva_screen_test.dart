import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/ui/core/theme/app_tema.dart';
import 'package:proyecto/ui/reservas/ui/nueva_reserva_screen.dart';
import 'package:proyecto/ui/reservas/ui/revision_reserva_screen.dart';
import 'package:proyecto/ui/reservas/ui/mis_reservas_screen.dart';

void main() {
  setUp(prepararDatos);

  Future<void> pulsar(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> abrir(WidgetTester tester, {bool desdeDetalle = false}) async {
    final espacio = datosPrueba.espacios.espacios.first;
    final turno = datosPrueba.disponibilidadRepository
        .disponibilidadSemana(espacio.id)
        .expand((dia) => dia.franjas)
        .firstWhere(
          (franja) => franja.libre && franja.duracion.inMinutes == 90,
        );
    final formulario = NuevaReservaScreen(
      espacioId: espacio.id,
      turnoInicial: turno,
    );
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: desdeDetalle
            ? Builder(
                builder: (context) => Scaffold(
                  body: FilledButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(builder: (_) => formulario),
                    ),
                    child: const Text('Abrir reserva'),
                  ),
                ),
              )
            : formulario,
      ),
    );
    await tester.pumpAndSettle();
    if (desdeDetalle) await pulsar(tester, find.text('Abrir reserva'));
  }

  testWidgets(
    'Revisar no guarda, volver mantiene el borrador y confirmar crea una única reserva',
    (tester) async {
      await abrir(tester);
      await pulsar(tester, find.byKey(const Key('actividad')));
      await pulsar(tester, find.text('Clases').last);
      await tester.enterText(find.byKey(const Key('asistentes')), '2');
      final raquetas = find.widgetWithText(
        CheckboxListTile,
        'Alquiler de raquetas',
      );
      await pulsar(tester, raquetas);
      await pulsar(tester, raquetas);
      expect(tester.widget<CheckboxListTile>(raquetas).value, isFalse);
      await pulsar(tester, raquetas);
      await pulsar(
        tester,
        find.widgetWithText(CheckboxListTile, 'Cesta de bolas'),
      );
      final cantidadInicial = datosPrueba.reservasRepository.todas.length;
      expect(find.text('Duración: 1 hora'), findsOneWidget);
      expect(find.text('31,00 €'), findsOneWidget);
      await pulsar(tester, find.text('Continuar'));
      expect(find.byType(RevisionReservaScreen), findsOneWidget);
      expect(datosPrueba.reservasRepository.todas, hasLength(cantidadInicial));
      expect(find.text('31,00 €'), findsOneWidget);
      expect(find.text('Clases'), findsOneWidget);
      expect(find.text('Correo de contacto'), findsOneWidget);
      await pulsar(tester, find.text('Volver a editar'));
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('asistentes')))
            .controller!
            .text,
        '2',
      );
      expect(tester.widget<CheckboxListTile>(raquetas).value, isTrue);
      await pulsar(tester, find.text('Continuar'));
      await pulsar(tester, find.text('Confirmar reserva'));
      expect(find.byType(ConfirmacionReservaScreen), findsOneWidget);
      expect(find.text('Reserva confirmada'), findsOneWidget);
      final reserva = datosPrueba.reservasRepository.todas.last;
      expect(reserva.totalCentimos, 3100);
      expect(reserva.usuario.id, 'alex');
      expect(reserva.actividad, 'Clases');
      expect(reserva.asistentes, hasLength(2));
      expect(
        datosPrueba.reservasRepository.todas,
        hasLength(cantidadInicial + 1),
      );
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      expect(navigator.canPop(), isFalse);
      expect(find.byType(RevisionReservaScreen), findsNothing);
      expect(find.byType(NuevaReservaScreen), findsNothing);
      await pulsar(tester, find.text('Ver mis reservas'));
      expect(find.byType(MisReservasScreen), findsOneWidget);
      expect(find.byKey(ValueKey('reserva-${reserva.id}')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Asistentes inválidos muestran el error y no muestran un precio definitivo',
    (tester) async {
      await abrir(tester);
      await tester.enterText(find.byKey(const Key('asistentes')), '0');
      await pulsar(tester, find.text('Continuar'));
      expect(find.byType(RevisionReservaScreen), findsNothing);
      expect(
        find.text('Introduce un número entero entre 1 y 4.'),
        findsOneWidget,
      );
      expect(
        find.text('Completa y corrige los datos para calcular el precio.'),
        findsOneWidget,
      );
      expect(datosPrueba.reservasRepository.todas, hasLength(2));
    },
  );

  testWidgets(
    'La revisión conserva el borrador cuando el horario acaba de ocuparse',
    (tester) async {
      await abrir(tester);
      await tester.enterText(find.byKey(const Key('asistentes')), '2');
      await pulsar(tester, find.text('Continuar'));
      final vm = tester
          .widget<RevisionReservaScreen>(find.byType(RevisionReservaScreen))
          .viewModel!;
      final creada = datosPrueba.reservasRepository.crear(
        espacio: vm.espacio,
        usuario: datosPrueba.usuariosRepository.actual!,
        actividad: 'Pádel',
        inicio: vm.inicio!,
        fin: vm.fin!,
        asistentes: ['Álex García'],
      );
      expect(creada, isNotNull);
      await tester.pumpAndSettle();
      await pulsar(tester, find.text('Confirmar reserva'));
      expect(find.byType(ConfirmacionReservaScreen), findsNothing);
      expect(find.textContaining('ya no está disponible'), findsOneWidget);
      expect(datosPrueba.reservasRepository.todas, hasLength(3));
      await pulsar(tester, find.text('Volver a editar'));
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('asistentes')))
            .controller!
            .text,
        '2',
      );
    },
  );

  testWidgets(
    'Limpiar y Atrás piden confirmación sin perder datos al cancelar',
    (tester) async {
      await abrir(tester, desdeDetalle: true);
      await tester.enterText(find.byKey(const Key('asistentes')), '2');
      await pulsar(tester, find.byKey(const Key('actividad')));
      await pulsar(tester, find.text('Clases').last);
      await pulsar(
        tester,
        find.widgetWithText(CheckboxListTile, 'Alquiler de raquetas'),
      );
      await pulsar(tester, find.text('Limpiar').first);
      expect(find.text('¿Limpiar el formulario?'), findsOneWidget);
      await pulsar(tester, find.text('Cancelar'));
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('asistentes')))
            .controller!
            .text,
        '2',
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar los cambios?'), findsOneWidget);
      await pulsar(tester, find.text('Seguir editando'));
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('asistentes')))
            .controller!
            .text,
        '2',
      );
      await pulsar(tester, find.text('Limpiar').first);
      await pulsar(tester, find.widgetWithText(FilledButton, 'Limpiar').last);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('asistentes')))
            .controller!
            .text,
        '4',
      );
      expect(find.text('Pádel'), findsOneWidget);
      expect(find.text('Clases'), findsNothing);
      expect(
        tester
            .widget<CheckboxListTile>(
              find.widgetWithText(CheckboxListTile, 'Alquiler de raquetas'),
            )
            .value,
        isFalse,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Abrir reserva'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Acceso directo a revisión sin borrador ofrece volver al formulario',
    (tester) async {
      final id = datosPrueba.espacios.espacios.first.id;
      await pumpApp(
        tester,
        MaterialApp(
          theme: AppTema.claro,
          home: RevisionReservaScreen(espacioId: id),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No hay una solicitud para revisar'), findsOneWidget);
      expect(find.text('Confirmar reserva'), findsNothing);
      await pulsar(tester, find.text('Ir al formulario'));
      expect(find.byType(NuevaReservaScreen), findsOneWidget);
      expect(datosPrueba.reservasRepository.todas, hasLength(2));
    },
  );

  testWidgets(
    'La confirmación por identificador no muestra reservas de otro usuario',
    (tester) async {
      final reservaAjena = datosPrueba.reservasRepository.todas.first;
      final otra = datosPrueba.usuariosRepository.registrar(
        nombre: 'Otra Persona',
        nombreUsuario: 'otra_persona',
        correo: 'otra@correo.es',
        contrasena: 'padel5678',
      )!;
      datosPrueba.usuariosRepository.iniciarSesion(otra);
      await pumpApp(
        tester,
        MaterialApp(
          theme: AppTema.claro,
          home: ConfirmacionReservaScreen(reservaId: reservaAjena.id),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No se ha encontrado la reserva'), findsOneWidget);
      expect(find.text('Reserva confirmada'), findsNothing);
      expect(find.text(reservaAjena.usuario.nombre), findsNothing);
      expect(find.text(reservaAjena.espacio.nombre), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Formulario y revisión admiten móvil pequeño y texto grande', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await abrir(tester);
    expect(tester.takeException(), isNull);
    await pulsar(tester, find.text('Continuar'));
    expect(find.byType(RevisionReservaScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await pulsar(tester, find.text('Confirmar reserva'));
    expect(find.byType(ConfirmacionReservaScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
