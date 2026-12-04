import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/aplicacion_scope.dart';
import '../../core/destinos_app.dart';
import '../view_models/mis_reservas_view_model.dart';
import '../../../domain/models/reserva.dart';
import '../../core/formatters/formatos.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/dato_etiqueta.dart';
import '../../core/ui/estado_vacio.dart';
import '../../core/ui/entrada_animada.dart';
import '../../core/ui/navegacion_principal.dart';
import '../../core/ui/pagina_base.dart';
import '../../core/ui/reserva_tarjeta.dart';

class MisReservasScreen extends StatefulWidget {
  const MisReservasScreen({super.key, this.contenido, this.fechaActual});

  final Widget? contenido;
  final DateTime? fechaActual;

  @override
  State<MisReservasScreen> createState() => _MisReservasState();
}

class _MisReservasState extends State<MisReservasScreen> {
  late MisReservasViewModel viewModel;
  bool _creado = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_creado) {
      viewModel = AplicacionScope.of(context)
          .crearMisReservas(fechaActual: widget.fechaActual);
      _creado = true;
    }
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PaginaBase(
    titulo: 'Mis reservas',
    anchoMaximo: 820,
    seccionActual: SeccionPrincipal.reservas,
    child:
        widget.contenido ??
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListenableBuilder(
              listenable: viewModel,
              builder: (context, child) {
                final proximas = viewModel.reservas;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ResumenReservas(reservas: proximas),
                    const SizedBox(height: AppEspaciado.md),
                    if (proximas.isEmpty)
                      const EstadoVacio(
                        icono: Icons.event_note_outlined,
                        titulo: 'No tienes reservas próximas.',
                        mensaje: 'Explora las pistas y prepara tu siguiente partida.',
                      ),
                    for (
                      var indice = 0;
                      indice < proximas.length;
                      indice++
                    ) ...[
                      if (indice > 0) const SizedBox(height: AppEspaciado.sm),
                      EntradaAnimada(
                        key: ValueKey('entrada-${proximas[indice].id}'),
                        orden: indice.clamp(0, 5),
                        child: _tarjeta(context, proximas[indice]),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
  );

  Widget _tarjeta(BuildContext context, Reserva reserva) => ReservaTarjeta(
    key: ValueKey('reserva-${reserva.id}'),
    nombreEspacio: reserva.espacio.nombre,
    imagenUrl: reserva.espacio.imagenUrl,
    fecha: formatearFecha(reserva.inicio),
    hora: 'De ${formatearHora(reserva.inicio)} a ${formatearHora(reserva.fin)}',
    estado: reserva.estado,
    precioTotal: '${formatearPrecio(reserva.totalCentimos)} €',
    referencia: reserva.id,
    onDetails: () {
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        router.push(DestinosApp.detalleReserva(reserva.id));
      } else {
        _mostrarDetalles(context, reserva);
      }
    },
    onCancel: () => _confirmarCancelacion(context, reserva),
  );

  Future<void> _confirmarCancelacion(
    BuildContext context,
    Reserva reserva,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar reserva'),
        content: Text(
          '¿Quieres cancelar tu reserva en ${reserva.espacio.nombre}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );
    if (confirmar == true) viewModel.cancelar(reserva.id);
  }

  void _mostrarDetalles(BuildContext context, Reserva reserva) {
    final contacto = reserva.espacio.contacto;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Detalles · ${reserva.espacio.nombre}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Actividad: ${reserva.actividad}'),
              const SizedBox(height: AppEspaciado.xs),
              Text('Usuario: ${reserva.usuario.nombre}'),
              Text('Asistentes: ${reserva.asistentes.length}'),
              Text(reserva.asistentes.join(', ')),
              const SizedBox(height: AppEspaciado.xs),
              const Text('Servicios contratados:'),
              if (reserva.extras.isEmpty) const Text('Sin extras'),
              for (final extra in reserva.extras)
                Text(
                  '${extra.nombre} · ${formatearPrecio(extra.totalCentimos)} €',
                ),
              const SizedBox(height: AppEspaciado.xs),
              Text('Precio total: ${formatearPrecio(reserva.totalCentimos)} €'),
              if (contacto != null) ...[
                const SizedBox(height: AppEspaciado.sm),
                const Text('Contacto del espacio'),
                DatoEtiqueta(etiqueta: 'Responsable', valor: contacto.nombre),
                DatoEtiqueta(etiqueta: 'Teléfono', valor: contacto.telefono),
                DatoEtiqueta(etiqueta: 'Correo', valor: contacto.correo),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _ResumenReservas extends StatelessWidget {
  const _ResumenReservas({required this.reservas});

  final List<Reserva> reservas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final pendientes = reservas
        .where((reserva) => reserva.estado == EstadoReserva.pendiente)
        .length;
    final cantidad = reservas.length;
    final resumen = cantidad == 1
        ? '1 próxima partida'
        : '$cantidad próximas partidas';

    return Container(
      padding: const EdgeInsets.all(AppEspaciado.md),
      decoration: BoxDecoration(
        color: tema.colorScheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: tema.colorScheme.primary.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tema.colorScheme.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.confirmation_number_outlined,
              color: tema.colorScheme.onPrimary,
            ),
          ),
          const SizedBox(width: AppEspaciado.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tu agenda de pista',
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppEspaciado.xxs),
                Text(
                  pendientes == 0
                      ? resumen
                      : '$resumen · $pendientes por confirmar',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
