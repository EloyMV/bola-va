import 'package:flutter/material.dart';

import '../../../domain/models/espacio.dart';
import '../../core/aplicacion_scope.dart';
import '../../core/theme/app_bordes.dart';
import '../../core/theme/app_colores.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/espacio_tarjeta.dart';
import '../../core/ui/estado_vacio.dart';
import '../../core/ui/motivo_padel.dart';
import '../../core/ui/navegacion_principal.dart';
import '../../core/ui/pagina_base.dart';

/// Portada del catálogo: utiliza las pistas y actividades del ViewModel actual.
class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key, this.contenido});

  final Widget? contenido;

  @override
  Widget build(BuildContext context) {
    final vm = AplicacionScope.of(context).espacios;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, child) {
        // Las actividades proceden de cada pista; no se crean categorías nuevas.
        final grupos = <String, List<Espacio>>{};
        for (final espacio in vm.espacios) {
          for (final actividad in espacio.actividades.toSet()) {
            (grupos[actividad] ??= []).add(espacio);
          }
        }
        final carruseles = grupos.entries
            .where((grupo) => grupo.value.length > 1)
            .toList();

        Widget carrusel(String titulo, List<Espacio> pistas) => _CarruselPistas(
          titulo: titulo,
          espacios: pistas,
          estaLibre: vm.estaLibre,
          onAbrir: (espacio) =>
              abrirDetalleEspacio(context, espacio, turnoInicial: vm.turno),
        );

        return PaginaBase(
          titulo: 'Inicio',
          seccionActual: SeccionPrincipal.inicio,
          child:
              contenido ??
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _BienvenidaInicio(nombreUsuario: vm.nombreUsuario),
                  const SizedBox(height: AppEspaciado.lg),
                  if (vm.espacios.isEmpty)
                    const EstadoVacio(
                      icono: Icons.sports_tennis,
                      titulo: 'No hay pistas disponibles',
                      mensaje: 'Las pistas aparecerán aquí cuando estén disponibles.',
                    )
                  else if (carruseles.isEmpty)
                    carrusel('Pistas', vm.espacios)
                  else
                    for (final grupo in carruseles) ...[
                      carrusel(grupo.key, grupo.value),
                      const SizedBox(height: AppEspaciado.lg),
                    ],
                ],
              ),
        );
      },
    );
  }
}

class _BienvenidaInicio extends StatelessWidget {
  const _BienvenidaInicio({required this.nombreUsuario});

  final String nombreUsuario;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppBordes.grande),
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColores.tintaClub, AppColores.primario],
                ),
              ),
            ),
          ),
          Positioned(
            top: -40,
            right: -80,
            width: 300,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: 0.14,
                  child: Transform.rotate(
                    angle: -0.22,
                    child: const MotivoPistaPadel(),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppEspaciado.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    nombreUsuario.isEmpty
                        ? 'Tu próxima partida empieza aquí.'
                        : 'Hola, $nombreUsuario.',
                    style: tema.textTheme.headlineMedium?.copyWith(
                      color: AppColores.sobrePrimario,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: AppEspaciado.sm),
                Text(
                  'Encuentra tu pista y prepara tu próxima partida.',
                  style: tema.textTheme.bodyLarge?.copyWith(
                    color: AppColores.sobrePrimario,
                  ),
                ),
                const SizedBox(height: AppEspaciado.lg),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    key: const Key('explorar-pistas'),
                    onPressed: () => explorarEspacios(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColores.acento,
                      foregroundColor: AppColores.tintaClub,
                    ),
                    icon: const Icon(Icons.explore_outlined),
                    label: const Text('Explorar pistas'),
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

class _CarruselPistas extends StatelessWidget {
  const _CarruselPistas({
    required this.titulo,
    required this.espacios,
    required this.estaLibre,
    required this.onAbrir,
  });

  final String titulo;
  final List<Espacio> espacios;
  final bool Function(Espacio) estaLibre;
  final ValueChanged<Espacio> onAbrir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppEspaciado.md,
          runSpacing: AppEspaciado.xxs,
          children: [
            Semantics(
              header: true,
              child: Text(titulo, style: tema.textTheme.titleLarge),
            ),
            Text(
              '${espacios.length} pistas',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppEspaciado.sm),
        LayoutBuilder(
          builder: (context, limites) {
            final anchoTarjeta = limites.maxWidth < 600
                ? (limites.maxWidth * 0.86).clamp(240.0, 360.0).toDouble()
                : 320.0;
            // La altura la decide el contenido, también con texto ampliado.
            return SingleChildScrollView(
              key: ValueKey('carrusel-$titulo'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(bottom: AppEspaciado.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var indice = 0; indice < espacios.length; indice++) ...[
                    if (indice > 0) const SizedBox(width: AppEspaciado.sm),
                    SizedBox(
                      key: ValueKey('inicio-$titulo-${espacios[indice].id}'),
                      width: anchoTarjeta,
                      child: EspacioTarjeta(
                        espacio: espacios[indice],
                        disponible: estaLibre(espacios[indice]),
                        compacta: true,
                        onTap: () => onAbrir(espacios[indice]),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
