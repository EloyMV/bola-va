import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'ui/core/theme/app_tema.dart';
import 'ui/core/ui/configuracion_accesible.dart';
import 'ui/core/aplicacion_scope.dart';
import 'ui/core/app_dependencias.dart';
import 'ui/core/app_rutas.dart';

void main() {
  final dependencias = AppDependencias();
  final router = crearAppRutas(dependencias);
  runApp(MyApp(dependencias: dependencias, router: router));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.dependencias, this.router});
  final AppDependencias? dependencias;
  final GoRouter? router;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppDependencias _dependencias;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // El arranque real recibe las instancias creadas antes de runApp.
    _dependencias = widget.dependencias ?? AppDependencias();
    _router = widget.router ?? crearAppRutas(_dependencias);
  }

  @override
  void dispose() {
    _router.dispose();
    if (widget.dependencias == null) _dependencias.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preferencias = _dependencias.sesion.preferencias;
    return AplicacionScope(
      dependencias: _dependencias,
      child: ListenableBuilder(
        listenable: preferencias.apariencia,
        builder: (context, child) => MaterialApp.router(
          title: 'Bola Va',
          debugShowCheckedModeBanner: false,
          theme: preferencias.apoyoDaltonismo.value
              ? AppTema.claroAccesible
              : AppTema.claro,
          darkTheme: preferencias.apoyoDaltonismo.value
              ? AppTema.oscuroAccesible
              : AppTema.oscuro,
          themeMode: preferencias.tema.value,
          themeAnimationDuration: preferencias.reducirEfectos.value
              ? Duration.zero
              : const Duration(milliseconds: 200),
          builder: (context, child) => ConfiguracionAccesible(child: child!),
          routerConfig: _router,
        ),
      ),
    );
  }
}
