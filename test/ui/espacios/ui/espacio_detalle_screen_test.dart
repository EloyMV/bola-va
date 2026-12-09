import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/ui/core/theme/app_colores.dart';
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
      final pestanas = tester.widget<TabBar>(
        find.ancestor(of: find.text('Reserva'), matching: find.byType(TabBar)),
      );
      expect(pestanas.labelColor, AppColores.primario);
      expect(pestanas.indicatorColor, AppColores.primario);
      final selector = tester.widget<SelectorDisponibilidad>(
        find.byType(SelectorDisponibilidad),
      );
      expect(selector.dias, hasLength(7));
      expect(find.text('Aforo'), findsOneWidget);
      await tester.tap(find.text('Información'));
      await tester.pumpAndSettle();
      expect(find.text('Condiciones de uso'), findsOneWidget);
      await tester.tap(find.text('Opiniones'));
      await tester.pumpAndSettle();
      expect(find.text('Añadir una opinión'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('El botón de reserva abre el turno seleccionado', (tester) async {
    await abrir(tester);
    final botones = find.widgetWithText(FilledButton, 'Reservar');
    expect(botones, findsOneWidget);
    await tester.ensureVisible(botones);
    await tester.tap(botones);
    await tester.pumpAndSettle();
    final formulario = tester.widget<NuevaReservaScreen>(
      find.byType(NuevaReservaScreen),
    );
    expect(formulario.espacioId, 'central');
    expect(formulario.turnoInicial, isNotNull);
    expect(tester.takeException(), isNull);
  });
}
