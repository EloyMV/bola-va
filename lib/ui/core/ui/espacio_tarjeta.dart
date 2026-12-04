import 'package:flutter/material.dart';

import '../../../domain/models/espacio.dart';
import '../formatters/formatos.dart';
import '../theme/app_bordes.dart';
import '../theme/app_colores.dart';
import '../theme/app_espaciado.dart';
import '../theme/colores_estado.dart';
import 'espacio_imagen.dart';

export 'espacio_imagen.dart';

/// Tarjeta visual de una pista. Recibe textos y una acción desde la pantalla.
class EspacioTarjeta extends StatelessWidget {
  const EspacioTarjeta({
    super.key,
    this.espacio,
    this.nombre,
    this.ubicacion,
    this.precio,
    this.capacidad,
    this.actividades = const [],
    this.imagenUrl,
    this.detalle,
    this.disponible,
    this.onTap,
    this.compacta = false,
  }) : assert(espacio != null || nombre != null),
       assert(espacio != null || ubicacion != null);

  final Espacio? espacio;
  final String? nombre;
  final String? ubicacion;
  final String? precio;
  final String? capacidad;
  final List<String> actividades;
  final String? imagenUrl;
  final String? detalle;
  final bool? disponible;
  final VoidCallback? onTap;

  /// La portada conserva los datos principales sin repetir la ficha completa.
  final bool compacta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final nombreVisible = espacio?.nombre ?? nombre!;
    final ubicacionVisible = espacio?.ubicacion ?? ubicacion!;
    final capacidadVisible = capacidad ?? espacio?.capacidad.toString();
    final precioVisible = espacio == null
        ? precio
        : '${formatearPrecio(espacio!.tarifaHoraCentimos)} €/hora';
    final actividadesVisibles = espacio?.actividades ?? actividades;
    final imagenVisible = espacio?.imagenUrl ?? imagenUrl;
    final detalleVisible = detalle ?? espacio?.descripcion;
    final disponibleVisible = disponible ?? espacio?.disponible ?? true;
    final colorEstado = disponibleVisible
        ? ColoresEstado.disponible(context)
        : ColoresEstado.ocupado(context);

    return Semantics(
      container: true,
      button: onTap != null,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (imagenVisible != null)
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 10,
                      child: EspacioImagen(
                        imagenUrl: imagenVisible,
                        etiqueta: nombreVisible,
                      ),
                    ),
                    Positioned(
                      left: AppEspaciado.sm,
                      top: AppEspaciado.sm,
                      right: AppEspaciado.sm,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: _EstadoPista(
                          disponible: disponibleVisible,
                          color: colorEstado,
                        ),
                      ),
                    ),
                  ],
                ),
              Padding(
                padding: const EdgeInsets.all(AppEspaciado.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            nombreVisible,
                            style: tema.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (onTap != null) ...[
                          const SizedBox(width: AppEspaciado.xs),
                          Padding(
                            padding: const EdgeInsets.all(AppEspaciado.xxs),
                            child: Icon(
                              Icons.arrow_outward,
                              size: 20,
                              color: tema.colorScheme.secondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppEspaciado.xs),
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
                            ubicacionVisible,
                            style: tema.textTheme.bodyMedium?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (!compacta && detalleVisible != null) ...[
                      const SizedBox(height: AppEspaciado.sm),
                      Text(
                        detalleVisible,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: AppEspaciado.md),
                    if (precioVisible != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppEspaciado.sm,
                          vertical: AppEspaciado.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColores.verdeSuave,
                          borderRadius: BorderRadius.circular(AppBordes.medio),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.sports_tennis,
                              size: 20,
                              color: AppColores.primario,
                            ),
                            const SizedBox(width: AppEspaciado.xs),
                            Expanded(
                              child: Text(
                                precioVisible,
                                style: tema.textTheme.titleMedium?.copyWith(
                                  color: AppColores.primario,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!compacta) const SizedBox(height: AppEspaciado.sm),
                    ],
                    if (!compacta)
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppEspaciado.md,
                        runSpacing: AppEspaciado.xs,
                        children: [
                          if (capacidadVisible != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.groups_outlined,
                                  size: 20,
                                  color: tema.colorScheme.primary,
                                ),
                                const SizedBox(width: AppEspaciado.xs),
                                Flexible(
                                  child: Text(
                                    'Hasta $capacidadVisible jugadores',
                                    style: tema.textTheme.bodyMedium?.copyWith(
                                      color: tema.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (imagenVisible == null)
                            _EstadoPista(
                              disponible: disponibleVisible,
                              color: colorEstado,
                            ),
                        ],
                      ),
                    if (!compacta && actividadesVisibles.isNotEmpty) ...[
                      const SizedBox(height: AppEspaciado.sm),
                      Wrap(
                        spacing: AppEspaciado.xs,
                        runSpacing: AppEspaciado.xs,
                        children: [
                          for (final actividad in actividadesVisibles)
                            Chip(
                              label: Text(actividad),
                              visualDensity: VisualDensity.compact,
                              backgroundColor:
                                  tema.colorScheme.surfaceContainerLow,
                              side: BorderSide(color: Colors.transparent),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoPista extends StatelessWidget {
  const _EstadoPista({required this.disponible, required this.color});

  final bool disponible;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppEspaciado.sm,
        vertical: AppEspaciado.xs,
      ),
      decoration: BoxDecoration(
        color: tema.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppBordes.redondo),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            disponible ? Icons.check_circle_outline : Icons.block,
            size: 18,
            color: color,
          ),
          const SizedBox(width: AppEspaciado.xxs),
          Flexible(
            child: Text(
              disponible ? 'Disponible' : 'Ocupado',
              style: tema.textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
