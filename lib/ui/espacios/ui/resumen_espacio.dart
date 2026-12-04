import 'package:flutter/material.dart';

import '../../../domain/models/espacio.dart';
import '../../core/formatters/formatos.dart';
import '../../core/theme/app_bordes.dart';
import '../../core/theme/app_colores.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/dato_etiqueta.dart';

/// Los datos principales se muestran una vez, junto a la galería.
class ResumenEspacio extends StatelessWidget {
  const ResumenEspacio({super.key, required this.espacio});

  final Espacio espacio;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppEspaciado.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(espacio.nombre, style: tema.textTheme.headlineSmall),
            ),
            const SizedBox(height: AppEspaciado.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 20,
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppEspaciado.xs),
                Expanded(
                  child: Text(
                    espacio.ubicacion,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppEspaciado.md),
            DatoEtiqueta(
              etiqueta: 'Aforo',
              valor: '${espacio.capacidad} jugadores',
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppEspaciado.md,
                vertical: AppEspaciado.sm,
              ),
              decoration: BoxDecoration(
                color: AppColores.verdeSuave,
                borderRadius: BorderRadius.circular(AppBordes.medio),
              ),
              child: Text(
                '${formatearPrecio(espacio.tarifaHoraCentimos)} €/hora',
                style: tema.textTheme.titleLarge?.copyWith(
                  color: AppColores.primario,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
