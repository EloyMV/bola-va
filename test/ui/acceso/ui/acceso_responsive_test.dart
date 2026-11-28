import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/acceso/ui/login_screen.dart';
import 'package:proyecto/ui/acceso/ui/registro_screen.dart';
import 'package:proyecto/ui/core/theme/app_tema.dart';
import 'package:proyecto/ui/espacios/ui/espacios_screen.dart';

Future<void> pulsar(WidgetTester tester, String texto) async {
  final coincidencia = find.text(texto).last;
  await tester.ensureVisible(coincidencia);
  await tester.tap(coincidencia);
  await tester.pumpAndSettle();
}

void configurarVista(WidgetTester tester, Size tamano) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = tamano;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> crearCuenta(WidgetTester tester, String correo) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'Lucía Vidal');
  await tester.enterText(find.byType(TextFormField).at(1), 'lucia.vidal');
  await tester.enterText(find.byType(TextFormField).at(2), correo);
  await tester.enterText(find.byType(TextFormField).at(3), 'clave1234');
  await tester.ensureVisible(find.byType(CheckboxListTile));
  await tester.tap(find.byType(CheckboxListTile));
  await tester.pumpAndSettle();
  await pulsar(tester, 'Crear cuenta');
}

void main() {
  setUp(() => prepararDatos(iniciarSesion: false));

  testWidgets('Acceso y alta funcionan en la composición de escritorio', (
    tester,
  ) async {
    configurarVista(tester, const Size(1440, 900));
    await pumpApp(tester, const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('Bola Va'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await pulsar(tester, 'Registrarse');
    expect(find.byType(RegistroScreen), findsOneWidget);
    await crearCuenta(tester, 'lucia.desktop@bolava.es');
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(
      find.text('Cuenta creada. Ya puedes iniciar sesión'),
      findsOneWidget,
    );
    expect(find.byType(BackButton), findsNothing);
    expect(datosPrueba.sesion.iniciada, isFalse);
    await tester.enterText(find.byType(TextFormField).at(1), 'clave1234');
    await pulsar(tester, 'Entrar');
    expect(find.byType(EspaciosScreen), findsOneWidget);
    expect(datosPrueba.sesion.usuario!.nombre, 'Lucía Vidal');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Texto grande y movimiento reducido mantienen usable el formulario',
    (tester) async {
      configurarVista(tester, const Size(1024, 640));
      await pumpApp(
        tester,
        MaterialApp(
          theme: AppTema.claro,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(2),
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: const LoginScreen(),
        ),
      );
      await pulsar(tester, 'Registrarse');
      await pulsar(tester, 'Crear cuenta');
      expect(find.text('Introduce tu nombre y apellidos'), findsOneWidget);
      await crearCuenta(tester, 'lucia.grande@bolava.es');
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        find.text('Cuenta creada. Ya puedes iniciar sesión'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
