import 'package:flutter/material.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../core/aplicacion_scope.dart';
import '../../core/formatters/formatos.dart';
import '../../core/theme/app_colores.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/pagina_base.dart';
import '../../core/ui/seccion_contenido.dart';
import '../../core/ui/estado_vacio.dart';
import '../../core/ui/estado_ruta.dart';
import '../../core/ui/selector_disponibilidad.dart';
import '../../core/ui/dato_etiqueta.dart';
import '../../core/ui/navegacion_principal.dart';
import '../view_models/detalle_espacio_view_model.dart';
import 'galeria_espacio.dart';
import 'opciones_espacio.dart';
import 'opiniones_espacio.dart';
import 'resumen_espacio.dart';

class EspacioDetalleScreen extends StatefulWidget {
  const EspacioDetalleScreen({
    super.key,
    this.espacioId,
    this.espacio,
    this.contenido,
    this.turnoInicial,
  });
  final String? espacioId;
  final Espacio? espacio;
  final Widget? contenido;
  final FranjaDisponibilidad? turnoInicial;
  @override
  State<EspacioDetalleScreen> createState() => _DetalleState();
}

class _DetalleState extends State<EspacioDetalleScreen> {
  DetalleEspacioViewModel? vm;
  String? get _espacioId => widget.espacioId ?? widget.espacio?.id;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = _espacioId;
    if (id != null) {
      vm ??= AplicacionScope.of(context)
          .crearDetalle(id, turnoInicial: widget.turnoInicial);
    }
  }

  @override
  void didUpdateWidget(covariant EspacioDetalleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.espacioId ?? oldWidget.espacio?.id) != _espacioId) {
      vm?.dispose();
      final id = _espacioId;
      vm = id == null
          ? null
          : AplicacionScope.of(context)
                .crearDetalle(id, turnoInicial: widget.turnoInicial);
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
        titulo: 'Detalle del espacio',
        child:
            widget.contenido ??
            const EstadoVacio(
              icono: Icons.info_outline,
              titulo: 'Información del espacio',
              mensaje: 'Selecciona una pista en Explorar.',
            ),
      );
    }
    return ListenableBuilder(
      listenable: vm!,
      builder: (context, child) => _detalle(context),
    );
  }

  Widget _detalle(BuildContext context) {
    final espacio = vm!.espacio;
    if (espacio == null) return const EspacioNoEncontrado();
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final colorSeleccionado = oscuro ? AppColores.acento : AppColores.primario;
    return DefaultTabController(
      length: 3,
      child: PaginaBase(
        titulo: espacio.nombre,
        seccionActual: SeccionPrincipal.espacios,
        mostrarAtras: true,
        desplazar: false,
        pestanas: TabBar(
          isScrollable: true,
          labelColor: colorSeleccionado,
          unselectedLabelColor: Theme.of(context).appBarTheme.foregroundColor,
          indicatorColor: colorSeleccionado,
          dividerColor: Colors.transparent,
          tabs: const [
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
                      LayoutBuilder(
                        builder: (context, constraints) => GaleriaEspacio(
                          espacio: espacio,
                          altura: (constraints.maxWidth * 0.62).clamp(
                            180.0,
                            360.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppEspaciado.sm),
                      ResumenEspacio(espacio: espacio),
                      const SizedBox(height: AppEspaciado.md),
                      if (espacio.actividades.isNotEmpty ||
                          espacio.servicios.isNotEmpty) ...[
                        OpcionesEspacio(espacio: espacio),
                        const SizedBox(height: AppEspaciado.md),
                      ],
                      if (vm!.semana.isNotEmpty)
                        SeccionContenido(
                          titulo: 'Disponibilidad · próximos 7 días',
                          icono: Icons.calendar_month_outlined,
                          child: SelectorDisponibilidad(
                            dias: vm!.semana,
                            fecha: vm!.fechaSeleccionada,
                            turnos: vm!.turnos,
                            turno: vm!.turnos.isEmpty ? null : vm!.turno,
                            onDia: vm!.seleccionarDia,
                            onTurno: vm!.seleccionarTurno,
                          ),
                        ),
                      const SizedBox(height: AppEspaciado.md),
                      if (vm!.turnos.isNotEmpty)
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
                                vm!.turno.libre ? 'Turno disponible' : 'Este turno está ocupado. Selecciona otro horario.',
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: AppEspaciado.md),
                      if (vm!.turnos.isEmpty)
                        const EstadoVacio(
                          icono: Icons.event_busy_outlined,
                          titulo: 'Sin horarios disponibles',
                          mensaje: 'No hay horarios para esta fecha.',
                        ),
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
                        child: Text(espacio.descripcion),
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
    onPressed: vm!.turnos.isNotEmpty && vm!.turno.libre
        ? () => abrirReserva(context, espacio.id, turnoInicial: vm!.turno)
        : null,
    icon: const Icon(Icons.event_available_outlined),
    label: const Text('Reservar'),
  );
}
