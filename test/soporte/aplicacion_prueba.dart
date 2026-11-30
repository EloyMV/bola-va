import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/core/app_dependencias.dart';
import 'package:proyecto/ui/core/aplicacion_scope.dart';

// Estado exclusivo de cada caso, nunca compartido con la aplicación real.
late AppDependencias datosPrueba;
void prepararDatos({bool iniciarSesion = true}) {
  datosPrueba = AppDependencias(reloj: () => DateTime(2026, 11, 13, 8));
  if (iniciarSesion) {
    datosPrueba.usuariosRepository.iniciarSesion(
      datosPrueba.usuariosRepository.inicial,
    );
  }
}

Future<void> pumpApp(WidgetTester tester, Widget widget) => tester.pumpWidget(
  widget is MyApp
      ? MyApp(key: widget.key, dependencias: datosPrueba)
      : AplicacionScope(dependencias: datosPrueba, child: widget),
);

Future<void> rellenarAcceso(
  WidgetTester tester, {
  String identificador = 'alex',
  String contrasena = 'padel1234',
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), identificador);
  await tester.enterText(find.byType(TextFormField).at(1), contrasena);
}
