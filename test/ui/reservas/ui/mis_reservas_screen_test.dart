import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/domain/models/reserva.dart';
import 'package:proyecto/ui/core/theme/app_tema.dart';
import 'package:proyecto/ui/core/ui/espacio_tarjeta.dart';
import 'package:proyecto/ui/core/ui/linea_precio.dart';
import 'package:proyecto/ui/espacios/ui/espacios_screen.dart';
import 'package:proyecto/ui/inicio/ui/inicio_screen.dart';
import 'package:proyecto/ui/perfil/ui/perfil_screen.dart';
import 'package:proyecto/ui/reservas/ui/mis_reservas_screen.dart';

void main() {
  setUp(prepararDatos);
  final fechaDemo = DateTime(2026, 11, 9, 23, 59);

  testWidgets('Muestra tarjetas compactas con imagen y datos principales', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: MisReservasScreen(fechaActual: fechaDemo),
      ),
    );

    final panoramica = find.byKey(const ValueKey<String>('reserva-panoramica'));
    final indoor = find.byKey(const ValueKey<String>('reserva-indoor'));

    expect(
      find.descendant(of: panoramica, matching: find.byType(EspacioImagen)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panoramica, matching: find.text('Pista Panorámica')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: panoramica,
        matching: find.text('Sábado, 14 de noviembre de 2026'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panoramica, matching: find.text('De 12:00 a 13:30')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: panoramica,
        matching: find.text('Precio total: 50,00 €'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panoramica, matching: find.text('Confirmada')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panoramica, matching: find.text('Actividad: Pádel')),
      findsNothing,
    );
    expect(
      find.descendant(of: indoor, matching: find.text('Precio total: 26,00 €')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: indoor, matching: find.text('Pendiente')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panoramica, matching: find.text('Ver detalles')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Los detalles mantienen accesible la información secundaria', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: MisReservasScreen(fechaActual: fechaDemo),
      ),
    );

    final panoramica = find.byKey(const ValueKey<String>('reserva-panoramica'));
    await tester.tap(
      find.descendant(of: panoramica, matching: find.text('Ver detalles')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Actividad'), findsOneWidget);
    expect(find.text('Pádel'), findsOneWidget);
    expect(find.text('Asistentes (4/4)'), findsOneWidget);
    for (final extraEsperado in const {
      'Alquiler de raquetas': '5,00 €',
      'Cesta de bolas': '3,00 €',
    }.entries) {
      final nombre = extraEsperado.key;
      final precio = extraEsperado.value;
      final extra = find.byWidgetPredicate(
        (widget) => widget is LineaPrecio && widget.etiqueta == nombre,
      );
      expect(
        find.descendant(of: extra, matching: find.text(nombre)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: extra, matching: find.text(precio)),
        findsOneWidget,
      );
    }
    expect(find.text('Total (EUR)'), findsOneWidget);
    expect(find.text('50,00 €'), findsOneWidget);
    expect(find.text('Pau Ferrer'), findsOneWidget);
    expect(find.text('600 222 333'), findsOneWidget);
    expect(find.text('pau@bolava.example'), findsOneWidget);

    await tester.ensureVisible(find.text('Ver mis reservas'));
    await tester.tap(find.text('Ver mis reservas'));
    await tester.pumpAndSettle();
    final indoor = find.byKey(const ValueKey<String>('reserva-indoor'));
    final detallesIndoor = find.descendant(
      of: indoor,
      matching: find.text('Ver detalles'),
    );
    await tester.ensureVisible(detallesIndoor);
    await tester.tap(detallesIndoor);
    await tester.pumpAndSettle();
    expect(find.text('Sin extras'), findsOneWidget);
    expect(find.text('Reserva pendiente'), findsOneWidget);
    expect(find.text('Actividad'), findsOneWidget);
    expect(find.text('Pádel'), findsOneWidget);
    expect(find.text('Asistentes (2/4)'), findsOneWidget);
    expect(find.text('Núria Vidal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Conserva el historial y no permite cancelar reservas pasadas', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: MisReservasScreen(fechaActual: DateTime(2026, 11, 15, 8)),
      ),
    );

    expect(
      find.byKey(const ValueKey<String>('reserva-panoramica')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('reserva-indoor')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('reserva-panoramica')),
        matching: find.text('Cancelar'),
      ),
      findsNothing,
    );
    expect(find.text('No tienes reservas próximas.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mantiene visibles las reservas de fechas futuras', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: MisReservasScreen(fechaActual: DateTime(2026, 11, 14, 23, 59)),
      ),
    );

    expect(
      find.byKey(const ValueKey<String>('reserva-indoor')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cancelar pide confirmación y actualiza solo al aceptar', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: MisReservasScreen(fechaActual: fechaDemo),
      ),
    );

    final panoramica = find.byKey(const ValueKey<String>('reserva-panoramica'));
    await tester.tap(
      find.descendant(of: panoramica, matching: find.text('Cancelar')),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('¿Quieres cancelar tu reserva en Pista Panorámica?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Volver'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: panoramica, matching: find.text('Confirmada')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panoramica, matching: find.text('Cancelar')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: panoramica, matching: find.text('Cancelar')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sí, cancelar'));
    await tester.pumpAndSettle();

    expect(panoramica, findsOneWidget);
    expect(
      find.descendant(of: panoramica, matching: find.text('Cancelada')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panoramica, matching: find.text('Cancelar')),
      findsNothing,
    );
    final indoor = find.byKey(const ValueKey<String>('reserva-indoor'));
    expect(indoor, findsOneWidget);

    final cancelarIndoor = find.descendant(
      of: indoor,
      matching: find.text('Cancelar'),
    );
    await tester.ensureVisible(cancelarIndoor);
    await tester.tap(cancelarIndoor);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sí, cancelar'));
    await tester.pumpAndSettle();

    expect(indoor, findsOneWidget);
    expect(
      find.descendant(of: indoor, matching: find.text('Cancelada')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: indoor, matching: find.text('Cancelar')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Permite navegar desde reservas a Inicio, Explorar y Perfil', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: MisReservasScreen(fechaActual: fechaDemo),
      ),
    );

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.byType(InicioScreen), findsOneWidget);
    await tester.tap(find.text('Explorar'));
    await tester.pumpAndSettle();
    expect(find.byType(EspaciosScreen), findsOneWidget);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.byType(PerfilScreen), findsOneWidget);
    expect(find.text('Perfil y ajustes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Una cancelación se conserva al cambiar de sección y regresar', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: MisReservasScreen(fechaActual: fechaDemo),
      ),
    );
    final panoramica = find.byKey(const ValueKey('reserva-panoramica'));
    await tester.tap(
      find.descendant(of: panoramica, matching: find.text('Cancelar')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sí, cancelar'));
    await tester.pumpAndSettle();
    expect(panoramica, findsOneWidget);
    expect(
      find.descendant(of: panoramica, matching: find.text('Cancelada')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panoramica, matching: find.text('Cancelar')),
      findsNothing,
    );
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mis reservas'));
    await tester.pumpAndSettle();
    expect(find.byType(MisReservasScreen), findsOneWidget);
    expect(panoramica, findsOneWidget);
    expect(
      find.descendant(of: panoramica, matching: find.text('Cancelada')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: panoramica, matching: find.text('Cancelar')),
      findsNothing,
    );
    expect(
      datosPrueba.reservasRepository.todas.first.estado,
      EstadoReserva.cancelada,
    );
    expect(tester.takeException(), isNull);
  });
}
