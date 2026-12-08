import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/core/app_dependencias.dart';
import 'package:proyecto/ui/core/app_rutas.dart';
import 'package:proyecto/ui/core/ui/selector_disponibilidad.dart';
import 'package:proyecto/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:proyecto/ui/inicio/ui/inicio_screen.dart';
import 'package:proyecto/ui/reservas/ui/nueva_reserva_screen.dart';

Future<GoRouter> montar(
  WidgetTester tester,
  AppDependencias app,
  String ruta,
) async {
  final router = crearAppRutas(app, rutaInicial: ruta);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    app.dispose();
  });
  await tester.pumpWidget(MyApp(dependencias: app, router: router));
  await tester.pumpAndSettle();
  return router;
}

AppDependencias crearApp() =>
    AppDependencias(reloj: () => DateTime(2026, 11, 13, 8));

void main() {
  testWidgets('Cambiar la pista de la URL renueva la selección del detalle', (
    tester,
  ) async {
    final app = crearApp();
    final router = await montar(tester, app, '/espacios/central');
    final estadoCentral = tester.state(find.byType(EspacioDetalleScreen));
    final selector = tester.widget<SelectorDisponibilidad>(
      find.byType(SelectorDisponibilidad),
    );
    selector.onDia(selector.dias[2].fecha);
    await tester.pumpAndSettle();

    router.go('/inicio');
    await tester.pumpAndSettle();
    router.go('/espacios/panoramica');
    await tester.pumpAndSettle();
    final panoramica = tester.widget<SelectorDisponibilidad>(
      find.byType(SelectorDisponibilidad),
    );
    expect(
      tester.state(find.byType(EspacioDetalleScreen)),
      isNot(same(estadoCentral)),
    );
    expect(panoramica.fecha, panoramica.dias.first.fecha);
    expect(find.text('Pista Panorámica'), findsWidgets);

    // También cambia de recurso directamente, sin pasar por otra sección.
    final estadoPanoramica = tester.state(find.byType(EspacioDetalleScreen));
    router.go('/espacios/central');
    await tester.pumpAndSettle();
    expect(
      tester.state(find.byType(EspacioDetalleScreen)),
      isNot(same(estadoPanoramica)),
    );
    final central = tester.widget<SelectorDisponibilidad>(
      find.byType(SelectorDisponibilidad),
    );
    expect(central.fecha, central.dias.first.fecha);
    expect(find.text('Pista Central'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Otro identificador de formulario no reutiliza el borrador', (
    tester,
  ) async {
    final app = crearApp();
    app.sesion.iniciar(app.usuariosRepository.inicial);
    final router = await montar(tester, app, '/espacios/central/reservar');
    final estado = tester.state(find.byType(NuevaReservaScreen));
    final asistentes = find.byKey(const Key('asistentes'));
    await tester.ensureVisible(asistentes);
    await tester.enterText(asistentes, '2');
    await tester.pumpAndSettle();

    router.go('/espacios/panoramica/reservar');
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(NuevaReservaScreen)), isNot(same(estado)));
    expect(tester.widget<TextFormField>(asistentes).controller!.text, '4');
    expect(find.text('Pista Panorámica'), findsWidgets);
    router.go('/espacios/inexistente/reservar');
    await tester.pumpAndSettle();
    expect(find.byType(EspacioNoEncontrado), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Descartar y pulsar Inicio retira el formulario y cambia de sección',
    (tester) async {
      final app = crearApp();
      app.sesion.iniciar(app.usuariosRepository.inicial);
      final router = await montar(tester, app, '/espacios/central/reservar');
      final asistentes = find.byKey(const Key('asistentes'));
      await tester.ensureVisible(asistentes);
      await tester.enterText(asistentes, '2');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Inicio'));
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar los cambios?'), findsOneWidget);
      await tester.tap(find.text('Descartar cambios'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/inicio');
      expect(find.byType(InicioScreen), findsOneWidget);
      expect(
        find.byType(NuevaReservaScreen, skipOffstage: false),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Consultar otra reserva renueva el estado y oculta las ajenas', (
    tester,
  ) async {
    final app = crearApp();
    app.sesion.iniciar(app.usuariosRepository.inicial);
    final router = await montar(tester, app, '/reservas/panoramica');
    final primera = tester.state(find.byType(ConfirmacionReservaScreen));
    expect(find.text('Reserva confirmada'), findsOneWidget);
    router.go('/reservas/indoor');
    await tester.pumpAndSettle();
    expect(
      tester.state(find.byType(ConfirmacionReservaScreen)),
      isNot(same(primera)),
    );
    expect(find.text('Reserva pendiente'), findsOneWidget);
    expect(find.text('Reserva confirmada'), findsNothing);

    app.sesion.iniciar(app.usuariosRepository.buscarPorId('marta')!);
    await tester.pumpAndSettle();
    expect(find.byType(ReservaNoDisponible), findsOneWidget);
    expect(find.text('Álex García'), findsNothing);
    expect(find.text('Pista Indoor'), findsNothing);
    router.go('/reservas/inexistente');
    await tester.pumpAndSettle();
    expect(find.byType(ReservaNoDisponible), findsOneWidget);
    expect(app.sesion.usuario!.id, 'marta');
    expect(tester.takeException(), isNull);
  });

  test('Dos instancias no comparten sesión ni preferencias', () {
    final primera = crearApp();
    final segunda = crearApp();
    addTearDown(primera.dispose);
    addTearDown(segunda.dispose);
    primera.sesion.iniciar(primera.usuariosRepository.inicial);
    primera.sesion.preferencias.cambiarTema(ThemeMode.dark);
    primera.sesion.preferencias.cambiarEscalaTexto(1.4);
    expect(segunda.sesion.iniciada, isFalse);
    expect(segunda.sesion.preferencias.tema.value, ThemeMode.light);
    expect(segunda.sesion.preferencias.escalaTexto.value, 1);
    segunda.sesion.iniciar(segunda.usuariosRepository.inicial);
    expect(segunda.sesion.preferencias.tema.value, ThemeMode.light);
    primera.sesion.cerrar();
    expect(primera.sesion.preferencias.tema.value, ThemeMode.light);
    primera.sesion.iniciar(primera.usuariosRepository.inicial);
    expect(primera.sesion.preferencias.tema.value, ThemeMode.dark);
    expect(primera.sesion.preferencias.escalaTexto.value, 1.4);
    expect(segunda.sesion.iniciada, isTrue);
  });
}
