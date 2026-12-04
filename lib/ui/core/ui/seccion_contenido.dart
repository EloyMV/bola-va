import 'package:flutter/material.dart';

import '../theme/app_bordes.dart';
import '../theme/app_espaciado.dart';

/// Agrupa el contenido con el mismo margen, título y color en toda la app.
class SeccionContenido extends StatelessWidget {
  const SeccionContenido({
    super.key,
    required this.titulo,
    required this.icono,
    required this.child,
  });

  final String titulo;
  final IconData icono;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppEspaciado.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppEspaciado.xs),
                  decoration: BoxDecoration(
                    color: colores.primaryContainer,
                    borderRadius: BorderRadius.circular(AppBordes.medio),
                  ),
                  child: Icon(
                    icono,
                    size: 22,
                    color: colores.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: AppEspaciado.sm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppEspaciado.xxs),
                    child: Semantics(
                      header: true,
                      child: Text(titulo, style: tema.textTheme.titleLarge),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppEspaciado.md),
              child: Divider(
                height: 1,
                color: colores.primary.withValues(alpha: 0.13),
              ),
            ),
            const SizedBox(height: AppEspaciado.md),
            child,
          ],
        ),
      ),
    );
  }
}
