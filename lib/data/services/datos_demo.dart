import '../../domain/models/comentario.dart';
import '../../domain/models/contacto_local.dart';
import '../../domain/models/disponibilidad_dia.dart';
import '../../domain/models/espacio.dart';
import '../../domain/models/franja_disponibilidad.dart';
import '../../domain/models/reserva.dart';
import '../../domain/models/servicio_extra.dart';
import '../../domain/models/servicio_contratado.dart';
import '../../domain/models/usuario.dart';

abstract final class DatosDemo {
  static const contrasenaInicial = 'padel1234';
  static const contrasenaAdministrador = 'admin';

  // Usuarios iniciales del repositorio en memoria.
  static const usuario = Usuario(
    nombreUsuario: 'alex',
    nombre: 'Álex García',
    correo: 'alex.garcia@bolava.es',
    iniciales: 'AG',
  );

  static const usuarioAdministrador = Usuario(
    id: 'admin',
    nombreUsuario: 'admin',
    nombre: 'Administrador',
    correo: 'admin@bolava.es',
    iniciales: 'AD',
  );

  static const usuarios = [
    usuario,
    Usuario(
      id: 'marta',
      nombreUsuario: 'marta',
      nombre: 'Marta Soler',
      correo: 'marta.soler@bolava.es',
      iniciales: 'MS',
    ),
    usuarioAdministrador,
  ];

  static const contrasenasIniciales = {
    'alex': contrasenaInicial,
    'marta': contrasenaInicial,
    'admin': contrasenaAdministrador,
  };

  static final List<Comentario> _opinionesDemo = [
    Comentario(
      autor: 'Lucía M.',
      fecha: DateTime(2026, 10, 24),
      texto: 'La pista estaba muy cuidada y la iluminación fue perfecta.',
      puntuacion: 5,
    ),
    Comentario(
      autor: 'David R.',
      fecha: DateTime(2026, 10, 18),
      texto: 'Buena atención y un horario cómodo para jugar.',
      puntuacion: 4,
    ),
  ];

  static final List<Espacio> espacios = [
    Espacio(
      id: 'central',
      nombre: 'Pista Central',
      ubicacion: 'Club Bola Va · Zona centro',
      capacidad: 4,
      actividades: ['Pádel', 'Clases'],
      imagenUrl: 'assets/images/pistas/pista_1.jpg',
      imagenesUrl: [
        'assets/images/pistas/pista_1.jpg',
        'assets/images/pistas/pista_2.jpg',
        'assets/images/pistas/pista_3.jpg',
      ],
      descripcion:
          'Una pista panorámica con iluminación LED y espacio para disfrutar '
          'de partidos y clases durante todo el día.',
      servicios: [
        ServicioExtra(nombre: 'Iluminación LED', icono: 'luz'),
        ServicioExtra(nombre: 'Vestuarios y duchas', icono: 'ducha'),
        ServicioExtra(nombre: 'Aparcamiento gratuito', icono: 'parking'),
        ServicioExtra(
          nombre: 'Alquiler de raquetas',
          icono: 'raqueta',
          precioCentimos: 400,
        ),
        ServicioExtra(
          nombre: 'Cesta de bolas',
          icono: 'pelotas',
          precioCentimos: 300,
        ),
      ],
      tarifaHoraCentimos: 2400,
      contacto: ContactoLocal(
        nombre: 'Marta Soler',
        telefono: '600 111 222',
        correo: 'marta@bolava.example',
      ),
      condicionesUso:
          'Es obligatorio usar calzado deportivo. La reserva incluye '
          'iluminación; no está permitido fumar en la pista.',
      horarioUso: 'Lunes a domingo · 08:00–22:00',
      sitioWeb: 'www.bolava.example',
      opiniones: _opinionesDemo,
    ),
    Espacio(
      id: 'panoramica',
      nombre: 'Pista Panorámica',
      ubicacion: 'Club Bola Va · Terraza norte',
      capacidad: 4,
      actividades: ['Pádel', 'Torneos'],
      imagenUrl: 'assets/images/pistas/pista_2.jpg',
      imagenesUrl: [
        'assets/images/pistas/pista_2.jpg',
        'assets/images/pistas/pista_4.jpg',
        'assets/images/pistas/pista_5.jpg',
      ],
      descripcion:
          'Juega con vistas despejadas en esta pista de cristal preparada '
          'para partidos y torneos.',
      servicios: [
        ServicioExtra(nombre: 'Zona de descanso', icono: 'descanso'),
        ServicioExtra(
          nombre: 'Alquiler de raquetas',
          icono: 'raqueta',
          precioCentimos: 500,
        ),
        ServicioExtra(
          nombre: 'Cesta de bolas',
          icono: 'pelotas',
          precioCentimos: 300,
        ),
        ServicioExtra(nombre: 'Vestuarios', icono: 'vestuario'),
      ],
      tarifaHoraCentimos: 2800,
      contacto: ContactoLocal(
        nombre: 'Pau Ferrer',
        telefono: '600 222 333',
        correo: 'pau@bolava.example',
      ),
      condicionesUso:
          'Respeta el turno reservado y devuelve el material alquilado '
          'en recepción al terminar.',
      horarioUso:
          'Lunes a viernes · 09:00–22:00 · Fines de semana · 09:00–21:00',
      sitioWeb: null,
      opiniones: _opinionesDemo,
    ),
    Espacio(
      id: 'indoor',
      nombre: 'Pista Indoor',
      ubicacion: 'Club Bola Va · Pabellón cubierto',
      capacidad: 4,
      actividades: ['Pádel', 'Clases'],
      imagenUrl: 'assets/images/pistas/pista_3.jpg',
      imagenesUrl: [
        'assets/images/pistas/pista_3.jpg',
        'assets/images/pistas/pista_1.jpg',
        'assets/images/pistas/pista_4.jpg',
      ],
      descripcion: 'Un espacio cubierto para jugar con comodidad haga el tiempo que haga.',
      servicios: [
        ServicioExtra(nombre: 'Pista cubierta', icono: 'cubierta'),
        ServicioExtra(nombre: 'Vestuarios y duchas', icono: 'ducha'),
        ServicioExtra(
          nombre: 'Alquiler de raquetas',
          icono: 'raqueta',
          precioCentimos: 400,
        ),
        ServicioExtra(
          nombre: 'Cesta de bolas',
          icono: 'pelotas',
          precioCentimos: 300,
        ),
      ],
      tarifaHoraCentimos: 2600,
      contacto: ContactoLocal(
        nombre: 'Núria Vidal',
        telefono: '600 333 444',
        correo: 'nuria@bolava.example',
      ),
      condicionesUso:
          'Deja la pista limpia y sigue las indicaciones del personal del '
          'pabellón.',
      horarioUso: 'Todos los días · 08:00–23:00',
      sitioWeb: 'www.bolava.example/indoor',
      opiniones: _opinionesDemo,
    ),
    Espacio(
      id: 'escuela',
      nombre: 'Pista Escuela',
      ubicacion: 'Club Bola Va · Zona de iniciación',
      capacidad: 4,
      actividades: ['Pádel', 'Formación'],
      imagenUrl: 'assets/images/pistas/pista_4.jpg',
      imagenesUrl: [
        'assets/images/pistas/pista_4.jpg',
        'assets/images/pistas/pista_5.jpg',
        'assets/images/pistas/pista_1.jpg',
      ],
      descripcion:
          'Ideal para aprender y perfeccionar tu técnica con sesiones guiadas.',
      servicios: [
        ServicioExtra(
          nombre: 'Clases con monitor',
          icono: 'monitor',
          precioCentimos: 1800,
        ),
        ServicioExtra(
          nombre: 'Material de iniciación',
          icono: 'raqueta',
          precioCentimos: 300,
        ),
        ServicioExtra(nombre: 'Taquillas', icono: 'taquilla'),
      ],
      tarifaHoraCentimos: 2200,
      contacto: ContactoLocal(
        nombre: 'Joan Martí',
        telefono: '600 444 555',
        correo: 'joan@bolava.example',
      ),
      condicionesUso:
          'Las clases deben reservarse con antelación. Se recomienda llegar '
          'diez minutos antes.',
      horarioUso: 'Lunes a sábado · 09:00–21:00',
      sitioWeb: 'www.bolava.example/escuela',
      opiniones: _opinionesDemo,
    ),
    Espacio(
      id: 'multiusos',
      nombre: 'Pista Multiusos',
      ubicacion: 'Club Bola Va · Patio este',
      capacidad: 4,
      actividades: ['Pádel', 'Partidos'],
      imagenUrl: 'assets/images/pistas/pista_5.jpg',
      imagenesUrl: [
        'assets/images/pistas/pista_5.jpg',
        'assets/images/pistas/pista_2.jpg',
        'assets/images/pistas/pista_3.jpg',
      ],
      descripcion:
          'Una pista versátil para organizar partidas amistosas y encuentros '
          'entre jugadores.',
      servicios: [
        ServicioExtra(nombre: 'Aparcamiento', icono: 'parking'),
        ServicioExtra(nombre: 'Zona de descanso', icono: 'descanso'),
        ServicioExtra(nombre: 'Iluminación LED', icono: 'luz'),
        ServicioExtra(
          nombre: 'Alquiler de raquetas',
          icono: 'raqueta',
          precioCentimos: 400,
        ),
        ServicioExtra(
          nombre: 'Cesta de bolas',
          icono: 'pelotas',
          precioCentimos: 300,
        ),
      ],
      tarifaHoraCentimos: 2000,
      contacto: ContactoLocal(
        nombre: 'Aina Costa',
        telefono: '600 555 666',
        correo: 'aina@bolava.example',
      ),
      condicionesUso:
          'No se permite consumir comida dentro de la pista. Hay papeleras '
          'en la zona de descanso.',
      horarioUso: 'Todos los días · 08:00–22:00',
      sitioWeb: null,
      opiniones: _opinionesDemo,
    ),
    Espacio(
      id: 'pro',
      nombre: 'Pista Pro',
      ubicacion: 'Club Bola Va · Zona competición',
      capacidad: 4,
      actividades: ['Pádel', 'Competición'],
      imagenUrl: 'assets/images/pistas/pista_2.jpg',
      imagenesUrl: [
        'assets/images/pistas/pista_2.jpg',
        'assets/images/pistas/pista_5.jpg',
        'assets/images/pistas/pista_1.jpg',
      ],
      descripcion:
          'Un espacio amplio para entrenamientos intensivos y partidos '
          'de alto nivel.',
      servicios: [
        ServicioExtra(nombre: 'Iluminación de competición', icono: 'luz'),
        ServicioExtra(nombre: 'Marcador manual', icono: 'marcador'),
        ServicioExtra(nombre: 'Vestuarios', icono: 'vestuario'),
        ServicioExtra(
          nombre: 'Entrenamiento con monitor',
          icono: 'monitor',
          precioCentimos: 2000,
        ),
        ServicioExtra(
          nombre: 'Alquiler de raquetas',
          icono: 'raqueta',
          precioCentimos: 500,
        ),
      ],
      tarifaHoraCentimos: 3200,
      contacto: ContactoLocal(
        nombre: 'Marc Soler',
        telefono: '600 666 777',
        correo: 'marc@bolava.example',
      ),
      condicionesUso:
          'El uso del marcador y el material de competición debe solicitarse '
          'en recepción.',
      horarioUso: 'Lunes a domingo · 08:00–22:00',
      sitioWeb: 'www.bolava.example/competicion',
      opiniones: _opinionesDemo,
    ),
  ];

  static List<Reserva> reservasIniciales(DateTime ahora) {
    final dia = DateTime(ahora.year, ahora.month, ahora.day + 1);
    return [
      Reserva(
        id: 'panoramica',
        espacio: espacios[1],
        usuario: usuario,
        actividad: 'Pádel',
        inicio: dia.add(const Duration(hours: 12)),
        fin: dia.add(const Duration(hours: 13, minutes: 30)),
        asistentes: [
          usuario.nombre,
          'Lucía Martínez',
          'David Ruiz',
          'Sara López',
        ],
        extras: espacios[1].servicios
            .where((s) => s.precioCentimos != null)
            .map(ServicioContratado.desdeExtra)
            .toList(),
      ),
      Reserva(
        id: 'indoor',
        espacio: espacios[2],
        usuario: usuario,
        actividad: 'Pádel',
        inicio: dia.add(const Duration(days: 1, hours: 16)),
        fin: dia.add(const Duration(days: 1, hours: 17)),
        asistentes: [usuario.nombre, 'Lucía Martínez'],
        estado: EstadoReserva.pendiente,
      ),
    ];
  }

  static List<DisponibilidadDia> disponibilidadSemana(
    String espacioId, {
    DateTime? referencia,
  }) {
    final fecha = referencia ?? DateTime.now();
    final hoy = DateTime(fecha.year, fecha.month, fecha.day);
    final pista = espacios.indexWhere((e) => e.id == espacioId);
    const horas = [
      (10, 0, 11, 0),
      (12, 0, 13, 30),
      (14, 0, 16, 0),
      (16, 0, 17, 0),
      (18, 0, 20, 0),
    ];
    return List.generate(7, (indice) {
      final dia = DateTime(hoy.year, hoy.month, hoy.day + indice);
      return DisponibilidadDia(
        fecha: dia,
        franjas: [
          for (var turno = 0; turno < horas.length; turno++)
            FranjaDisponibilidad(
              inicio: DateTime(
                dia.year,
                dia.month,
                dia.day,
                horas[turno].$1,
                horas[turno].$2,
              ),
              fin: DateTime(
                dia.year,
                dia.month,
                dia.day,
                horas[turno].$3,
                horas[turno].$4,
              ),
              libre: (dia.weekday + pista + turno) % 4 != 1,
            ),
        ],
      );
    });
  }
}
