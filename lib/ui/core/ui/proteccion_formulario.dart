import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../espacios/ui/espacios_screen.dart';
import '../destinos_app.dart';

/// El mismo diálogo y la misma jerarquía de acciones para los tres formularios.
Future<bool> confirmarAccion(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  required String aceptar,
  String cancelar = 'Cancelar',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelar),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(aceptar),
          ),
        ],
      ),
    ) ==
    true;

Future<bool> confirmarLimpieza(BuildContext context) => confirmarAccion(
  context,
  titulo: '¿Limpiar el formulario?',
  mensaje: 'Se restablecerán los campos y se quitarán los errores.',
  aceptar: 'Limpiar',
);

/// También se consulta antes de cambiar de sección: PopScope no intercepta eso.
Future<bool> confirmarSalidaFormulario(
  BuildContext context, {
  bool? tieneCambios,
}) async {
  final proteccion = context.getInheritedWidgetOfExactType<_FormularioScope>();
  if (proteccion != null) return proteccion.estado.confirmarSalida();
  return tieneCambios != true || await confirmarDescarte(context);
}

Future<bool> confirmarDescarte(BuildContext context) => confirmarAccion(
  context,
  titulo: '¿Descartar los cambios?',
  mensaje: 'Si sales ahora, se perderán los datos escritos.',
  aceptar: 'Descartar cambios',
  cancelar: 'Seguir editando',
);

class ProteccionFormulario extends StatefulWidget {
  const ProteccionFormulario({
    super.key,
    required this.tieneCambios,
    required this.child,
    this.protegerAtras = true,
    this.alVolverSinRuta,
  });
  final bool Function() tieneCambios;
  final bool protegerAtras;
  final VoidCallback? alVolverSinRuta;
  final Widget child;

  @override
  State<ProteccionFormulario> createState() => _ProteccionFormularioState();
}

class _ProteccionFormularioState extends State<ProteccionFormulario> {
  Future<bool>? _confirmacion;
  bool _salidaAutorizada = false;

  Future<bool> confirmarSalida() async {
    if (!widget.tieneCambios()) return true;
    // Dos pulsaciones rápidas comparten la misma pregunta.
    if (_confirmacion != null) return _confirmacion!;
    _confirmacion = confirmarDescarte(context);
    try {
      return await _confirmacion!;
    } finally {
      _confirmacion = null;
    }
  }

  Future<void> _volver(bool didPop, Object? result) async {
    if (didPop || !widget.protegerAtras) return;
    if (!await confirmarSalida() || !mounted) return;
    setState(() => _salidaAutorizada = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop(result);
      } else if (widget.alVolverSinRuta != null) {
        widget.alVolverSinRuta!();
      } else {
        router.go(DestinosApp.espacios);
      }
      return;
    }
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(result);
    } else if (widget.alVolverSinRuta != null) {
      widget.alVolverSinRuta!();
    } else {
      navigator.pushReplacement<void, void>(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/espacios'),
          builder: (_) => const EspaciosScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _FormularioScope(
    estado: this,
    child: PopScope<Object?>(
      canPop:
          _salidaAutorizada ||
          !widget.protegerAtras ||
          (!widget.tieneCambios() && widget.alVolverSinRuta == null),
      onPopInvokedWithResult: _volver,
      child: widget.child,
    ),
  );
}

class _FormularioScope extends InheritedWidget {
  const _FormularioScope({required this.estado, required super.child});
  final _ProteccionFormularioState estado;
  @override
  bool updateShouldNotify(_FormularioScope oldWidget) => false;
}
