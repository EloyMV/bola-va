import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/reserva.dart';
import '../../core/aplicacion_scope.dart';
import '../../core/destinos_app.dart';
import '../../core/formatters/formatos.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/dato_etiqueta.dart';
import '../../core/ui/estado_vacio.dart';
import '../../core/ui/pagina_base.dart';
import '../../core/ui/seccion_contenido.dart';
import '../view_models/confirmacion_reserva_view_model.dart';
import 'mis_reservas_screen.dart';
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

  void _misReservas() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(DestinosApp.reservas);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/reservas'),
        builder: (_) => MisReservasScreen(fechaActual: widget.fechaActual),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([vm]),
    builder: (context, child) {
      final reserva = vm?.reserva;
      if (reserva == null) {
        return PaginaBase(
          titulo: 'Reserva no encontrada',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EstadoVacio(
                icono: Icons.event_busy_outlined,
                titulo: 'No se ha encontrado la reserva',
                mensaje:
                    'Comprueba el enlace y la sesión con la que has accedido.',
              ),
              FilledButton(
                onPressed: _misReservas,
                child: const Text('Ver mis reservas'),
              ),
            ],
          ),
        );
      }
      return PaginaBase(
        titulo: 'Reserva confirmada',
        subtitulo: 'Todo listo para tu próxima partida.',
        anchoMaximo: AppEspaciado.anchoFormulario,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SeccionContenido(
              titulo: reserva.espacio.nombre,
              icono: Icons.check_circle_outline,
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
                        ? 'Ninguno'
                        : reserva.extras
                              .map((extra) => extra.nombre)
                              .join(', '),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppEspaciado.md),
            ResumenPrecioReserva(presupuesto: reserva),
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
