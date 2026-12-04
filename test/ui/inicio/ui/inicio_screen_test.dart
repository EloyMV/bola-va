import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:proyecto/ui/espacios/ui/espacios_screen.dart';
import 'package:proyecto/ui/inicio/ui/inicio_screen.dart';

import '../../../soporte/aplicacion_prueba.dart';

void main() {
  setUp(prepararDatos);

  testWidgets('Un carrusel abre la pista elegida dentro de Explorar', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final reservasIniciales = datosPrueba.reservasRepository.todas.length;
    await pumpApp(tester, const MyApp());
    await tester.pumpAndSettle();
    expect(find.byType(InicioScreen), findsOneWidget);

    final carrusel = find.byKey(const ValueKey('carrusel-Pádel'));
    final primeraPista = find.byKey(const ValueKey('inicio-Pádel-central'));
    await tester.ensureVisible(primeraPista);
    final posicionInicial = tester.getTopLeft(primeraPista).dx;
    await tester.drag(carrusel, const Offset(-240, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(primeraPista).dx, lessThan(posicionInicial));

    final ultimaPista = find.byKey(const ValueKey('inicio-Pádel-pro'));
    await tester.ensureVisible(ultimaPista);
    await tester.tap(ultimaPista);
    await tester.pumpAndSettle();
    final detalle = tester.widget<EspacioDetalleScreen>(
      find.byType(EspacioDetalleScreen),
    );
    expect(detalle.espacio!.id, 'pro');
    expect(detalle.turnoInicial!.inicio, datosPrueba.espacios.turno.inicio);
    expect(detalle.turnoInicial!.fin, datosPrueba.espacios.turno.fin);
    expect(datosPrueba.reservasRepository.todas.length, reservasIniciales);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(EspaciosScreen), findsOneWidget);
    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.byType(InicioScreen), findsOneWidget);
    expect(find.text('Perfil').hitTestable(), findsOneWidget);
    expect(find.text('Mis reservas').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Explorar pistas abre el catálogo y su pestaña vuelve al listado',
    (tester) async {
      await pumpApp(tester, const MyApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('explorar-pistas')));
      await tester.pumpAndSettle();
      expect(find.byType(EspaciosScreen), findsOneWidget);
      final tarjeta = find.byKey(const ValueKey('espacio-card-central'));
      await tester.ensureVisible(tarjeta);
      await tester.tap(tarjeta);
      await tester.pumpAndSettle();
      expect(find.byType(EspacioDetalleScreen), findsOneWidget);
      await tester.tap(find.text('Inicio'));
      await tester.pumpAndSettle();
      final pistaPortada = find.byKey(const ValueKey('inicio-Pádel-pro'));
      await tester.ensureVisible(pistaPortada);
      await tester.tap(pistaPortada);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<EspacioDetalleScreen>(find.byType(EspacioDetalleScreen))
            .espacio!
            .id,
        'pro',
      );
      await tester.tap(find.text('Explorar'));
      await tester.pumpAndSettle();
      expect(find.byType(EspaciosScreen), findsOneWidget);
      expect(find.byType(EspacioDetalleScreen), findsNothing);
      final router = GoRouter.of(tester.element(find.byType(EspaciosScreen)));
      expect(router.routeInformationProvider.value.uri.path, '/espacios');
      expect(router.canPop(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}
