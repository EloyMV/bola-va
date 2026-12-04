import 'package:flutter/material.dart';

import '../../core/theme/app_colores.dart';
import '../../core/theme/app_espaciado.dart';
import '../../core/ui/entrada_animada.dart';
import '../../core/ui/motivo_padel.dart';

/// El icono y el nombre mantienen la identidad en las dos composiciones.
class MarcaAcceso extends StatelessWidget {
  const MarcaAcceso({
    super.key,
    required this.nombre,
    this.sobreOscuro = false,
  });

  final String nombre;
  final bool sobreOscuro;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: sobreOscuro
                ? Colors.white.withValues(alpha: 0.12)
                : AppColores.accesoSuave,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: sobreOscuro
                  ? Colors.white.withValues(alpha: 0.18)
                  : Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.asset(
              'assets/images/bola_va_icono.png',
              width: 40,
              height: 40,
              cacheWidth: 120,
              excludeFromSemantics: true,
            ),
          ),
        ),
        const SizedBox(width: AppEspaciado.sm),
        Expanded(
          child: Text(
            nombre,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: sobreOscuro
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
            ),
          ),
        ),
      ],
    );
  }
}

/// Cabecera compacta: conserva la pista y la identidad también en el móvil.
class CabeceraMovilAcceso extends StatelessWidget {
  const CabeceraMovilAcceso({super.key, required this.nombre});

  final String nombre;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColores.accesoTinta, AppColores.primario],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -44,
            bottom: -34,
            width: 220,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: 0.35,
                  child: MotivoPistaPadel(mostrarPelota: false),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppEspaciado.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MarcaAcceso(nombre: nombre, sobreOscuro: true),
                const SizedBox(height: AppEspaciado.lg),
                Text(
                  'Tu próxima partida,\na un toque.',
                  style: texto.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: AppEspaciado.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppEspaciado.sm,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColores.acento,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    'MENOS ORGANIZAR. MÁS JUGAR.',
                    style: texto.labelSmall?.copyWith(
                      color: AppColores.accesoTinta,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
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

/// Panel editorial de escritorio. Las líneas de pista se dibujan con widgets.
class PanelMarcaAcceso extends StatelessWidget {
  const PanelMarcaAcceso({super.key, required this.nombre});

  final String nombre;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0, 0.68, 1],
          colors: [
            AppColores.accesoTinta,
            Color(0xFF125643),
            Color(0xFF185B72),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -110,
            top: 135,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.06),
                  width: 36,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppEspaciado.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MarcaAcceso(nombre: nombre, sobreOscuro: true),
                const SizedBox(height: AppEspaciado.xxl),
                EntradaAnimada(
                  orden: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RESERVA. JUEGA. REPITE.',
                        style: texto.labelSmall?.copyWith(
                          color: AppColores.acento,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                        ),
                      ),
                      const SizedBox(height: AppEspaciado.md),
                      Text(
                        'El plan está\nen la pista.',
                        style: texto.displaySmall?.copyWith(
                          color: Colors.white,
                          fontSize: 52,
                          height: 1.02,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1.8,
                        ),
                      ),
                      const SizedBox(height: AppEspaciado.md),
                      Text(
                        'Encuentra tu pista, elige tu momento\ny que empiece el partido.',
                        style: texto.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppEspaciado.xl),
                Expanded(
                  child: Center(
                    child: EntradaAnimada(
                      orden: 2,
                      child: Transform.rotate(
                        angle: -0.12,
                        child: const IgnorePointer(
                          child: ExcludeSemantics(child: MotivoPistaPadel()),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppEspaciado.lg),
                Container(
                  padding: const EdgeInsets.only(top: AppEspaciado.lg),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.sports_tennis_rounded,
                        color: AppColores.acento,
                        size: 22,
                      ),
                      const SizedBox(width: AppEspaciado.sm),
                      Expanded(
                        child: Text(
                          'Tu club. Tu gente. Tu próxima partida.',
                          style: texto.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                    ],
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
