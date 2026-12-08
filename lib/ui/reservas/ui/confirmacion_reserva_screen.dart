import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/reserva.dart';
import '../../core/aplicacion_scope.dart';
import '../../core/destinos_app.dart';
import '../../core/formatters/formatos.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/dato_etiqueta.dart';
import '../../core/ui/estado_ruta.dart';
import '../../core/ui/linea_precio.dart';
import '../../core/ui/pagina_base.dart';
import '../../core/ui/seccion_contenido.dart';
import '../view_models/confirmacion_reserva_view_model.dart';
import 'resumen_precio_reserva.dart';

class ConfirmacionReservaScreen extends StatefulWidget {
  const ConfirmacionReservaScreen({
    super.key,
    this.reservaId,
    this.reserva,
    this.fechaActual,
  });
  final String? reservaId;
  final Reserva? reserva;
  final DateTime? fechaActual;

  @override
  State<ConfirmacionReservaScreen> createState() => _ConfirmacionReservaState();
}

class _ConfirmacionReservaState extends State<ConfirmacionReservaScreen> {
  ConfirmacionReservaViewModel? vm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = widget.reservaId ?? widget.reserva?.id;
    if (id != null) {
      vm ??= AplicacionScope.of(context).crearConfirmacionReserva(id);
    }
  }

  @override
  void dispose() {
    vm?.dispose();
    super.dispose();
  }

  void _misReservas() => context.go(DestinosApp.reservas);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([vm]),
    builder: (context, child) {
      final reserva = vm?.reserva;
      if (reserva == null) {
        return const ReservaNoDisponible();
      }
      final contacto = reserva.espacio.contacto;
      return PaginaBase(
        titulo: switch (reserva.estado) {
          EstadoReserva.confirmada => 'Reserva confirmada',
          EstadoReserva.pendiente => 'Reserva pendiente',
          EstadoReserva.cancelada => 'Reserva cancelada',
        },
        subtitulo: switch (reserva.estado) {
          EstadoReserva.confirmada => 'Consulta los datos de tu partida.',
          EstadoReserva.pendiente =>
            'La reserva está pendiente de confirmación.',
          EstadoReserva.cancelada => 'Esta reserva ya no está activa.',
        },
        anchoMaximo: AppEspaciado.anchoFormulario,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SeccionContenido(
              titulo: reserva.espacio.nombre,
              icono: switch (reserva.estado) {
                EstadoReserva.confirmada => Icons.check_circle_outline,
                EstadoReserva.pendiente => Icons.schedule_outlined,
                EstadoReserva.cancelada => Icons.event_busy_outlined,
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DatoEtiqueta(etiqueta: 'Actividad', valor: reserva.actividad),
                  DatoEtiqueta(
                    etiqueta: 'Usuario',
                    valor: reserva.usuario.nombre,
                  ),
                  DatoEtiqueta(
                    etiqueta: 'Fecha',
                    valor: formatearFecha(reserva.inicio),
                  ),
                  DatoEtiqueta(
                    etiqueta: 'Hora de inicio',
                    valor: formatearHora(reserva.inicio),
                  ),
                  DatoEtiqueta(
                    etiqueta: 'Hora de fin',
                    valor: formatearHora(reserva.fin),
                  ),
                  DatoEtiqueta(
                    etiqueta:
                        'Asistentes (${reserva.asistentes.length}/${reserva.espacio.capacidad})',
                    valor: reserva.asistentes.join(', '),
                  ),
                  DatoEtiqueta(
                    etiqueta: 'Extras',
                    valor: reserva.extras.isEmpty
                        ? 'Sin extras'
                        : reserva.extras
                              .map((extra) => extra.nombre)
                              .join(', '),
                  ),
                  for (final extra in reserva.extras)
                    LineaPrecio(
                      etiqueta: extra.nombre,
                      importe: extra.totalCentimos,
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppEspaciado.md),
            ResumenPrecioReserva(presupuesto: reserva),
            if (contacto != null) ...[
              const SizedBox(height: AppEspaciado.md),
              SeccionContenido(
                titulo: 'Contacto del espacio',
                icono: Icons.contact_phone_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DatoEtiqueta(
                      etiqueta: 'Responsable',
                      valor: contacto.nombre,
                    ),
                    DatoEtiqueta(
                      etiqueta: 'Teléfono',
                      valor: contacto.telefono,
                    ),
                    DatoEtiqueta(etiqueta: 'Correo', valor: contacto.correo),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppEspaciado.md),
            FilledButton.icon(
              onPressed: _misReservas,
              icon: const Icon(Icons.event_note_outlined),
              label: const Text('Ver mis reservas'),
            ),
          ],
        ),
      );
    },
  );
}
