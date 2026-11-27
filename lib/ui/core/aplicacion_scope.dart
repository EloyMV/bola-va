import 'package:flutter/material.dart';

import 'app_dependencias.dart';

/// Comparte las dependencias creadas al arrancar; no almacena estado global.
class AplicacionScope extends StatefulWidget {
  const AplicacionScope({super.key, required this.child, this.dependencias});
  final Widget child;
  final AppDependencias? dependencias;
  static AppDependencias of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_DependenciasHeredadas>()!
      .dependencias;
  static AppDependencias? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_DependenciasHeredadas>()
      ?.dependencias;
  @override
  State<AplicacionScope> createState() => _AplicacionScopeState();
}

class _AplicacionScopeState extends State<AplicacionScope> {
  late final AppDependencias dependencias =
      widget.dependencias ?? AppDependencias();
  @override
  Widget build(BuildContext context) =>
      _DependenciasHeredadas(dependencias: dependencias, child: widget.child);
  @override
  void dispose() {
    if (widget.dependencias == null) dependencias.dispose();
    super.dispose();
  }
}

class _DependenciasHeredadas extends InheritedWidget {
  const _DependenciasHeredadas({
    required this.dependencias,
    required super.child,
  });
  final AppDependencias dependencias;
  @override
  bool updateShouldNotify(_DependenciasHeredadas oldWidget) =>
      dependencias != oldWidget.dependencias;
}
