import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/ui/core/theme/app_tema.dart';
import 'package:proyecto/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:proyecto/ui/reservas/ui/nueva_reserva_screen.dart';
import 'package:proyecto/ui/core/ui/selector_disponibilidad.dart';

void main() {
  setUp(prepararDatos);
  Future<void> abrir(WidgetTester tester) async {
    final espacio = datosPrueba.espacios.espacios.first;
    final libre = datosPrueba.disponibilidadRepository
        .disponibilidadSemana(espacio.id)
        .first
        .franjas
        .firstWhere((f) => f.libre);
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: EspacioDetalleScreen(espacio: espacio, turnoInicial: libre),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Las pestañas separan reserva, información y opiniones con siete días',
    (tester) async {
      await abrir(tester);
      final selector = tester.widget<SelectorDisponibilidad>(
        find.byType(SelectorDisponibilidad),
      );
      expect(selector.dias, hasLength(7));
      expect(find.text('Aforo'), findsNothing);
      await tester.tap(find.text('Información'));
      await tester.pumpAndSettle();
      expect(find.text('Aforo'), findsOneWidget);
      await tester.tap(find.text('Opiniones'));
      await tester.pumpAndSettle();
      expect(find.text('Añadir una opinión'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Ambos botones abren el mismo espacio y el turno seleccionado', (
    tester,
  ) async {
    await abrir(tester);
    for (var i = 0; i < 2; i++) {
      final botones = find.widgetWithText(FilledButton, 'Reservar');
      expect(botones, findsNWidgets(2));
      await tester.ensureVisible(botones.at(i));
      await tester.tap(botones.at(i));
      await tester.pumpAndSettle();
      final formulario = tester.widget<NuevaReservaScreen>(
        find.byType(NuevaReservaScreen),
      );
      expect(formulario.espacio!.id, 'central');
      expect(formulario.turnoInicial, isNotNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });
}
