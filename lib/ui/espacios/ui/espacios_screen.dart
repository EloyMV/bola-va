import 'package:flutter/material.dart';

import '../../core/aplicacion_scope.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/estado_vacio.dart';
import '../../core/ui/pagina_base.dart';
import '../../core/ui/navegacion_principal.dart';
import '../../core/ui/espacio_tarjeta.dart';

class EspaciosScreen extends StatelessWidget {
  const EspaciosScreen({super.key, this.contenido});
  final Widget? contenido;
  @override
  Widget build(BuildContext context) {
    final vm = AplicacionScope.of(context).espacios;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, child) => PaginaBase(
        titulo: 'Explorar pistas',
        subtitulo: 'Compara las pistas y elige dónde jugar.',
        seccionActual: SeccionPrincipal.espacios,
        child:
            contenido ??
            (vm.espacios.isEmpty
                ? const EstadoVacio(
                    icono: Icons.sports_tennis,
                    titulo: 'No hay pistas disponibles',
                    mensaje:
                        'Las pistas aparecerán aquí cuando estén disponibles.',
                  )
                : LayoutBuilder(
                    builder: (context, limites) {
                      final columnas = limites.maxWidth >= 700 ? 2 : 1;
                      final ancho =
                          (limites.maxWidth -
                              AppEspaciado.md * (columnas - 1)) /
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
                                onTap: () => abrirDetalleEspacio(
                                  context,
                                  espacio,
                                  turnoInicial: vm.turno,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  )),
      ),
    );
  }
}
