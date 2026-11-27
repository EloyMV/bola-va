import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../core/aplicacion_scope.dart';
import '../../core/destinos_app.dart';
import '../../core/formatters/formatos.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/theme/app_preferencias.dart';
import '../../core/ui/pagina_base.dart';
import '../../core/ui/estado_vacio.dart';
import '../../core/ui/seccion_contenido.dart';
import '../../core/ui/selector_disponibilidad.dart';
import '../../core/ui/linea_precio.dart';
import '../../core/ui/navegacion_principal.dart';
import '../view_models/nueva_reserva_view_model.dart';
import 'confirmacion_reserva_screen.dart';
export 'confirmacion_reserva_screen.dart';

class NuevaReservaScreen extends StatefulWidget {
  const NuevaReservaScreen({
    super.key,
    this.espacio,
    this.contenido,
    this.fechaActual,
    this.turnoInicial,
  });
  final Espacio? espacio;
  final Widget? contenido;
  final DateTime? fechaActual;
  final FranjaDisponibilidad? turnoInicial;
  @override
  State<NuevaReservaScreen> createState() => _NuevaReservaState();
}

class _NuevaReservaState extends State<NuevaReservaScreen> {
  NuevaReservaViewModel? vm;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.espacio != null) {
      vm ??= AplicacionScope.of(context).crearNuevaReserva(
        widget.espacio!,
        fechaActual: widget.fechaActual,
        turnoInicial: widget.turnoInicial,
        horarioFavorito: AppPreferencias.horarioFavorito.value,
      );
    }
  }

  @override
  void dispose() {
    vm?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (vm == null) {
      return PaginaBase(
        titulo: 'Nueva reserva',
        child:
            widget.contenido ??
            const EstadoVacio(
              icono: Icons.event,
              titulo: 'Elige una pista',
              mensaje: 'Abre un espacio para consultar sus turnos y reservar.',
            ),
      );
    }
    return ListenableBuilder(
      listenable: vm!,
      builder: (context, child) => PaginaBase(
        titulo: 'Nueva reserva',
        subtitulo: vm!.espacio.nombre,
        seccionActual: SeccionPrincipal.espacios,
        mostrarAtras: true,
        anchoMaximo: AppEspaciado.anchoFormulario,
        child:
            widget.contenido ??
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SeccionContenido(
                  titulo: 'Datos de la reserva',
                  icono: Icons.event_available_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        key: ValueKey('selector-periodo-${vm!.horario}'),
                        initialValue: vm!.horario,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Horario'),
                        items: [
                          for (final periodo
                              in AppPreferencias.horariosFavoritos)
                            DropdownMenuItem(
                              value: periodo,
                              child: Text(periodo),
                            ),
                        ],
                        onChanged: (valor) {
                          if (valor != null) vm!.seleccionarPeriodo(valor);
                        },
                      ),
                      const SizedBox(height: AppEspaciado.sm),
                      DropdownButtonFormField<String>(
                        key: const Key('actividad'),
                        initialValue: vm!.actividad,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Actividad',
                        ),
                        items: [
                          for (final a in vm!.espacio.actividades)
                            DropdownMenuItem(value: a, child: Text(a)),
                        ],
                        onChanged: (a) {
                          if (a != null) vm!.seleccionarActividad(a);
                        },
                      ),
                      const SizedBox(height: AppEspaciado.sm),
                      SelectorDisponibilidad(
                        dias: vm!.semana,
                        fecha: vm!.fechaSeleccionada,
                        turnos: vm!.turnos,
                        turno: vm!.turno,
                        onDia: vm!.seleccionarDia,
                        onTurno: (i) {
                          final turno = vm!.turnos[i];
                          if (turno.libre) vm!.seleccionarTurno(turno);
                        },
                      ),
                      const SizedBox(height: AppEspaciado.sm),
                      DropdownButtonFormField<int>(
                        key: const Key('asistentes'),
                        initialValue: vm!.numeroAsistentes,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Número de asistentes',
                        ),
                        items: [
                          for (var i = 1; i <= vm!.espacio.capacidad; i++)
                            DropdownMenuItem(
                              value: i,
                              child: Text('$i personas'),
                            ),
                        ],
                        onChanged: (n) {
                          if (n != null) vm!.cambiarAsistentes(n);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppEspaciado.md),
                SeccionContenido(
                  titulo: 'Incluido en el espacio',
                  icono: Icons.check_circle_outline,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final s in vm!.espacio.servicios.where(
                        (s) => s.precioCentimos == null,
                      ))
                        Text('✓ ${s.nombre}'),
                    ],
                  ),
                ),
                const SizedBox(height: AppEspaciado.md),
                SeccionContenido(
                  titulo: 'Servicios extra',
                  icono: Icons.add_circle_outline,
                  child: Column(
                    children: [
                      for (final extra in vm!.extrasDisponibles)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(extra.nombre),
                          subtitle: Text(
                            '${formatearPrecio(extra.precioCentimos!)} € por reserva',
                          ),
                          value: vm!.extraSeleccionado(extra),
                          onChanged: (v) => vm!.cambiarExtra(extra, v ?? false),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppEspaciado.md),
                SeccionContenido(
                  titulo: 'Resumen del precio',
                  icono: Icons.receipt_long_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (vm!.presupuesto != null) ...[
                        Text(
                          'Duración: ${formatearDuracion(vm!.presupuesto!.duracion)}',
                        ),
                        Text(
                          'Tarifa: ${formatearPrecio(vm!.presupuesto!.tarifaHoraCentimos)} €/hora',
                        ),
                        LineaPrecio(
                          etiqueta: 'Subtotal alquiler',
                          importe: vm!.presupuesto!.subtotalAlquilerCentimos,
                        ),
                        LineaPrecio(
                          etiqueta: 'Subtotal extras',
                          importe: vm!.presupuesto!.subtotalExtrasCentimos,
                        ),
                        const Divider(),
                        LineaPrecio(
                          etiqueta: 'Total',
                          importe: vm!.presupuesto!.totalCentimos,
                          total: true,
                        ),
                      ] else
                        const Text(
                          'No quedan turnos disponibles para este día.',
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppEspaciado.md),
                ValueListenableBuilder<bool>(
                  valueListenable: AppPreferencias.avisosReservas,
                  builder: (context, mostrar, child) => mostrar
                      ? const Padding(
                          key: Key('aviso-reserva'),
                          padding: EdgeInsets.only(bottom: 16),
                          child: Text(
                            'Comprueba el horario y las condiciones antes de reservar.',
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (vm!.error != null)
                  Text(
                    vm!.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                FilledButton(
                  onPressed: vm!.turno == null || vm!.confirmada != null
                      ? null
                      : () {
                          final reserva = vm!.confirmar();
                          if (reserva != null) {
                            final router = GoRouter.maybeOf(context);
                            if (router != null) {
                              router.go(DestinosApp.detalleReserva(reserva.id));
                            } else {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) => ConfirmacionReservaScreen(
                                    reserva: reserva,
                                    fechaActual: widget.fechaActual,
                                  ),
                                ),
                              );
                            }
                          }
                        },
                  child: const Text('Confirmar reserva'),
                ),
              ],
            ),
      ),
    );
  }
}
