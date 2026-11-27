import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../core/aplicacion_scope.dart';
import '../../core/destinos_app.dart';
import '../../core/formatters/formatos.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/pagina_base.dart';
import '../../core/ui/seccion_contenido.dart';
import '../../core/ui/estado_vacio.dart';
import '../../core/ui/selector_disponibilidad.dart';
import '../../core/ui/dato_etiqueta.dart';
import '../../core/ui/navegacion_principal.dart';
import '../../reservas/ui/nueva_reserva_screen.dart';
import '../view_models/detalle_espacio_view_model.dart';
import 'galeria_espacio.dart';
import 'opiniones_espacio.dart';

class EspacioDetalleScreen extends StatefulWidget {
  const EspacioDetalleScreen({
    super.key,
    this.espacio,
    this.contenido,
    this.turnoInicial,
  });
  final Espacio? espacio;
  final Widget? contenido;
  final FranjaDisponibilidad? turnoInicial;
  @override
  State<EspacioDetalleScreen> createState() => _DetalleState();
}

class _DetalleState extends State<EspacioDetalleScreen> {
  DetalleEspacioViewModel? vm;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.espacio != null) {
      vm ??= AplicacionScope.of(context)
          .crearDetalle(widget.espacio!, turnoInicial: widget.turnoInicial);
    }
  }

  @override
  void dispose() {
    vm?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final espacio = widget.espacio;
    if (espacio == null) {
      return PaginaBase(
        titulo: 'Detalle del espacio',
        child:
            widget.contenido ??
            const EstadoVacio(
              icono: Icons.info_outline,
              titulo: 'Información del espacio',
              mensaje: 'Selecciona una pista en Inicio.',
            ),
      );
    }
    return DefaultTabController(
      length: 3,
      child: ListenableBuilder(
        listenable: vm!,
        builder: (context, child) => PaginaBase(
          titulo: espacio.nombre,
          seccionActual: SeccionPrincipal.espacios,
          mostrarAtras: true,
          desplazar: false,
          pestanas: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Reserva'),
              Tab(text: 'Información'),
              Tab(text: 'Opiniones'),
            ],
          ),
          child:
              widget.contenido ??
              TabBarView(
                children: [
                  _panel(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Disponibilidad · próximos 7 días',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppEspaciado.sm),
                        SelectorDisponibilidad(
                          dias: vm!.semana,
                          fecha: vm!.fechaSeleccionada,
                          turnos: vm!.turnos,
                          turno: vm!.turno,
                          onDia: vm!.seleccionarDia,
                          onTurno: vm!.seleccionarTurno,
                        ),
                        const SizedBox(height: AppEspaciado.md),
                        GaleriaEspacio(espacio: espacio, altura: 180),
                        const SizedBox(height: AppEspaciado.md),
                        SeccionContenido(
                          titulo: 'Tu próximo partido',
                          icono: Icons.sports_tennis,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${formatearFechaCorta(vm!.turno.inicio)} · ${formatearHora(vm!.turno.inicio)}–${formatearHora(vm!.turno.fin)}',
                              ),
                              Text(
                                'Duración: ${formatearDuracion(vm!.turno.duracion)}',
                              ),
                              Text(
                                '${formatearPrecio(espacio.tarifaHoraCentimos)} €/hora',
                              ),
                              Text(
                                vm!.turno.libre ? 'Turno disponible' : 'Este turno está ocupado. Selecciona otro horario.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppEspaciado.md),
                        _reservar(espacio),
                      ],
                    ),
                  ),
                  _panel(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SeccionContenido(
                          titulo: 'Descripción',
                          icono: Icons.sports_tennis,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(espacio.descripcion),
                              const SizedBox(height: 12),
                              DatoEtiqueta(
                                etiqueta: 'Ubicación',
                                valor: espacio.ubicacion,
                              ),
                              DatoEtiqueta(
                                etiqueta: 'Aforo',
                                valor: '${espacio.capacidad} jugadores',
                              ),
                              DatoEtiqueta(
                                etiqueta: 'Actividades admitidas',
                                valor: espacio.actividades.join(' · '),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SeccionContenido(
                          titulo: 'Equipamiento y servicios',
                          icono: Icons.sports_outlined,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final servicio in espacio.servicios)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    '${servicio.nombre} · ${servicio.precioCentimos == null ? 'Incluido' : '${formatearPrecio(servicio.precioCentimos!)} € por reserva'}',
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SeccionContenido(
                          titulo: 'Condiciones y contacto',
                          icono: Icons.info_outline,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DatoEtiqueta(
                                etiqueta: 'Horario',
                                valor: espacio.horarioUso,
                              ),
                              DatoEtiqueta(
                                etiqueta: 'Condiciones de uso',
                                valor: espacio.condicionesUso,
                              ),
                              if (espacio.contacto != null) ...[
                                DatoEtiqueta(
                                  etiqueta: 'Responsable',
                                  valor: espacio.contacto!.nombre,
                                ),
                                DatoEtiqueta(
                                  etiqueta: 'Teléfono',
                                  valor: espacio.contacto!.telefono,
                                ),
                                DatoEtiqueta(
                                  etiqueta: 'Correo',
                                  valor: espacio.contacto!.correo,
                                ),
                              ],
                              if (espacio.sitioWeb != null)
                                DatoEtiqueta(
                                  etiqueta: 'Sitio web',
                                  valor: espacio.sitioWeb!,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _panel(OpinionesEspacio(espacio: espacio)),
                ],
              ),
        ),
      ),
    );
  }

  Widget _panel(Widget child) => SingleChildScrollView(
    padding: const EdgeInsets.all(AppEspaciado.md),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppEspaciado.anchoContenido,
        ),
        child: child,
      ),
    ),
  );
  Widget _reservar(Espacio espacio) => FilledButton.icon(
    onPressed: vm!.turno.libre
        ? () {
            final router = GoRouter.maybeOf(context);
            if (router != null) {
              router.push(DestinosApp.reservar(espacio.id), extra: vm!.turno);
            } else {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => NuevaReservaScreen(
                    espacio: espacio,
                    turnoInicial: vm!.turno,
                  ),
                ),
              );
            }
          }
        : null,
    icon: const Icon(Icons.event_available_outlined),
    label: const Text('Reservar'),
  );
}
