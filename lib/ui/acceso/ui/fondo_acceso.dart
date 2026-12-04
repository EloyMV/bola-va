import 'package:flutter/material.dart';

import '../../core/theme/app_colores.dart';
import '../../core/ui/motivo_padel.dart';

/// Las pistas forman parte del fondo sin competir con los campos del formulario.
class FondoAcceso extends StatelessWidget {
  const FondoAcceso({super.key});

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: esOscuro
                  ? const [Color(0xFF102E2A), Color(0xFF12221F)]
                  : const [Color(0xFFEDF4F0), Color(0xFFE6F0EE)],
            ),
          ),
        ),
        Positioned(
          top: -110,
          right: -210,
          width: 650,
          child: Opacity(
            opacity: esOscuro ? 0.18 : 0.16,
            child: Transform.rotate(
              angle: 0.34,
              child: const MotivoPistaPadel(mostrarPelota: false),
            ),
          ),
        ),
        Positioned(
          bottom: -180,
          left: -180,
          width: 560,
          child: Opacity(
            opacity: esOscuro ? 0.14 : 0.10,
            child: Transform.rotate(
              angle: -0.34,
              child: const MotivoPistaPadel(mostrarPelota: false),
            ),
          ),
        ),
        Positioned(
          top: 98,
          right: -48,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColores.acento.withValues(alpha: esOscuro ? 0.1 : 0.48),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}
