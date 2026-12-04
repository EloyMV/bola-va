import 'package:flutter/material.dart';

import '../theme/app_colores.dart';
import 'motivo_padel.dart';

/// Fondo compartido: el centro queda tranquilo para leer formularios y tickets.
class FondoClub extends StatelessWidget {
  const FondoClub({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final oscuro = tema.brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: tema.scaffoldBackgroundColor),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tema.colorScheme.primary.withValues(
                  alpha: oscuro ? 0.035 : 0.07,
                ),
                Colors.transparent,
                tema.colorScheme.secondary.withValues(alpha: 0.035),
              ],
            ),
          ),
        ),
        Positioned(
          top: -90,
          right: -210,
          width: 520,
          child: Opacity(
            opacity: oscuro ? 0.10 : 0.09,
            child: Transform.rotate(
              angle: 0.25,
              child: const MotivoPistaPadel(mostrarPelota: false),
            ),
          ),
        ),
        Positioned(
          bottom: -180,
          left: -180,
          child: Container(
            width: 350,
            height: 350,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColores.primario.withValues(alpha: 0.055),
                width: 44,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
