class FranjaDisponibilidad {
  const FranjaDisponibilidad({
    required this.inicio,
    required this.fin,
    required this.libre,
  });

  final DateTime inicio;
  final DateTime fin;
  final bool libre;
  Duration get duracion => fin.difference(inicio);
}
