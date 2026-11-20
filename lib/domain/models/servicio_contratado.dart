import 'servicio_extra.dart';

/// Instantánea del precio y la cantidad contratados.
class ServicioContratado {
  const ServicioContratado({
    required this.nombre,
    required this.icono,
    required this.precioUnitarioCentimos,
    this.cantidad = 1,
  }) : assert(precioUnitarioCentimos >= 0),
       assert(cantidad > 0);
  factory ServicioContratado.desdeExtra(
    ServicioExtra extra, {
    int cantidad = 1,
  }) => ServicioContratado(
    nombre: extra.nombre,
    icono: extra.icono,
    precioUnitarioCentimos: extra.precioCentimos ?? 0,
    cantidad: cantidad,
  );
  final String nombre;
  final String icono;
  final int precioUnitarioCentimos;
  final int cantidad;
  int get totalCentimos => precioUnitarioCentimos * cantidad;
}
