import 'package:flutter/foundation.dart';

import '../../../data/repositories/reservas_repository.dart';
import '../../../domain/models/espacio.dart';
import '../../../domain/models/reserva.dart';
import '../../../domain/models/servicio_extra.dart';

class NuevaReservaViewModel extends ChangeNotifier {
  NuevaReservaViewModel({
    required this.espacio,
    required ReservasRepository repository,
  }) : _repository = repository {
    // Primer día hábil a partir de mañana
    DateTime manana = DateTime.now().add(const Duration(days: 1));
    while (!esDiaHabil(manana)) {
      manana = manana.add(const Duration(days: 1));
    }
    _fechaInicio = manana;
    _fechaFin = manana;

    // Inicializar con valores seguros ANTES de llamar a _recalcularHorarios
    _horaInicio = 8;
    _duracion = 1;

    // Ahora sí es seguro recalcular (lee _horaInicio y _duracion)
    _recalcularHorarios();

    // Ajustar duración por defecto al mínimo razonable dentro del rango
    final maxDur = (horaCierre - _horaInicio).clamp(1, 8);
    _duracion = maxDur >= 2 ? 2 : 1;
  }

  final Espacio espacio;
  final ReservasRepository _repository;

  int horaApertura = 8;
  int horaCierre = 22;

  late DateTime _fechaInicio;
  late DateTime _fechaFin;
  late int _horaInicio;
  late int _duracion;
  final Set<String> _serviciosSeleccionados = {};

  DateTime get fechaInicio => _fechaInicio;
  DateTime get fechaFin => _fechaFin;
  DateTime get fecha => _fechaInicio;
  int get horaInicio => _horaInicio;
  int get duracion => _duracion;
  int get horaFin => _horaInicio + _duracion;

  int get numeroDias {
    final diff = _fechaFin.difference(_fechaInicio).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  bool get esMultiDia => numeroDias > 1;

  Set<String> get serviciosSeleccionados =>
      Set.unmodifiable(_serviciosSeleccionados);

  List<ServicioExtra> get listaServiciosContratados {
    return espacio.serviciosDisponibles
        .where((s) => _serviciosSeleccionados.contains(s.id))
        .toList();
  }

  int get precioBaseEspacioCentimos =>
      espacio.precioHoraCentimos * _duracion * numeroDias;

  int get precioServiciosCentimos {
    return listaServiciosContratados.fold<int>(
        0, (total, s) => total + s.precioCentimos * numeroDias);
  }

  int get precioTotalCentimos =>
      precioBaseEspacioCentimos + precioServiciosCentimos;

  // ── Horarios y disponibilidad por día ──────────────────────────────

  (int, int) _rangoHorarioPara(DateTime dia) {
    final nombresDias = [
      '',
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ];
    final nombreDia = nombresDias[dia.weekday].toLowerCase();
    final regex = RegExp(r'(\d{1,2}):\d{2}\s*[-a]\s*(\d{1,2}):\d{2}');

    for (final linea in espacio.disponibilidad) {
      final lineaMin = linea.toLowerCase();
      if (lineaMin.startsWith(nombreDia)) {
        if (lineaMin.contains('cerrado')) return (0, 0);
        final m = regex.firstMatch(lineaMin);
        if (m != null) {
          return (
            int.tryParse(m.group(1) ?? '8') ?? 8,
            int.tryParse(m.group(2) ?? '22') ?? 22,
          );
        }
      }
    }

    final m = regex.firstMatch(espacio.horario.toLowerCase());
    if (m != null) {
      return (
        int.tryParse(m.group(1) ?? '8') ?? 8,
        int.tryParse(m.group(2) ?? '22') ?? 22,
      );
    }
    return (8, 22);
  }

  void _recalcularHorarios() {
    int maxAp = 0;
    int minCi = 24;

    for (int d = 0; d < numeroDias; d++) {
      final dia = _fechaInicio.add(Duration(days: d));
      final (ap, ci) = _rangoHorarioPara(dia);
      if (ci > 0) {
        if (ap > maxAp) maxAp = ap;
        if (ci < minCi) minCi = ci;
      }
    }

    horaApertura = maxAp > 0 ? maxAp : 8;
    horaCierre = minCi < 24 ? minCi : 22;

    // Ajustar horaInicio si queda fuera del nuevo rango
    if (_horaInicio < horaApertura || _horaInicio >= horaCierre) {
      _horaInicio = horaApertura;
    }
    // Ajustar duración si sobrepasa el cierre
    if (_horaInicio + _duracion > horaCierre) {
      _duracion = (horaCierre - _horaInicio).clamp(1, 8);
    }
  }

  bool esDiaHabil(DateTime dia) {
    final nombresDias = [
      '',
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ];
    final nombreDia = nombresDias[dia.weekday].toLowerCase();

    for (final linea in espacio.disponibilidad) {
      final lineaMin = linea.toLowerCase();
      if (lineaMin.startsWith(nombreDia)) {
        return !lineaMin.contains('cerrado');
      }
    }

    final horarioMin = espacio.horario.toLowerCase();
    if (dia.weekday == DateTime.sunday &&
        (horarioMin.contains('lunes a viernes') ||
            horarioMin.contains('lunes a sábado'))) {
      return false;
    }
    if (dia.weekday == DateTime.saturday &&
        horarioMin.contains('lunes a viernes')) {
      return false;
    }
    return true;
  }

  bool get tieneDiasCerradosEnRango {
    for (int d = 0; d < numeroDias; d++) {
      final dia = _fechaInicio.add(Duration(days: d));
      if (!esDiaHabil(dia)) return true;
    }
    return false;
  }

  String? get primerDiaCerradoEnRango {
    final nombresDias = [
      '',
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo'
    ];
    for (int d = 0; d < numeroDias; d++) {
      final dia = _fechaInicio.add(Duration(days: d));
      if (!esDiaHabil(dia)) {
        return '${nombresDias[dia.weekday]} ${dia.day}/${dia.month}';
      }
    }
    return null;
  }

  // ── Lista de horas de inicio válidas ───────────────────────────────

  /// Horas en las que se puede empezar (mínimo 1h antes del cierre)
  List<int> get horasInicioDisponibles {
    final lista = <int>[];
    for (int h = horaApertura; h < horaCierre; h++) {
      lista.add(h);
    }
    return lista;
  }

  // ── Detección de solapes con reservas existentes ──────────────────

  List<Reserva> _reservasConflictivas() {
    final todasReservas = _repository.obtenerPorEspacio(espacio.id);
    final conflictos = <Reserva>[];

    for (final r in todasReservas) {
      if (r.estado == EstadoReserva.cancelada) continue;

      for (int d = 0; d < numeroDias; d++) {
        final diaDeseado = _fechaInicio.add(Duration(days: d));
        if (!esDiaHabil(diaDeseado)) continue;

        final diaRInicio =
            DateTime(r.inicio.year, r.inicio.month, r.inicio.day);
        final diaRFin = DateTime(r.fin.year, r.fin.month, r.fin.day);
        final diaSolo =
            DateTime(diaDeseado.year, diaDeseado.month, diaDeseado.day);

        if (!diaSolo.isBefore(diaRInicio) && !diaSolo.isAfter(diaRFin)) {
          final hInicioExistente = r.inicio.hour;
          final hFinExistente = r.fin.hour;

          if (_horaInicio < hFinExistente && horaFin > hInicioExistente) {
            if (!conflictos.contains(r)) {
              conflictos.add(r);
            }
          }
        }
      }
    }
    return conflictos;
  }

  bool get hayConflicto => _reservasConflictivas().isNotEmpty;

  String descripcionConflicto() {
    final conflictos = _reservasConflictivas();
    if (conflictos.isEmpty) return '';
    final r = conflictos.first;
    final esMismoDia = r.inicio.year == r.fin.year &&
        r.inicio.month == r.fin.month &&
        r.inicio.day == r.fin.day;
    final fechaStr = esMismoDia
        ? '${r.inicio.day}/${r.inicio.month}/${r.inicio.year}'
        : '${r.inicio.day}/${r.inicio.month} al ${r.fin.day}/${r.fin.month}';
    return '"${r.actividad}" ($fechaStr de ${r.inicio.hour.toString().padLeft(2, '0')}:00 a ${r.fin.hour.toString().padLeft(2, '0')}:00)';
  }

  // ── Setters ───────────────────────────────────────────────────────

  void setFechaInicio(DateTime nueva) {
    _fechaInicio = nueva;
    if (_fechaFin.isBefore(_fechaInicio)) {
      _fechaFin = _fechaInicio;
    }
    _recalcularHorarios();
    notifyListeners();
  }

  void setFechaFin(DateTime nueva) {
    if (!nueva.isBefore(_fechaInicio)) {
      _fechaFin = nueva;
      _recalcularHorarios();
      notifyListeners();
    }
  }

  void setFecha(DateTime fecha) => setFechaInicio(fecha);

  bool esHoraValida(int hora) =>
      hora >= horaApertura && hora < horaCierre;

  void setHoraInicio(int hora) {
    if (esHoraValida(hora)) {
      _horaInicio = hora;
      if (_horaInicio + _duracion > horaCierre) {
        _duracion = (horaCierre - _horaInicio).clamp(1, 8);
      }
      notifyListeners();
    }
  }

  void setDuracion(int duracionHoras) {
    if (duracionHoras >= 1 && _horaInicio + duracionHoras <= horaCierre) {
      _duracion = duracionHoras;
      notifyListeners();
    }
  }

  void toggleServicio(String servicioId) {
    if (_serviciosSeleccionados.contains(servicioId)) {
      _serviciosSeleccionados.remove(servicioId);
    } else {
      _serviciosSeleccionados.add(servicioId);
    }
    notifyListeners();
  }

  bool get franjaValida {
    if (tieneDiasCerradosEnRango) return false;
    if (_horaInicio < horaApertura) return false;
    if (horaFin > horaCierre) return false;
    if (_duracion < 1) return false;
    return true;
  }

  List<int> get duracionesPosibles {
    final maxHoras = (horaCierre - _horaInicio).clamp(1, 8);
    return List.generate(maxHoras, (i) => i + 1);
  }

  // ── Confirmar reserva única (con soporte de varios días) ──────────

  Reserva confirmarReserva({
    required String actividad,
    required int asistentes,
  }) {
    final serviciosNombres =
        listaServiciosContratados.map((s) => s.nombre).toList();

    final inicio = DateTime(
      _fechaInicio.year,
      _fechaInicio.month,
      _fechaInicio.day,
      _horaInicio,
      0,
    );
    final fin = DateTime(
      _fechaFin.year,
      _fechaFin.month,
      _fechaFin.day,
      horaFin,
      0,
    );

    return _repository.registrarReserva(
      espacioId: espacio.id,
      usuarioId: 'u1',
      actividad: actividad,
      inicio: inicio,
      fin: fin,
      asistentes: asistentes,
      servicios: serviciosNombres,
      precioTotalCentimos: precioTotalCentimos,
      moneda: espacio.moneda,
    );
  }
}
