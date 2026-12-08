import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/core/app_dependencias.dart';
import 'package:proyecto/ui/core/aplicacion_scope.dart';
import 'package:proyecto/ui/core/app_rutas.dart';

// Estado exclusivo de cada caso, nunca compartido con la aplicación real.
late AppDependencias datosPrueba;
void prepararDatos({bool iniciarSesion = true}) {
  datosPrueba = AppDependencias(reloj: () => DateTime(2026, 11, 13, 8));
  if (iniciarSesion) {
    datosPrueba.sesion.iniciar(datosPrueba.usuariosRepository.inicial);
  }
}

Future<void> pumpApp(WidgetTester tester, Widget widget) async {
  if (widget is MyApp) {
    await tester.pumpWidget(
      MyApp(key: widget.key, dependencias: datosPrueba, router: widget.router),
    );
    return;
  }
  // Las pantallas aisladas usan las mismas rutas y protecciones que la app.
  // Conservamos el tema y el MediaQuery elegidos por cada prueba.
  if (widget is MaterialApp && widget.home != null) {
    final material = widget;
    final router = crearAppRutas(
      datosPrueba,
      rutaInicial: '/__prueba',
      rutasAdicionales: [
        GoRoute(path: '/__prueba', builder: (_, _) => material.home!),
      ],
    );
    addTearDown(router.dispose);
    widget = MaterialApp.router(
      key: widget.key,
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      themeMode: widget.themeMode,
      builder: widget.builder,
      routerConfig: router,
    );
  }
  await tester.pumpWidget(
    AplicacionScope(dependencias: datosPrueba, child: widget),
  );
}

Future<void> rellenarAcceso(
  WidgetTester tester, {
  String identificador = 'alex',
  String contrasena = 'padel1234',
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), identificador);
  await tester.enterText(find.byType(TextFormField).at(1), contrasena);
}
