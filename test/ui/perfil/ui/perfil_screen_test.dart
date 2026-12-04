import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/data/services/datos_demo.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/acceso/ui/login_screen.dart';
import 'package:proyecto/ui/core/theme/app_tema.dart';
import 'package:proyecto/ui/core/app_version.dart';
import 'package:proyecto/ui/espacios/ui/espacios_screen.dart';
import 'package:proyecto/ui/inicio/ui/inicio_screen.dart';
import 'package:proyecto/ui/perfil/ui/perfil_screen.dart';
import 'package:proyecto/ui/reservas/ui/mis_reservas_screen.dart';

Future<void> pulsar(WidgetTester tester, String texto) async {
  final boton = find.text(texto);
  await tester.ensureVisible(boton);
  await tester.tap(boton);
  await tester.pumpAndSettle();
}

void main() {
  setUp(prepararDatos);
  testWidgets('Perfil muestra la cuenta y los controles de preferencias', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MaterialApp(theme: AppTema.claro, home: const PerfilScreen()),
    );

    expect(find.text('Perfil y ajustes'), findsOneWidget);
    expect(find.text(DatosDemo.usuario.nombre), findsOneWidget);
    expect(find.text(DatosDemo.usuario.correo), findsOneWidget);
    expect(find.text(DatosDemo.usuario.iniciales), findsOneWidget);
    expect(find.byType(CircleAvatar), findsOneWidget);
    expect(find.text('Preferencias'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<ThemeMode>), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsOneWidget);
    expect(find.textContaining('Ejemplo fijo'), findsNothing);
    expect(find.text('Sobre Bola Va'), findsOneWidget);
    expect(
      find.text(
        'Versión ${AppVersion.nombre} · Compilación ${AppVersion.compilacion}',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Cerrar sesión desde Perfil elimina también las rutas anteriores',
    (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      const rutaAnterior = Key('ruta-anterior-a-la-sesion');
      await pumpApp(
        tester,
        MaterialApp(
          navigatorKey: navigatorKey,
          theme: AppTema.claro,
          home: const Scaffold(body: Text('Ruta anterior', key: rutaAnterior)),
        ),
      );

      // Dejamos una ruta real debajo para detectar un cierre que solo haga pop.
      navigatorKey.currentState!.push<void>(
        MaterialPageRoute<void>(builder: (_) => const EspaciosScreen()),
      );
      await tester.pumpAndSettle();
      navigatorKey.currentState!.push<void>(
        MaterialPageRoute<void>(builder: (_) => const PerfilScreen()),
      );
      await tester.pumpAndSettle();
      expect(navigatorKey.currentState!.canPop(), isTrue);
      await pulsar(tester, 'Cerrar sesión');

      expect(find.byType(AlertDialog), findsOneWidget);
      await pulsar(tester, 'Cancelar');
      expect(find.byType(PerfilScreen), findsOneWidget);
      expect(datosPrueba.usuariosRepository.actual!.id, DatosDemo.usuario.id);
      expect(navigatorKey.currentState!.canPop(), isTrue);
      await pulsar(tester, 'Cerrar sesión');
      await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      for (final campo in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(campo.controller!.text, isEmpty);
      }
      expect(datosPrueba.usuariosRepository.actual, isNull);
      expect(find.byKey(rutaAnterior, skipOffstage: false), findsNothing);
      expect(find.byType(PerfilScreen, skipOffstage: false), findsNothing);
      expect(find.byType(EspaciosScreen, skipOffstage: false), findsNothing);
      expect(find.byType(MisReservasScreen, skipOffstage: false), findsNothing);
      expect(navigatorKey.currentState!.canPop(), isFalse);
      expect(await navigatorKey.currentState!.maybePop(), isFalse);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(PerfilScreen, skipOffstage: false), findsNothing);
      expect(find.byType(EspaciosScreen, skipOffstage: false), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Las secciones comparten usuario y conservan una raíz por sección',
    (tester) async {
      datosPrueba.sesion.cerrar();
      await pumpApp(tester, const MyApp());
      final campoIdentificador = tester.widget<TextFormField>(
        find.byType(TextFormField).first,
      );
      expect(campoIdentificador.controller!.text, isEmpty);

      await rellenarAcceso(tester);
      await pulsar(tester, 'Entrar');
      expect(find.textContaining(DatosDemo.usuario.nombre), findsOneWidget);
      await pulsar(tester, 'Perfil');
      expect(find.text(DatosDemo.usuario.nombre), findsOneWidget);
      expect(find.text(DatosDemo.usuario.correo), findsOneWidget);
      expect(find.text('@${DatosDemo.usuario.nombreUsuario}'), findsOneWidget);

      for (final destino in [
        'Mis reservas',
        'Inicio',
        'Explorar',
        'Perfil',
        'Inicio',
        'Mis reservas',
        'Perfil',
      ]) {
        await pulsar(tester, destino);
        Finder pantalla;
        if (destino == 'Inicio') {
          pantalla = find.byType(InicioScreen);
        } else if (destino == 'Explorar') {
          pantalla = find.byType(EspaciosScreen);
        } else if (destino == 'Mis reservas') {
          pantalla = find.byType(MisReservasScreen);
        } else {
          pantalla = find.byType(PerfilScreen);
        }
        expect(pantalla, findsOneWidget);
        expect(Navigator.of(tester.element(pantalla)).canPop(), isFalse);
      }

      expect(find.byType(InicioScreen, skipOffstage: false), findsOneWidget);
      expect(find.byType(EspaciosScreen, skipOffstage: false), findsOneWidget);
      expect(
        find.byType(MisReservasScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.text(DatosDemo.usuario.nombre), findsOneWidget);
      expect(find.text(DatosDemo.usuario.correo), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Perfil admite móvil pequeño y escritorio con texto grande', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final tamano in [const Size(320, 568), const Size(1440, 900)]) {
      tester.view.physicalSize = tamano;
      await pumpApp(
        tester,
        MaterialApp(
          key: ValueKey(tamano),
          theme: AppTema.claro,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: const PerfilScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(DatosDemo.usuario.correo), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$tamano');
      await tester.ensureVisible(find.text('Cerrar sesión'));
      expect(find.text('Cerrar sesión').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$tamano');
    }
  });
}
