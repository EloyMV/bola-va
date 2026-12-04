import 'package:flutter/material.dart';

/// Entrada breve y finita. El contenido se conserva mientras cambia la opacidad.
class EntradaAnimada extends StatelessWidget {
  const EntradaAnimada({super.key, required this.child, this.orden = 0});

  final Widget child;
  final int orden;

  @override
  Widget build(BuildContext context) {
    final reducir = MediaQuery.disableAnimationsOf(context);
    final espera = orden.clamp(0, 4) * 65;
    final duracion = 360 + espera;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reducir ? 1 : 0, end: 1),
      duration: reducir ? Duration.zero : Duration(milliseconds: duracion),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, valor, contenido) {
        final inicio = espera / duracion;
        final progreso = reducir
            ? 1.0
            : ((valor - inicio) / (1 - inicio)).clamp(0.0, 1.0);
        return Opacity(
          opacity: progreso,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - progreso)),
            child: contenido,
          ),
        );
      },
    );
  }
}
