import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/aplicacion_scope.dart';
import '../../core/destinos_app.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/pagina_base.dart';
import '../../core/ui/navegacion_principal.dart';
import '../../core/ui/espacio_tarjeta.dart';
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
        subtitulo: (nombreUsuario ?? vm.nombreUsuario).isEmpty
            ? 'Encuentra tu pista y prepara tu próxima partida.'
            : 'Hola, ${nombreUsuario ?? vm.nombreUsuario}.',
        seccionActual: SeccionPrincipal.espacios,
        child:
            contenido ??
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                              onTap: () {
                                final router = GoRouter.maybeOf(context);
                                if (router != null) {
                                  router.push(
                                    DestinosApp.detalleEspacio(espacio.id),
                                    extra: vm.turno,
                                  );
                                } else {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => EspacioDetalleScreen(
                                        espacio: espacio,
                                        turnoInicial: vm.turno,
                                      ),
                                    ),
                                  );
                                }
                              },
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
