import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/data/services/datos_demo.dart';
import 'package:proyecto/domain/models/servicio_extra.dart';
import 'package:proyecto/domain/validaciones/reglas_reserva.dart';

void main() {
  final espacio = DatosDemo.espacios.first;
  final ahora = DateTime(2026, 11, 13, 8);
  Map<String, String> validar({
    String actividad = 'Pádel',
    DateTime? inicio,
    DateTime? fin,
    String asistentes = '1',
    List<ServicioExtra> extras = const [],
  }) => ReglasReserva.validar(
    espacio: espacio,
    actividad: actividad,
    inicio: inicio ?? DateTime(2026, 11, 13, 14),
    fin: fin ?? DateTime(2026, 11, 13, 15),
    asistentes: asistentes,
    extras: extras,
    ahora: ahora,
  );

  test('Acepta una o varias horas y asistentes entre uno y el aforo', () {
    expect(validar(), isEmpty);
    expect(validar(fin: DateTime(2026, 11, 13, 17), asistentes: '4'), isEmpty);
  });

  test('Rechaza inicio presente o pasado, y horas con fracciones', () {
    expect(validar(inicio: ahora), contains('inicio'));
    expect(
      validar(inicio: ahora.subtract(const Duration(hours: 1))),
      contains('inicio'),
    );
    for (final inicio in [
      DateTime(2026, 11, 13, 14, 30),
      DateTime(2026, 11, 13, 14, 0, 1),
      DateTime(2026, 11, 13, 14, 0, 0, 1),
      DateTime(2026, 11, 13, 14, 0, 0, 0, 1),
    ]) {
      expect(validar(inicio: inicio), contains('inicio'));
      expect(validar(fin: inicio), contains('fin'));
    }
  });

  test('Inicio y fin son del mismo día y duran al menos una hora', () {
    expect(validar(fin: DateTime(2026, 11, 14, 15)), contains('fecha'));
    expect(validar(fin: DateTime(2026, 11, 13, 14)), contains('fin'));
    expect(validar(fin: DateTime(2026, 11, 13, 13)), contains('fin'));
    expect(validar(fin: DateTime(2026, 11, 13, 14, 30)), contains('fin'));
  });

  test('Expone errores para campos ausentes sin construir un presupuesto', () {
    final errores = ReglasReserva.validar(
      espacio: espacio,
      actividad: '',
      inicio: null,
      fin: null,
      asistentes: '',
      extras: const [],
      ahora: ahora,
    );
    expect(
      errores.keys,
      containsAll(['actividad', 'fecha', 'inicio', 'fin', 'asistentes']),
    );
  });

  test('No admite asistentes fraccionarios, vacíos, cero o fuera de aforo', () {
    for (final asistentes in ['', ' ', '0', '-1', '1.5', '2,0', '5', 'hola']) {
      expect(validar(asistentes: asistentes), contains('asistentes'));
    }
    expect(validar(asistentes: ' 2 '), isEmpty);
    expect(validar(actividad: 'Fútbol'), contains('actividad'));
  });

  test(
    'Los extras son del espacio y no se duplican aunque sean otras copias',
    () {
      final extra = espacio.servicios.firstWhere(
        (e) => e.precioCentimos != null,
      );
      final copia = ServicioExtra(
        nombre: extra.nombre,
        icono: 'x',
        precioCentimos: 1,
      );
      expect(validar(extras: [extra, copia]), contains('extras'));
      expect(validar(extras: [espacio.servicios.first]), contains('extras'));
      expect(
        validar(
          extras: const [
            ServicioExtra(nombre: 'No existe', icono: 'x', precioCentimos: 10),
          ],
        ),
        contains('extras'),
      );
      expect(validar(extras: [copia]), isEmpty);
      expect(
        ReglasReserva.extrasCanonicos(espacio, [copia]).single.precioCentimos,
        extra.precioCentimos,
      );
    },
  );
}
