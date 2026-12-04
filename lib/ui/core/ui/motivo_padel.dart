import 'package:flutter/material.dart';

import '../theme/app_colores.dart';

/// Pista de pádel vista desde arriba: paredes, red y líneas de servicio.
/// Se reutiliza como ilustración editorial y como motivo del fondo.
class MotivoPistaPadel extends StatelessWidget {
  const MotivoPistaPadel({super.key, this.mostrarPelota = true});

  final bool mostrarPelota;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.65,
      child: LayoutBuilder(
        builder: (context, limites) {
          final ancho = limites.maxWidth;
          final alto = limites.maxHeight;
          final linea = Colors.white.withValues(alpha: 0.7);

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: AppColores.accesoTinta.withValues(alpha: 0.2),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2878A6), Color(0xFF2067CD)],
                ),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: linea, width: 1.5),
              ),
              child: LayoutBuilder(
                builder: (context, pista) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: 0,
                      bottom: 0,
                      left: pista.maxWidth * 0.23,
                      child: Container(width: 1.5, color: linea),
                    ),
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: pista.maxWidth * 0.23,
                      child: Container(width: 1.5, color: linea),
                    ),
                    Positioned(
                      top: pista.maxHeight * 0.5,
                      left: pista.maxWidth * 0.23,
                      right: pista.maxWidth * 0.23,
                      child: Container(height: 1.5, color: linea),
                    ),
                    Positioned(
                      top: -5,
                      bottom: -5,
                      left: pista.maxWidth * 0.5,
                      child: Container(
                        width: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColores.accesoTinta.withValues(
                                alpha: 0.25,
                              ),
                              offset: const Offset(4, 3),
                              blurRadius: 3,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (mostrarPelota)
                      Positioned(
                        top: alto * 0.12,
                        right: ancho * 0.09,
                        child: PelotaPadel(tamano: ancho * 0.135),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Las costuras de la pelota también se resuelven con bordes, sin una imagen.
class PelotaPadel extends StatelessWidget {
  const PelotaPadel({super.key, this.tamano = 42});

  final double tamano;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: AppColores.acento,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColores.accesoTinta.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: Stack(
          children: [
            Positioned(
              top: -tamano * 0.15,
              bottom: -tamano * 0.15,
              left: -tamano * 0.62,
              width: tamano,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColores.accesoTinta.withValues(alpha: 0.45),
                    width: 2,
                  ),
                ),
              ),
            ),
            Positioned(
              top: -tamano * 0.15,
              bottom: -tamano * 0.15,
              right: -tamano * 0.62,
              width: tamano,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColores.accesoTinta.withValues(alpha: 0.45),
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
