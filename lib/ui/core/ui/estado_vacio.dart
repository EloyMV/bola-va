import 'package:flutter/material.dart';

import '../theme/app_bordes.dart';
import '../theme/app_espaciado.dart';

/// Presentación compartida para listas vacías y secciones pendientes de datos.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;

    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppEspaciado.lg,
          vertical: AppEspaciado.xl,
        ),
        decoration: BoxDecoration(
          color: colores.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppBordes.grande),
          border: Border.all(color: colores.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppEspaciado.md),
              decoration: BoxDecoration(
                color: colores.primaryContainer,
                borderRadius: BorderRadius.circular(AppBordes.grande),
                border: Border.all(
                  color: colores.primary.withValues(alpha: 0.12),
                ),
              ),
              child: Icon(
                icono,
                size: AppEspaciado.xxl,
                color: colores.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppEspaciado.md),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleLarge,
            ),
            const SizedBox(height: AppEspaciado.xs),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: colores.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
