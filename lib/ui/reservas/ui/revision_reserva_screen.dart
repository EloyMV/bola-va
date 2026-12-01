import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/destinos_app.dart';
import '../../core/formatters/formatos.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/dato_etiqueta.dart';
import '../../core/ui/estado_vacio.dart';
import '../../core/ui/pagina_base.dart';
import '../../core/ui/proteccion_formulario.dart';
import '../../core/ui/seccion_contenido.dart';
import '../view_models/nueva_reserva_view_model.dart';
import 'nueva_reserva_screen.dart';
import 'resumen_precio_reserva.dart';

class RevisionReservaScreen extends StatelessWidget {
  const RevisionReservaScreen({super.key, this.viewModel, this.espacioId});
  final NuevaReservaViewModel? viewModel;
  final String? espacioId;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm == null) {
      return PaginaBase(
        titulo: 'Revisar reserva',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const EstadoVacio(
              icono: Icons.edit_calendar_outlined,
              titulo: 'No hay una solicitud para revisar',
              mensaje: 'Completa primero el formulario. No se ha guardado ninguna reserva.',
            ),
            if (espacioId != null)
              FilledButton(
                onPressed: () {
                  final router = GoRouter.maybeOf(context);
                  if (router != null) {
                    router.go(DestinosApp.reservar(espacioId!));
                    return;
                  }
                  Navigator.of(context).pushReplacement<void, void>(
                    MaterialPageRoute<void>(
                      settings: RouteSettings(
                        name: '/espacios/$espacioId/reservar',
                      ),
                      builder: (_) => NuevaReservaScreen(espacioId: espacioId),
                    ),
                  );
                },
                child: const Text('Ir al formulario'),
              ),
          ],
        ),
      );
    }
    return ListenableBuilder(
      listenable: vm,
      builder: (context, child) => !vm.sesionValida
          ? const PaginaBase(
              titulo: 'Revisar reserva',
              child: EstadoVacio(
                icono: Icons.lock_outline,
                titulo: 'La sesión ha cambiado',
                mensaje: 'Vuelve al formulario e inicia sesión para continuar con la reserva.',
              ),
            )
          : ProteccionFormulario(
              tieneCambios: () => vm.tieneCambios,
              protegerAtras: false,
              child: PaginaBase(
                titulo: 'Revisar reserva',
                subtitulo: 'Comprueba tu solicitud antes de guardarla.',
                anchoMaximo: AppEspaciado.anchoFormulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SeccionContenido(
                      titulo: vm.espacio.nombre,
                      icono: Icons.fact_check_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DatoEtiqueta(
                            etiqueta: 'Actividad',
                            valor: vm.actividad,
                          ),
                          DatoEtiqueta(
                            etiqueta: 'Fecha',
                            valor: formatearFecha(vm.fechaSeleccionada),
                          ),
                          DatoEtiqueta(
                            etiqueta: 'Hora de inicio',
                            valor: vm.inicio == null
                                ? 'Sin seleccionar'
                                : formatearHora(vm.inicio!),
                          ),
                          DatoEtiqueta(
                            etiqueta: 'Hora de fin',
                            valor: vm.fin == null
                                ? 'Sin seleccionar'
                                : formatearHora(vm.fin!),
                          ),
                          DatoEtiqueta(
                            etiqueta: 'Asistentes',
                            valor: vm.asistentes,
                          ),
                          DatoEtiqueta(
                            etiqueta: 'Extras',
                            valor: vm.extrasSeleccionados.isEmpty
                                ? 'Ninguno'
                                : vm.extrasSeleccionados
                                      .map((extra) => extra.nombre)
                                      .join(', '),
                          ),
                          if (vm.espacio.contacto != null) ...[
                            DatoEtiqueta(
                              etiqueta: 'Contacto',
                              valor: vm.espacio.contacto!.nombre,
                            ),
                            DatoEtiqueta(
                              etiqueta: 'Teléfono',
                              valor: vm.espacio.contacto!.telefono,
                            ),
                            DatoEtiqueta(
                              etiqueta: 'Correo de contacto',
                              valor: vm.espacio.contacto!.correo,
                            ),
                          ] else
                            const Text('Contacto no disponible.'),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppEspaciado.md),
                    ResumenPrecioReserva(presupuesto: vm.presupuesto),
                    const SizedBox(height: AppEspaciado.md),
                    for (final mensaje in vm.errores.values.toSet())
                      Text(
                        mensaje,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    if (vm.error != null)
                      Text(
                        vm.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    FilledButton(
                      onPressed: vm.confirmando || vm.confirmada != null
                          ? null
                          : () async {
                              final reserva = vm.confirmar();
                              if (reserva == null) return;
                              final router = GoRouter.maybeOf(context);
                              if (router != null) {
                                // La rama de Espacios conserva el detalle, sin
                                // el formulario que ya se ha confirmado.
                                final detalle = DestinosApp.detalleEspacio(
                                  vm.espacio.id,
                                );
                                router.go(detalle);
                                await WidgetsBinding.instance.endOfFrame;
                                router.go(
                                  DestinosApp.detalleReserva(reserva.id),
                                );
                                return;
                              }
                              Navigator.of(context).pushAndRemoveUntil<void>(
                                MaterialPageRoute<void>(
                                  settings: RouteSettings(
                                    name: '/reservas/${reserva.id}',
                                  ),
                                  builder: (_) => ConfirmacionReservaScreen(
                                    reservaId: reserva.id,
                                    fechaActual: vm.fechaActual,
                                  ),
                                ),
                                (_) => false,
                              );
                            },
                      child: Text(
                        vm.confirmando ? 'Guardando…' : 'Confirmar reserva',
                      ),
                    ),
                    const SizedBox(height: AppEspaciado.sm),
                    OutlinedButton(
                      onPressed: vm.confirmando
                          ? null
                          : () {
                              final router = GoRouter.maybeOf(context);
                              if (router != null && router.canPop()) {
                                router.pop();
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                      child: const Text('Volver a editar'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
