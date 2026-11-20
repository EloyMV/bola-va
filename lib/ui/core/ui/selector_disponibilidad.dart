import 'package:flutter/material.dart';

import '../../../domain/models/disponibilidad_dia.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../formatters/formatos.dart';
import '../theme/app_espaciado.dart';
import '../theme/colores_estado.dart';

/// Selector común: siempre presenta los siete días y el turno activo.
class SelectorDisponibilidad extends StatelessWidget {
  const SelectorDisponibilidad({
    super.key,
    required this.dias,
    required this.fecha,
    required this.turnos,
    required this.turno,
    required this.onDia,
    required this.onTurno,
    this.mostrarEstado = true,
  });
  final List<DisponibilidadDia> dias;
  final DateTime fecha;
  final List<FranjaDisponibilidad> turnos;
  final FranjaDisponibilidad? turno;
  final ValueChanged<DateTime> onDia;
  final ValueChanged<int> onTurno;
  final bool mostrarEstado;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DefaultTabController(
        key: ValueKey(fecha),
        length: dias.length,
        initialIndex: dias
            .indexWhere((d) => d.fecha == fecha)
            .clamp(0, dias.length - 1),
        child: TabBar(
          isScrollable: true,
          onTap: (i) => onDia(dias[i].fecha),
          tabs: [
            for (final dia in dias) Tab(text: formatearFechaCorta(dia.fecha)),
          ],
        ),
      ),
      const SizedBox(height: AppEspaciado.sm),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < turnos.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: AppEspaciado.xs),
                child: ChoiceChip(
                  key: ValueKey('turno-${turnos[i].inicio.toIso8601String()}'),
                  selected: turno?.inicio == turnos[i].inicio,
                  onSelected: (_) => onTurno(i),
                  avatar: mostrarEstado
                      ? Icon(
                          turnos[i].libre
                              ? Icons.check_circle_outline
                              : Icons.block,
                          color: turnos[i].libre
                              ? ColoresEstado.disponible(context)
                              : ColoresEstado.ocupado(context),
                          size: 18,
                        )
                      : null,
                  label: Text(
                    '${formatearHora(turnos[i].inicio)}–${formatearHora(turnos[i].fin)}${mostrarEstado ? (turnos[i].libre ? ' · Libre' : ' · Ocupada') : ''}',
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
