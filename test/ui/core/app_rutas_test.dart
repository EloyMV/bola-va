import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/acceso/ui/login_screen.dart';
import 'package:proyecto/ui/core/app_rutas.dart';
import 'package:proyecto/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:proyecto/ui/espacios/ui/espacios_screen.dart';
import 'package:proyecto/ui/perfil/ui/perfil_screen.dart';
import 'package:proyecto/ui/reservas/ui/mis_reservas_screen.dart';
import 'package:proyecto/ui/reservas/ui/nueva_reserva_screen.dart';
import 'package:proyecto/ui/reservas/ui/revision_reserva_screen.dart';

import '../../soporte/aplicacion_prueba.dart';

GoRouter routerActual(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first));

Future<void> entrar(WidgetTester tester, {String usuario = 'alex'}) async {
  await rellenarAcceso(tester, identificador: usuario);
  final boton = find.widgetWithText(FilledButton, 'Entrar');
  await tester.ensureVisible(boton);
  await tester.tap(boton);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => prepararDatos(iniciarSesion: false));

  testWidgets('Las URLs desconocidas y las pistas inexistentes tienen salida', (
    tester,
  ) async {
    await pumpApp(tester, const MyApp());
    await tester.pumpAndSettle();
    final router = routerActual(tester);

    router.go('/no-existe');
    await tester.pumpAndSettle();
    expect(find.byType(PaginaNoEncontrada), findsOneWidget);
    expect(find.text('Página no encontrada'), findsOneWidget);
    await tester.tap(find.text('Volver a Espacios'));
    await tester.pumpAndSettle();
    expect(find.byType(EspaciosScreen), findsOneWidget);
    expect(datosPrueba.sesion.iniciada, isFalse);

    router.go('/espacios/pista-inexistente');
    await tester.pumpAndSettle();
    expect(find.byType(EspacioNoEncontrado), findsOneWidget);
    await tester.tap(find.text('Volver a Espacios'));
    await tester.pumpAndSettle();
    expect(find.byType(EspaciosScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final destino in ['/perfil', '/reservas']) {
    testWidgets('La URL $destino pide acceso y recupera el destino al entrar', (
      tester,
    ) async {
      await pumpApp(tester, const MyApp());
      await tester.pumpAndSettle();
      final router = routerActual(tester);
      router.go(destino);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, '/acceso');
      expect(
        router.routeInformationProvider.value.uri.queryParameters['from'],
        destino,
      );
      expect(datosPrueba.sesion.iniciada, isFalse);
      await entrar(tester);

      expect(router.routeInformationProvider.value.uri.path, destino);
      expect(
        destino == '/perfil'
            ? find.byType(PerfilScreen)
            : find.byType(MisReservasScreen),
        findsOneWidget,
      );
      expect(datosPrueba.sesion.usuario!.id, 'alex');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Una URL no permite a Marta ver una reserva de Álex', (
    tester,
  ) async {
    await pumpApp(tester, const MyApp());
    await tester.pumpAndSettle();
    final router = routerActual(tester);
    router.go('/reservas/panoramica');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    await entrar(tester, usuario: 'marta');

    expect(
      router.routeInformationProvider.value.uri.path,
      '/reservas/panoramica',
    );
    expect(find.byType(ReservaNoDisponible), findsOneWidget);
    // El contenedor resuelve el identificador, pero solo presenta el error.
    expect(find.text('Reserva confirmada'), findsNothing);
    expect(find.text('Pista Panorámica'), findsNothing);
    expect(datosPrueba.reservasRepository.buscarPropia('panoramica'), isNull);
    expect(find.text('Álex García'), findsNothing);
    await tester.tap(find.text('Ver mis reservas'));
    await tester.pumpAndSettle();
    expect(find.byType(MisReservasScreen), findsOneWidget);
    expect(find.text('Todavía no tienes reservas.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'La revisión por URL sin borrador vuelve al formulario sin guardar',
    (tester) async {
      await pumpApp(tester, const MyApp());
      await tester.pumpAndSettle();
      final router = routerActual(tester);
      final cantidadInicial = datosPrueba.reservasRepository.todas.length;
      router.go('/espacios/central/reservar/revision');
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      await entrar(tester);

      expect(
        router.routeInformationProvider.value.uri.path,
        '/espacios/central/reservar',
      );
      expect(find.byType(NuevaReservaScreen), findsOneWidget);
      expect(find.byType(RevisionReservaScreen), findsNothing);
      expect(find.byType(ConfirmacionReservaScreen), findsNothing);
      expect(datosPrueba.reservasRepository.todas, hasLength(cantidadInicial));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Atrás en reserva conserva el borrador o lo descarta según la respuesta',
    (tester) async {
      await pumpApp(tester, const MyApp());
      await tester.pumpAndSettle();
      await entrar(tester);
      final router = routerActual(tester);
      router.go('/espacios/central/reservar');
      await tester.pumpAndSettle();
      final formularioInicial = tester.state(find.byType(NuevaReservaScreen));
      final asistentes = find.byKey(const Key('asistentes'));
      await tester.ensureVisible(asistentes);
      final controlador = tester.widget<TextFormField>(asistentes).controller!;
      expect(controlador.text, '4');
      await tester.enterText(asistentes, '2');
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar los cambios?'), findsOneWidget);
      await tester.tap(find.text('Seguir editando'));
      await tester.pumpAndSettle();
      expect(
        tester.state(find.byType(NuevaReservaScreen)),
        same(formularioInicial),
      );
      expect(
        tester.widget<TextFormField>(asistentes).controller,
        same(controlador),
      );
      expect(controlador.text, '2');
      expect(
        router.routeInformationProvider.value.uri.path,
        '/espacios/central/reservar',
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descartar cambios'));
      await tester.pumpAndSettle();
      expect(
        find.byType(NuevaReservaScreen, skipOffstage: false),
        findsNothing,
      );
      expect(find.byType(EspacioDetalleScreen), findsOneWidget);
      expect(
        router.routeInformationProvider.value.uri.path,
        '/espacios/central',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Cerrar sesión impide reabrir rutas privadas con Atrás o su URL',
    (tester) async {
      await pumpApp(tester, const MyApp());
      await tester.pumpAndSettle();
      final router = routerActual(tester);
      router.go('/perfil');
      await tester.pumpAndSettle();
      await entrar(tester);
      final salir = find.text('Cerrar sesión');
      await tester.ensureVisible(salir);
      await tester.tap(salir);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(PerfilScreen, skipOffstage: false), findsNothing);
      expect(datosPrueba.sesion.iniciada, isFalse);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      for (final ruta in [
        '/perfil',
        '/reservas',
        '/reservas/panoramica',
        '/espacios/central/reservar',
      ]) {
        router.go(ruta);
        await tester.pumpAndSettle();
        expect(find.byType(LoginScreen), findsOneWidget);
        expect(router.routeInformationProvider.value.uri.path, '/acceso');
        expect(datosPrueba.sesion.iniciada, isFalse);
      }
      expect(find.byType(MisReservasScreen, skipOffstage: false), findsNothing);
      expect(
        find.byType(ConfirmacionReservaScreen, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.byType(NuevaReservaScreen, skipOffstage: false),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
