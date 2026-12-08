import 'package:flutter/foundation.dart';

import '../../../data/repositories/disponibilidad_repository.dart';
import '../../../data/repositories/espacios_repository.dart';
import '../../../data/repositories/reservas_repository.dart';
import '../../../domain/models/disponibilidad_dia.dart';
import '../../../domain/models/espacio.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../../domain/models/presupuesto_reserva.dart';
import '../../../domain/models/reserva.dart';
import '../../../domain/models/servicio_contratado.dart';
import '../../../domain/models/servicio_extra.dart';
import '../../../domain/models/usuario.dart';
import '../../../domain/validaciones/reglas_reserva.dart';

/// Un único borrador compartido entre el formulario y su revisión.
class NuevaReservaViewModel extends ChangeNotifier {
  static NuevaReservaViewModel? crearPorId(
    String espacioId,
    Usuario usuario,
    DisponibilidadRepository disponibilidad,
    ReservasRepository reservas,
    EspaciosRepository espacios, {
    DateTime? fechaActual,
    FranjaDisponibilidad? turnoInicial,
    String horarioFavorito = 'Tarde',
  }) {
    final espacio = espacios.buscar(espacioId);
    if (espacio == null) return null;
    return NuevaReservaViewModel(
      espacio,
      usuario,
      disponibilidad,
      reservas,
      fechaActual: fechaActual,
      turnoInicial: turnoInicial,
      horarioFavorito: horarioFavorito,
    );
  }

  NuevaReservaViewModel(
    this.espacio,
    this.usuario,
    this.disponibilidad,
    this.reservas, {
    this.fechaActual,
    FranjaDisponibilidad? turnoInicial,
    String horarioFavorito = 'Tarde',
  }) {
    referencia = fechaActual ?? reservas.ahora();
    _actividad = espacio.actividades.isEmpty ? '' : espacio.actividades.first;
    _asistentes = '${espacio.capacidad.clamp(1, 4)}';
    _fechaSeleccionada = _dia(referencia);
    final libres = [
      for (final dia in semana)
        for (final franja in dia.franjas)
          if (franja.libre && franja.inicio.isAfter(referencia)) franja,
    ];
    final preferidos = libres.where((f) => periodo(f) == horarioFavorito);
    final sugerido =
        turnoInicial ??
        (preferidos.isNotEmpty
            ? preferidos.first
            : (libres.isEmpty ? null : libres.first));
    if (sugerido != null) {
      // Las nuevas solicitudes solo admiten horas completas.
      _inicio = sugerido.inicio;
      _fin = sugerido.inicio.add(
        Duration(hours: sugerido.duracion.inHours.clamp(1, 23)),
      );
      _fechaSeleccionada = _dia(sugerido.inicio);
    }
    _actividadInicial = _actividad;
    _asistentesIniciales = _asistentes;
    _fechaInicial = _fechaSeleccionada;
    _inicioInicial = _inicio;
    _finInicial = _fin;
    _estadoInicial = _estado;
    reservas.addListener(notifyListeners);
  }

  final Espacio espacio;
  final Usuario usuario;
  final DisponibilidadRepository disponibilidad;
  final ReservasRepository reservas;
  final DateTime? fechaActual;
  late final DateTime referencia;
  late DateTime _fechaSeleccionada;
  late String _actividad;
  late String _asistentes;
  DateTime? _inicio;
  DateTime? _fin;
  final List<ServicioExtra> _extras = [];
  late final String _estadoInicial;
  late final String _actividadInicial;
  late final String _asistentesIniciales;
  late final DateTime _fechaInicial;
  late final DateTime? _inicioInicial;
  late final DateTime? _finInicial;
  Map<String, String> _errores = {};
  String? _error;
  Reserva? _confirmada;
  PresupuestoReserva? _precioRevisado;
  bool _confirmando = false;
  bool _haValidado = false;

  DateTime get fechaSeleccionada => _fechaSeleccionada;
  String get actividad => _actividad;
  String get asistentes => _asistentes;
  Map<String, String> get errores => Map.unmodifiable(_errores);
  String? get error => _error;
  Reserva? get confirmada => _confirmada;
  bool get confirmando => _confirmando;

  static DateTime _dia(DateTime fecha) =>
      DateTime(fecha.year, fecha.month, fecha.day);
  DateTime get ahora => fechaActual ?? reservas.ahora();
  DateTime? get inicio => _inicio;
  DateTime? get fin => _fin;
  int? get horaInicio => _inicio?.hour;
  int? get horaFin => _fin?.hour;
  int get numeroAsistentes => int.tryParse(_asistentes.trim()) ?? 0;
  String get horario =>
      _inicio == null || _inicio!.hour >= 12 && _inicio!.hour < 18
      ? 'Tarde'
      : (_inicio!.hour < 12 ? 'Mañana' : 'Noche');
  bool get sesionValida => reservas.usuarioActual?.id == usuario.id;
  bool get tieneCambios => _confirmada == null && _estado != _estadoInicial;
  String get _estado =>
      '$_actividad|$_asistentes|$_fechaSeleccionada|$_inicio|$_fin|${_extras.map((e) => e.nombre).toList()..sort()}';
  List<DisponibilidadDia> get semana => List.unmodifiable(
    disponibilidad.disponibilidadSemana(espacio.id, referencia: referencia),
  );
  List<FranjaDisponibilidad> get turnos => List.unmodifiable(
    disponibilidad
        .disponibilidadSemana(espacio.id, referencia: _fechaSeleccionada)
        .first
        .franjas,
  );
  FranjaDisponibilidad? get turno => _inicio == null || _fin == null
      ? null
      : FranjaDisponibilidad(inicio: _inicio!, fin: _fin!, libre: true);
  List<ServicioExtra> get extrasDisponibles => List.unmodifiable(
    espacio.servicios.where((s) => s.precioCentimos != null),
  );
  List<ServicioExtra> get extrasSeleccionados => List.unmodifiable(_extras);
  bool extraSeleccionado(ServicioExtra extra) =>
      _extras.any((e) => e.nombre == extra.nombre);

  Map<String, String> _validaciones() {
    final vigente = reservas.espacios.buscar(espacio.id);
    if (vigente == null) {
      return {'horario': 'El espacio ya no está disponible para reservar.'};
    }
    final resultado = ReglasReserva.validar(
      espacio: vigente,
      actividad: _actividad,
      inicio: inicio,
      fin: fin,
      asistentes: _asistentes,
      extras: extrasSeleccionados,
      ahora: ahora,
    );
    if (resultado.isEmpty && !reservas.estaLibre(espacio.id, inicio!, fin!)) {
      resultado['horario'] =
          'El horario ya no está disponible. Elige otro inicio o fin.';
    }
    return resultado;
  }

  PresupuestoReserva? get presupuesto {
    if (_validaciones().isNotEmpty) return null;
    final vigente = reservas.espacios.buscar(espacio.id)!;
    return PresupuestoReserva(
      tarifaHoraCentimos: vigente.tarifaHoraCentimos,
      inicio: inicio!,
      fin: fin!,
      extras: ReglasReserva.extrasCanonicos(
        vigente,
        extrasSeleccionados,
      ).map(ServicioContratado.desdeExtra).toList(),
    );
  }

  bool validar() {
    _haValidado = true;
    _errores = _validaciones();
    _error = null;
    notifyListeners();
    return _errores.isEmpty;
  }

  bool continuar() {
    if (!validar()) return false;
    if (!sesionValida) {
      _error = 'Inicia sesión de nuevo antes de continuar con la reserva.';
      notifyListeners();
      return false;
    }
    _precioRevisado = presupuesto;
    return _precioRevisado != null;
  }

  void _cambiar() {
    _error = null;
    _precioRevisado = null;
    if (_haValidado) _errores = _validaciones();
    notifyListeners();
  }

  String periodo(FranjaDisponibilidad franja) => franja.inicio.hour < 12
      ? 'Mañana'
      : (franja.inicio.hour < 18 ? 'Tarde' : 'Noche');

  void seleccionarDia(DateTime fecha) {
    _fechaSeleccionada = _dia(fecha);
    if (_inicio != null) {
      _inicio = DateTime(fecha.year, fecha.month, fecha.day, _inicio!.hour);
    }
    if (_fin != null) {
      _fin = DateTime(fecha.year, fecha.month, fecha.day, _fin!.hour);
    }
    _cambiar();
  }

  void seleccionarInicio(int? hora) {
    _inicio = hora == null
        ? null
        : DateTime(
            _fechaSeleccionada.year,
            _fechaSeleccionada.month,
            _fechaSeleccionada.day,
            hora,
          );
    _cambiar();
  }

  void seleccionarFin(int? hora) {
    _fin = hora == null
        ? null
        : DateTime(
            _fechaSeleccionada.year,
            _fechaSeleccionada.month,
            _fechaSeleccionada.day,
            hora,
          );
    _cambiar();
  }

  void seleccionarTurno(FranjaDisponibilidad? franja) {
    _inicio = franja?.inicio;
    _fin = franja?.fin;
    if (franja != null) _fechaSeleccionada = _dia(franja.inicio);
    _cambiar();
  }

  void seleccionarActividad(String valor) {
    _actividad = valor;
    _cambiar();
  }

  void seleccionarPeriodo(String valor) {
    final opciones = turnos.where((f) => f.libre && periodo(f) == valor);
    seleccionarTurno(opciones.isEmpty ? null : opciones.first);
  }

  void cambiarAsistentes(int cantidad) => cambiarAsistentesTexto('$cantidad');
  void cambiarAsistentesTexto(String valor) {
    _asistentes = valor;
    _cambiar();
  }

  void cambiarExtra(ServicioExtra extra, bool seleccionado) {
    _extras.removeWhere((e) => e.nombre == extra.nombre);
    if (seleccionado) _extras.add(extra);
    _cambiar();
  }

  void limpiar() {
    _actividad = _actividadInicial;
    _asistentes = _asistentesIniciales;
    _fechaSeleccionada = _fechaInicial;
    _inicio = _inicioInicial;
    _fin = _finInicial;
    _extras.clear();
    _errores = {};
    _error = null;
    _haValidado = false;
    _precioRevisado = null;
    notifyListeners();
  }

  Reserva? confirmar() {
    if (_confirmada != null || _confirmando) return null;
    if (!sesionValida) {
      _error = 'La sesión ha cambiado. Vuelve al formulario e inicia sesión de nuevo.';
      notifyListeners();
      return null;
    }
    final precioPrevio = _precioRevisado;
    if (!validar()) return null;
    final precio = presupuesto;
    if (precio == null) return null;
    if (precioPrevio != null &&
        (precioPrevio.tarifaHoraCentimos != precio.tarifaHoraCentimos ||
            precioPrevio.subtotalAlquilerCentimos !=
                precio.subtotalAlquilerCentimos ||
            precioPrevio.subtotalExtrasCentimos !=
                precio.subtotalExtrasCentimos ||
            precioPrevio.totalCentimos != precio.totalCentimos)) {
      _error = 'El precio ha cambiado. Revisa el desglose antes de confirmar.';
      _precioRevisado = precio;
      notifyListeners();
      return null;
    }
    _confirmando = true;
    notifyListeners();
    try {
      final resultado = reservas.crear(
        espacio: espacio,
        usuario: usuario,
        actividad: _actividad,
        inicio: inicio!,
        fin: fin!,
        asistentes: [
          usuario.nombre,
          for (var i = 2; i <= numeroAsistentes; i++) 'Invitado $i',
        ],
        extras: extrasSeleccionados,
        fechaActual: fechaActual,
      );
      if (resultado == null) {
        _error = 'No se ha podido guardar la reserva. Revisa la sesión y el horario e inténtalo de nuevo.';
      } else {
        _confirmada = resultado;
        _error = null;
      }
      return resultado;
    } catch (_) {
      _error = 'No se ha podido guardar la reserva. Tus datos se conservan; puedes volver a intentarlo.';
      return null;
    } finally {
      _confirmando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    reservas.removeListener(notifyListeners);
    super.dispose();
  }
}
