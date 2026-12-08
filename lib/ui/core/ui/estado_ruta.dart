import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../destinos_app.dart';

class PaginaNoEncontrada extends StatelessWidget {
  const PaginaNoEncontrada({super.key, required this.ubicacion});

  final String ubicacion;

  @override
  Widget build(BuildContext context) => _EstadoRuta(
    icono: Icons.route_outlined,
    titulo: 'Página no encontrada',
    mensaje: 'La dirección $ubicacion no existe en Bola Va.',
    textoBoton: 'Volver a Espacios',
    destino: DestinosApp.espacios,
  );
}

class EspacioNoEncontrado extends StatelessWidget {
  const EspacioNoEncontrado({super.key});

  @override
  Widget build(BuildContext context) => _EstadoRuta(
    icono: Icons.sports_tennis_outlined,
    titulo: 'Espacio no encontrado',
    mensaje: 'No existe una pista con ese identificador.',
    textoBoton: 'Volver a Espacios',
    destino: DestinosApp.espacios,
  );
}

class ReservaNoDisponible extends StatelessWidget {
  const ReservaNoDisponible({super.key});

  @override
  Widget build(BuildContext context) => _EstadoRuta(
    icono: Icons.event_busy_outlined,
    titulo: 'Reserva no disponible',
    mensaje: 'No se puede mostrar esta reserva.',
    textoBoton: 'Ver mis reservas',
    destino: DestinosApp.reservas,
  );
}

class RevisionSinBorrador extends StatelessWidget {
  const RevisionSinBorrador({super.key, required this.idEspacio});

  final String idEspacio;

  @override
  Widget build(BuildContext context) => _EstadoRuta(
    icono: Icons.receipt_long_outlined,
    titulo: 'No hay una reserva para revisar',
    mensaje: 'Primero completa el formulario de este espacio.',
    textoBoton: 'Volver al formulario',
    destino: DestinosApp.reservar(idEspacio),
  );
}

class _EstadoRuta extends StatelessWidget {
  const _EstadoRuta({
    required this.icono,
    required this.titulo,
    required this.mensaje,
    required this.textoBoton,
    required this.destino,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;
  final String textoBoton;
  final String destino;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Bola Va')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icono, size: 64, color: colores.primary),
                  const SizedBox(height: 20),
                  Text(
                    titulo,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(mensaje, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => context.go(destino),
                    child: Text(textoBoton),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
