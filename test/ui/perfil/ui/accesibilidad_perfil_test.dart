import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/acceso/ui/login_screen.dart';
import 'package:proyecto/ui/perfil/ui/perfil_screen.dart';

Future<void> pulsar(WidgetTester tester, Finder boton) async {
  await tester.ensureVisible(boton);
  await tester.tap(boton);
  await tester.pumpAndSettle();
}

Future<void> abrirPerfil(WidgetTester tester) async {
  datosPrueba.sesion.cerrar();
  await pumpApp(tester, const MyApp());
  await rellenarAcceso(tester);
  await pulsar(tester, find.text('Entrar'));
  await pulsar(tester, find.text('Perfil'));
}

Future<void> cerrarSesion(WidgetTester tester) async {
  await pulsar(tester, find.text('Cerrar sesión'));
  expect(find.byType(AlertDialog), findsOneWidget);
  await pulsar(tester, find.widgetWithText(FilledButton, 'Cerrar sesión'));
  expect(datosPrueba.sesion.usuario, isNull);
}

void restablecer() {
  datosPrueba.sesion.preferencias.cambiarTema(ThemeMode.light);
  datosPrueba.sesion.preferencias.cambiarEscalaTexto(1);
  datosPrueba.sesion.preferencias.cambiarApoyoDaltonismo(false);
  datosPrueba.sesion.preferencias.cambiarReducirEfectos(false);
}

void main() {
  setUp(prepararDatos);
  setUp(restablecer);
  tearDown(restablecer);

  testWidgets('Daltonismo actualiza la vista previa sin salir del perfil', (
    tester,
  ) async {
    await abrirPerfil(tester);
    final libre = find.widgetWithText(Chip, 'Libre');
    final colorInicial = tester.widget<Chip>(libre).labelStyle!.color;
    await pulsar(
      tester,
      find.widgetWithText(SwitchListTile, 'Apoyo para daltonismo rojo-verde'),
    );

    expect(tester.widget<Chip>(libre).labelStyle!.color, isNot(colorInicial));
    expect(find.text('Libre'), findsOneWidget);
    expect(find.text('Pendiente'), findsOneWidget);
    expect(find.text('Cancelada'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'La accesibilidad se retira del acceso y se recupera al volver al perfil',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrirPerfil(tester);
      final slider = tester.widget<Slider>(find.byType(Slider));
      slider.onChanged!(1.4);
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const Key('reducir-efectos')));
      expect(
        MediaQuery.disableAnimationsOf(
          tester.element(find.byType(PerfilScreen)),
        ),
        isTrue,
      );
      await cerrarSesion(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        MediaQuery.disableAnimationsOf(
          tester.element(find.byType(LoginScreen)),
        ),
        isFalse,
      );
      expect(
        MediaQuery.textScalerOf(tester.element(find.byType(LoginScreen)))
            .scale(10),
        closeTo(12, 0.001),
      );

      await rellenarAcceso(tester);
      await pulsar(tester, find.text('Entrar'));
      await pulsar(tester, find.text('Perfil'));
      expect(datosPrueba.sesion.preferencias.escalaTexto.value, 1.4);
      expect(datosPrueba.sesion.preferencias.reducirEfectos.value, isTrue);
      await pulsar(tester, find.byKey(const Key('restablecer-accesibilidad')));
      final contexto = tester.element(find.byType(PerfilScreen));
      expect(MediaQuery.textScalerOf(contexto).scale(10), closeTo(12, 0.001));
      expect(MediaQuery.disableAnimationsOf(contexto), isFalse);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await cerrarSesion(tester);
      final contextoAcceso = tester.element(find.byType(LoginScreen));
      expect(datosPrueba.sesion.preferencias.reducirEfectos.value, isFalse);
      expect(MediaQuery.disableAnimationsOf(contextoAcceso), isTrue);
      expect(
        MediaQuery.textScalerOf(contextoAcceso).scale(10),
        closeTo(12, 0.001),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Perfil sigue usable a 160 % con letra del sistema ampliada y modo oscuro',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      datosPrueba.sesion.preferencias.cambiarTema(ThemeMode.dark);
      datosPrueba.sesion.preferencias.cambiarEscalaTexto(1.6);
      await abrirPerfil(tester);
      expect(find.text('Accesibilidad'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await pulsar(tester, find.byKey(const Key('restablecer-accesibilidad')));
      await cerrarSesion(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
