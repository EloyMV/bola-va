import 'package:flutter/material.dart';

import '../../../domain/models/espacio.dart';
import '../../core/formatters/formatos.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/seccion_contenido.dart';

/// Presenta las opciones del espacio; se eligen en el formulario de reserva.
class OpcionesEspacio extends StatelessWidget {
  const OpcionesEspacio({super.key, required this.espacio});

  final Espacio espacio;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SeccionContenido(
      titulo: 'Opciones de la pista',
      icono: Icons.sports_tennis_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (espacio.actividades.isNotEmpty) ...[
            Text('Actividades admitidas', style: tema.textTheme.titleMedium),
            const SizedBox(height: AppEspaciado.xs),
            Text(espacio.actividades.join(' · ')),
          ],
          if (espacio.servicios.isNotEmpty) ...[
            if (espacio.actividades.isNotEmpty)
              const SizedBox(height: AppEspaciado.md),
            Text('Equipamiento y servicios', style: tema.textTheme.titleMedium),
            const SizedBox(height: AppEspaciado.xs),
            for (final servicio in espacio.servicios)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppEspaciado.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      servicio.precioCentimos == null
                          ? Icons.check_circle_outline
                          : Icons.add_circle_outline,
                      color: tema.colorScheme.primary,
                      size: 22,
                    ),
                    const SizedBox(width: AppEspaciado.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            servicio.nombre,
                            style: tema.textTheme.labelLarge,
                          ),
                          Text(
                            servicio.precioCentimos == null
                                ? 'Incluido'
                                : '${formatearPrecio(servicio.precioCentimos!)} € por reserva',
                            style: tema.textTheme.bodyMedium?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (espacio.actividades.isNotEmpty ||
              espacio.servicios.any(
                (servicio) => servicio.precioCentimos != null,
              ))
            Padding(
              padding: const EdgeInsets.only(top: AppEspaciado.sm),
              child: Text(
                'Las opciones se eligen al reservar.',
                style: tema.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
