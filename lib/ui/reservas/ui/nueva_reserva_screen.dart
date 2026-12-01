import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../core/aplicacion_scope.dart';
import '../../core/destinos_app.dart';
import '../../core/formatters/formatos.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/theme/app_preferencias.dart';
import '../../core/ui/dato_etiqueta.dart';
import '../../core/ui/estado_vacio.dart';
import '../../core/ui/pagina_base.dart';
import '../../core/ui/proteccion_formulario.dart';
import '../../core/ui/seccion_contenido.dart';
import '../../espacios/ui/espacio_detalle_screen.dart';
import '../view_models/nueva_reserva_view_model.dart';
import 'resumen_precio_reserva.dart';
import 'revision_reserva_screen.dart';
export 'confirmacion_reserva_screen.dart';

class NuevaReservaScreen extends StatefulWidget {
  const NuevaReservaScreen({
    super.key,
    this.espacioId,
    this.espacio,
    this.contenido,
    this.fechaActual,
    this.turnoInicial,
  });
  final String? espacioId;
  final Espacio? espacio;
  final Widget? contenido;
  final DateTime? fechaActual;
  final FranjaDisponibilidad? turnoInicial;

  @override
  State<NuevaReservaScreen> createState() => _NuevaReservaState();
}

class _NuevaReservaState extends State<NuevaReservaScreen> {
  var _formulario = GlobalKey<FormState>();
  final _asistentes = TextEditingController();
  final _fecha = TextEditingController();
  NuevaReservaViewModel? vm;
  bool _inicializado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inicializado) return;
    _inicializado = true;
    final id = widget.espacioId ?? widget.espacio?.id;
    if (id != null) {
      vm = AplicacionScope.of(context).crearNuevaReservaPorId(
        id,
        fechaActual: widget.fechaActual,
        turnoInicial: widget.turnoInicial,
        horarioFavorito: AppPreferencias.horarioFavorito.value,
      );
      _sincronizar();
    }
  }

  void _sincronizar() {
    if (vm == null) return;
    _asistentes.text = vm!.asistentes;
    _fecha.text = formatearFechaCorta(vm!.fechaSeleccionada);
  }

  @override
  void dispose() {
    _asistentes.dispose();
    _fecha.dispose();
    vm?.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final borrador = vm!;
    final hoy = DateUtils.dateOnly(borrador.ahora);
    final limite = DateTime(hoy.year + 1, hoy.month, hoy.day);
    final seleccion = borrador.fechaSeleccionada;
    final fecha = await showDatePicker(
      context: context,
      initialDate: seleccion.isBefore(hoy) || seleccion.isAfter(limite)
          ? hoy
          : seleccion,
      firstDate: hoy,
      lastDate: limite,
      helpText: 'Fecha de la reserva',
    );
    if (fecha != null && mounted) {
      borrador.seleccionarDia(fecha);
      _fecha.text = formatearFechaCorta(fecha);
      _formulario.currentState?.validate();
    }
  }

  Future<void> _limpiar() async {
    if (vm!.tieneCambios && !await confirmarLimpieza(context)) return;
    if (!mounted) return;
    vm!.limpiar();
    _sincronizar();
    setState(() => _formulario = GlobalKey<FormState>());
  }

  Future<void> _volver() async {
    if (!await confirmarSalidaFormulario(
          context,
          tieneCambios: vm!.tieneCambios,
        ) ||
        !mounted) {
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        _abrirDetalle();
      }
      return;
    }
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      _abrirDetalle();
    }
  }

  void _abrirDetalle() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(DestinosApp.detalleEspacio(vm!.espacio.id));
      return;
    }
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/espacios/${vm!.espacio.id}'),
        builder: (_) => EspacioDetalleScreen(espacio: vm!.espacio),
      ),
    );
  }

  void _continuar() {
    final correcto = vm!.continuar();
    _formulario.currentState?.validate();
    if (!correcto) return;
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push(DestinosApp.revisionReserva(vm!.espacio.id), extra: vm!);
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: RouteSettings(
          name: '/espacios/${vm!.espacio.id}/reservar/revision',
        ),
        builder: (_) => RevisionReservaScreen(viewModel: vm!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final borrador = vm;
    if (borrador == null) {
      return PaginaBase(
        titulo: 'Nueva reserva',
        child:
            widget.contenido ??
            const EstadoVacio(
              icono: Icons.event,
              titulo: 'No se puede abrir la reserva',
              mensaje: 'Selecciona una pista disponible e inicia sesión para reservar.',
            ),
      );
    }
    return ListenableBuilder(
      listenable: borrador,
      builder: (context, child) => ProteccionFormulario(
        tieneCambios: () => borrador.tieneCambios,
        alVolverSinRuta: _abrirDetalle,
        child: PaginaBase(
          titulo: 'Nueva reserva',
          subtitulo: borrador.espacio.nombre,
          anchoMaximo: AppEspaciado.anchoFormulario,
          child:
              widget.contenido ??
              Form(
                key: _formulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SeccionContenido(
                      titulo: 'Tu pista',
                      icono: Icons.sports_tennis_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DatoEtiqueta(
                            etiqueta: 'Nombre',
                            valor: borrador.espacio.nombre,
                          ),
                          DatoEtiqueta(
                            etiqueta: 'Aforo',
                            valor: '${borrador.espacio.capacidad} personas',
                          ),
                          DatoEtiqueta(
                            etiqueta: 'Tarifa por hora',
                            valor:
                                '${formatearPrecio(borrador.espacio.tarifaHoraCentimos)} €',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppEspaciado.md),
                    SeccionContenido(
                      titulo: 'Datos de la reserva',
                      icono: Icons.event_available_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButtonFormField<String>(
                            key: const Key('actividad'),
                            initialValue:
                                borrador.espacio.actividades.contains(
                                  borrador.actividad,
                                )
                                ? borrador.actividad
                                : null,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Actividad',
                            ),
                            items: [
                              for (final actividad
                                  in borrador.espacio.actividades)
                                DropdownMenuItem(
                                  value: actividad,
                                  child: Text(actividad),
                                ),
                            ],
                            onChanged: (valor) {
                              if (valor != null) {
                                borrador.seleccionarActividad(valor);
                              }
                            },
                            validator: (_) => borrador.errores['actividad'],
                          ),
                          const SizedBox(height: AppEspaciado.md),
                          TextFormField(
                            key: const Key('fecha-reserva'),
                            controller: _fecha,
                            readOnly: true,
                            decoration: const InputDecoration(
                              labelText: 'Fecha',
                              suffixIcon: Icon(Icons.calendar_month_outlined),
                            ),
                            onTap: _elegirFecha,
                            validator: (_) => borrador.errores['fecha'],
                          ),
                          const SizedBox(height: AppEspaciado.md),
                          _selectorHora(
                            'Hora de inicio',
                            borrador.horaInicio,
                            borrador.seleccionarInicio,
                            'inicio',
                          ),
                          const SizedBox(height: AppEspaciado.md),
                          _selectorHora(
                            'Hora de fin',
                            borrador.horaFin,
                            borrador.seleccionarFin,
                            'fin',
                          ),
                          if (borrador.errores['horario'] != null)
                            _error(borrador.errores['horario']!),
                          const SizedBox(height: AppEspaciado.md),
                          TextFormField(
                            key: const Key('asistentes'),
                            controller: _asistentes,
                            decoration: InputDecoration(
                              labelText: 'Número de asistentes',
                              helperText:
                                  'Entre 1 y ${borrador.espacio.capacidad} personas',
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: borrador.cambiarAsistentesTexto,
                            validator: (_) => borrador.errores['asistentes'],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppEspaciado.md),
                    SeccionContenido(
                      titulo: 'Servicios extra',
                      icono: Icons.add_circle_outline,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (borrador.extrasDisponibles.isEmpty)
                            const Text('Esta pista no ofrece servicios extra.'),
                          for (final extra in borrador.extrasDisponibles)
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(extra.nombre),
                              subtitle: Text(
                                '${formatearPrecio(extra.precioCentimos!)} € por reserva',
                              ),
                              value: borrador.extraSeleccionado(extra),
                              onChanged: (valor) =>
                                  borrador.cambiarExtra(extra, valor ?? false),
                            ),
                          if (borrador.errores['extras'] != null)
                            _error(borrador.errores['extras']!),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppEspaciado.md),
                    ResumenPrecioReserva(
                      presupuesto: borrador.presupuesto,
                      provisional: true,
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
                    if (borrador.error != null) _error(borrador.error!),
                    FilledButton(
                      onPressed: _continuar,
                      child: const Text('Continuar'),
                    ),
                    const SizedBox(height: AppEspaciado.sm),
                    OutlinedButton(
                      onPressed: _limpiar,
                      child: const Text('Limpiar'),
                    ),
                    TextButton(
                      onPressed: _volver,
                      child: const Text('Volver al detalle'),
                    ),
                  ],
                ),
              ),
        ),
      ),
    );
  }

  Widget _selectorHora(
    String etiqueta,
    int? hora,
    ValueChanged<int?> onChanged,
    String campo,
  ) => DropdownButtonFormField<int>(
    key: ValueKey('hora-$campo-$hora'),
    initialValue: hora,
    isExpanded: true,
    decoration: InputDecoration(labelText: etiqueta),
    items: [
      for (var hora = 0; hora < 24; hora++)
        DropdownMenuItem(
          value: hora,
          child: Text('${hora.toString().padLeft(2, '0')}:00'),
        ),
    ],
    onChanged: onChanged,
    validator: (_) => vm!.errores[campo],
  );

  Widget _error(String mensaje) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppEspaciado.sm),
    child: Text(
      mensaje,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}
