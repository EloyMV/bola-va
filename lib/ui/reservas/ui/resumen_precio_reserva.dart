import 'package:flutter/material.dart';

import '../../../domain/models/presupuesto_reserva.dart';
import '../../core/formatters/formatos.dart';
import '../../core/ui/linea_precio.dart';
import '../../core/ui/seccion_contenido.dart';

/// El mismo desglose utiliza el presupuesto de dominio en todos los pasos.
class ResumenPrecioReserva extends StatelessWidget {
  const ResumenPrecioReserva({
    super.key,
    required this.presupuesto,
    this.provisional = false,
  });
  final PresupuestoReserva? presupuesto;
  final bool provisional;

  @override
  Widget build(BuildContext context) {
    final precio = presupuesto;
    return SeccionContenido(
      titulo: provisional ? 'Precio provisional' : 'Desglose del precio',
      icono: Icons.receipt_long_outlined,
      child: precio == null
          ? const Text('Completa y corrige los datos para calcular el precio.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Duración: ${formatearDuracion(precio.duracion)}'),
                Text(
                  'Tarifa: ${formatearPrecio(precio.tarifaHoraCentimos)} €/hora',
                ),
                LineaPrecio(
                  etiqueta: 'Subtotal alquiler',
                  importe: precio.subtotalAlquilerCentimos,
                ),
                LineaPrecio(
                  etiqueta: 'Subtotal extras',
                  importe: precio.subtotalExtrasCentimos,
                ),
                const Divider(),
                LineaPrecio(
                  etiqueta: 'Total (EUR)',
                  importe: precio.totalCentimos,
                  total: true,
                ),
              ],
            ),
    );
  }
}
