import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'ui/core/theme/app_tema.dart';
import 'ui/core/theme/app_preferencias.dart';
import 'ui/core/ui/configuracion_accesible.dart';
import 'ui/core/aplicacion_scope.dart';
import 'ui/core/app_dependencias.dart';
import 'ui/core/app_rutas.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.dependencias});
  final AppDependencias? dependencias;
  @override
  Widget build(BuildContext context) =>
      AplicacionScope(dependencias: dependencias, child: const _Aplicacion());
}

class _Aplicacion extends StatefulWidget {
  const _Aplicacion();

  @override
  State<_Aplicacion> createState() => _AplicacionState();
}

class _AplicacionState extends State<_Aplicacion> {
  GoRouter? _router;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _router ??= crearAppRutas(AplicacionScope.of(context));
  }

  @override
  void dispose() {
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppPreferencias.apariencia,
      builder: (context, child) => MaterialApp.router(
        title: 'Bola Va',
        debugShowCheckedModeBanner: false,
        theme: AppPreferencias.apoyoDaltonismo.value
            ? AppTema.claroAccesible
            : AppTema.claro,
        darkTheme: AppPreferencias.apoyoDaltonismo.value
            ? AppTema.oscuroAccesible
            : AppTema.oscuro,
        themeMode: AppPreferencias.tema.value,
        themeAnimationDuration: AppPreferencias.reducirEfectos.value
            ? Duration.zero
            : const Duration(milliseconds: 200),
        builder: (context, child) => ConfiguracionAccesible(child: child!),
        routerConfig: _router!,
      ),
    );
  }
}
