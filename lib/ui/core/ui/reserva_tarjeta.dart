import 'package:flutter/material.dart';

import '../../../domain/models/reserva.dart';
import '../theme/app_colores.dart';
import '../theme/app_espaciado.dart';
import '../theme/colores_estado.dart';
import 'espacio_tarjeta.dart';

export '../../../domain/models/reserva.dart' show EstadoReserva;

class ReservaTarjeta extends StatelessWidget {
  const ReservaTarjeta({
    super.key,
    required this.nombreEspacio,
    required this.fecha,
    required this.hora,
    this.estado = EstadoReserva.confirmada,
    this.imagenUrl,
    this.precioTotal,
    this.referencia,
    this.onDetails,
    this.onCancel,
  });

  final String nombreEspacio;
  final String fecha;
  final String hora;
  final EstadoReserva estado;
  final String? imagenUrl;
  final String? precioTotal;
  final String? referencia;
  final VoidCallback? onDetails;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final (etiqueta, colorEstado, iconoEstado) = switch (estado) {
      EstadoReserva.confirmada => (
        'Confirmada',
        ColoresEstado.disponible(context),
        Icons.check_circle_outline,
      ),
      EstadoReserva.pendiente => (
        'Pendiente',
        ColoresEstado.pendiente(context),
        Icons.schedule,
      ),
      EstadoReserva.cancelada => (
        'Cancelada',
        ColoresEstado.cancelada(context),
        Icons.cancel_outlined,
      ),
    };

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: tema.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColores.accesoTinta, AppColores.primario],
              ),
            ),
            padding: const EdgeInsets.all(AppEspaciado.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BOLA VA  /  TU RESERVA',
                        style: tema.textTheme.labelSmall?.copyWith(
                          color: AppColores.acento,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppEspaciado.xs),
                      Text(
                        nombreEspacio,
                        style: tema.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                if (imagenUrl != null) ...[
                  const SizedBox(width: AppEspaciado.sm),
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 64,
                        child: EspacioImagen(
                          imagenUrl: imagenUrl!,
                          etiqueta: nombreEspacio,
                          altura: 64,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppEspaciado.md,
              AppEspaciado.sm,
              AppEspaciado.md,
              AppEspaciado.xxs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final dia = _DatoReserva(
                      icono: Icons.calendar_today_outlined,
                      texto: fecha,
                    );
                    final horario = _DatoReserva(
                      icono: Icons.schedule_outlined,
                      texto: hora,
                    );
                    if (constraints.maxWidth >= 620 &&
                        MediaQuery.textScalerOf(context).scale(14) <= 21) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: dia),
                          const SizedBox(width: AppEspaciado.md),
                          Expanded(child: horario),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        dia,
                        const SizedBox(height: AppEspaciado.xs),
                        horario,
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppEspaciado.xs),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppEspaciado.sm,
                  runSpacing: AppEspaciado.xxs,
                  children: [
                    if (precioTotal != null)
                      Text(
                        'Precio total: $precioTotal',
                        style: tema.textTheme.titleMedium?.copyWith(
                          color: tema.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    Chip(
                      avatar: Icon(iconoEstado, size: 18, color: colorEstado),
                      label: Text(etiqueta),
                      labelStyle: tema.textTheme.labelMedium?.copyWith(
                        color: colorEstado,
                      ),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: tema.colorScheme.surface,
                      side: BorderSide(color: colorEstado),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const _PerforacionTicket(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppEspaciado.md,
              AppEspaciado.xxs,
              AppEspaciado.md,
              AppEspaciado.sm,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppEspaciado.sm,
              runSpacing: AppEspaciado.xs,
              children: [
                if (referencia != null)
                  Text(
                    'REF. ${referencia!.toUpperCase()}',
                    style: tema.textTheme.labelSmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                      letterSpacing: 1,
                    ),
                  ),
                Wrap(
                  spacing: AppEspaciado.xs,
                  runSpacing: AppEspaciado.xxs,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onDetails,
                      icon: const Icon(Icons.receipt_long_outlined, size: 18),
                      label: const Text('Ver detalles'),
                    ),
                    if (estado != EstadoReserva.cancelada && onCancel != null)
                      TextButton.icon(
                        onPressed: onCancel,
                        icon: const Icon(Icons.event_busy_outlined, size: 18),
                        label: const Text('Cancelar'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DatoReserva extends StatelessWidget {
  const _DatoReserva({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: AppEspaciado.xs),
        Expanded(child: Text(texto)),
      ],
    );
  }
}

/// Los recortes y el punteado separan la reserva de su talón de acciones.
class _PerforacionTicket extends StatelessWidget {
  const _PerforacionTicket();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 22,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppEspaciado.lg),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cantidad = (constraints.maxWidth / 12).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var punto = 0; punto < cantidad; punto++)
                      Container(
                        width: 5,
                        height: 2,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          for (final izquierda in [true, false])
            Positioned(
              left: izquierda ? -11 : null,
              right: izquierda ? null : -11,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
