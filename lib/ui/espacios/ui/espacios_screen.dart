import 'package:flutter/material.dart';

import '../../core/aplicacion_scope.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/pagina_base.dart';
import '../../core/ui/navegacion_principal.dart';
import '../../core/ui/espacio_tarjeta.dart';
import '../../core/ui/selector_disponibilidad.dart';
import 'espacio_detalle_screen.dart';

class EspaciosScreen extends StatelessWidget {
  const EspaciosScreen({super.key, this.contenido, this.nombreUsuario});
  final Widget? contenido;
  final String? nombreUsuario;
  @override
  Widget build(BuildContext context) {
    final vm = AplicacionScope.of(context).espacios;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, child) => PaginaBase(
        titulo: 'Pistas de pádel',
        subtitulo: 'Hola, ${nombreUsuario ?? vm.nombreUsuario}.',
        seccionActual: SeccionPrincipal.espacios,
        child:
            contenido ??
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Elige día y hora',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppEspaciado.sm),
                SelectorDisponibilidad(
                  dias: vm.semana,
                  fecha: vm.fechaSeleccionada,
                  turnos: vm.turnos,
                  turno: vm.turno,
                  onDia: vm.seleccionarDia,
                  onTurno: vm.seleccionarTurno,
                  mostrarEstado: false,
                ),
                const SizedBox(height: AppEspaciado.lg),
                Text(
                  '${vm.espacios.where(vm.estaLibre).length} de ${vm.espacios.length} pistas libres para este turno',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppEspaciado.md),
                LayoutBuilder(
                  builder: (context, limites) {
                    final columnas = limites.maxWidth >= 700 ? 2 : 1;
                    final ancho =
                        (limites.maxWidth - AppEspaciado.md * (columnas - 1)) /
                        columnas;
                    return Wrap(
                      spacing: AppEspaciado.md,
                      runSpacing: AppEspaciado.md,
                      children: [
                        for (final espacio in vm.espacios)
                          SizedBox(
                            key: ValueKey('espacio-card-${espacio.id}'),
                            width: ancho,
                            child: EspacioTarjeta(
                              espacio: espacio,
                              disponible: vm.estaLibre(espacio),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => EspacioDetalleScreen(
                                    espacio: espacio,
                                    turnoInicial: vm.turno,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
      ),
    );
  }
}
