import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/ui/core/theme/app_tema.dart';
import 'package:proyecto/ui/reservas/ui/nueva_reserva_screen.dart';
import 'package:proyecto/ui/reservas/ui/mis_reservas_screen.dart';
import 'package:proyecto/ui/core/formatters/formatos.dart';

void main() {
  setUp(prepararDatos);
  Future<void> pulsar(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> abrir(WidgetTester tester) async {
    final e = datosPrueba.espacios.espacios.first;
    final f = datosPrueba.disponibilidadRepository
        .disponibilidadSemana(e.id)
        .expand((d) => d.franjas)
        .firstWhere((f) => f.libre && f.duracion.inMinutes == 90);
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: NuevaReservaScreen(espacio: e, turnoInicial: f),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Extras reversibles y presupuesto real coinciden con confirmación y listado',
    (tester) async {
      await abrir(tester);
      await pulsar(tester, find.byKey(const Key('actividad')));
      await pulsar(tester, find.text('Clases').last);
      expect(find.text('Duración: 1 h 30 min'), findsOneWidget);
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
      expect(find.text('43,00 €'), findsOneWidget);
      await pulsar(tester, find.text('Confirmar reserva'));
      expect(find.byType(ConfirmacionReservaScreen), findsOneWidget);
      final reserva = datosPrueba.reservasRepository.todas.last;
      expect(reserva.totalCentimos, 4300);
      expect(reserva.usuario.id, 'alex');
      expect(reserva.actividad, 'Clases');
      expect(find.text('Clases'), findsOneWidget);
      expect(find.text(reserva.usuario.nombre), findsOneWidget);
      expect(find.text(formatearDuracion(reserva.duracion)), findsOneWidget);
      await pulsar(tester, find.text('Ver mis reservas'));
      expect(find.byType(MisReservasScreen), findsOneWidget);
      expect(find.byKey(ValueKey('reserva-${reserva.id}')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Confirmar revalida ocupación y no duplica reservas', (
    tester,
  ) async {
    await abrir(tester);
    final e = datosPrueba.espacios.espacios.first;
    final turno = tester
        .widget<NuevaReservaScreen>(find.byType(NuevaReservaScreen))
        .turnoInicial!;
    datosPrueba.reservasRepository.crear(
      espacio: e,
      usuario: datosPrueba.usuariosRepository.actual,
      actividad: 'Pádel',
      inicio: turno.inicio,
      fin: turno.fin,
      asistentes: ['Álex García'],
    );
    await pulsar(tester, find.text('Confirmar reserva'));
    expect(find.byType(ConfirmacionReservaScreen), findsNothing);
    expect(find.textContaining('ya no está disponible'), findsOneWidget);
    expect(datosPrueba.reservasRepository.todas, hasLength(3));
  });
  testWidgets(
    'El formulario y confirmación admiten móvil pequeño y texto grande',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(tester);
      expect(tester.takeException(), isNull);
      await pulsar(tester, find.text('Confirmar reserva'));
      expect(find.byType(ConfirmacionReservaScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
