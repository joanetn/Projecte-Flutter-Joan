import 'package:flutter/foundation.dart';

import '../../../data/repositories/reservas_repository.dart';
import '../../../domain/models/espacio.dart';
import '../../../domain/models/reserva.dart';
import '../../../domain/models/servicio_extra.dart';
import '../../core/sesion_viewmodel.dart';

class NuevaReservaViewModel extends ChangeNotifier {
  NuevaReservaViewModel({
    required this.espacio,
    required ReservasRepository repository,
  }) : _repository = repository {
    _inicializarValoresPorDefecto();
  }

  final Espacio espacio;
  final ReservasRepository _repository;

  int horaApertura = 8;
  int horaCierre = 22;

  late String _actividad;
  late DateTime _fecha;
  late int _horaInicio;
  late int _horaFin;
  late int _asistentes;
  final Set<String> _extrasSeleccionados = {};

  // Estado inicial de referencia para comprobar si hay cambios
  late String _actividadInicial;
  late DateTime _fechaInicial;
  late int _horaInicioInicial;
  late int _horaFinInicial;
  late int _asistentesInicial;
  late Set<String> _extrasIniciales;

  // ── Getters ───────────────────────────────────────────────────────

  String get actividad => _actividad;
  DateTime get fecha => _fecha;
  int get horaInicio => _horaInicio;
  int get horaFin => _horaFin;
  int get asistentes => _asistentes;
  Set<String> get extrasSeleccionados => Set.unmodifiable(_extrasSeleccionados);

  int get duracionHoras => (_horaFin - _horaInicio).clamp(0, 24);

  List<ServicioExtra> get listaExtrasContratados {
    return espacio.serviciosDisponibles
        .where((s) => _extrasSeleccionados.contains(s.id))
        .toList();
  }

  // Desglose en céntimos:
  // tarifa por hora * horas + extras (cada extra cobrado una sola vez)
  int get precioBaseCentimos => espacio.precioHoraCentimos * duracionHoras;

  int get precioExtrasCentimos {
    return listaExtrasContratados.fold<int>(
      0,
      (total, s) => total + s.precioCentimos,
    );
  }

  int get precioTotalCentimos => precioBaseCentimos + precioExtrasCentimos;

  // ── Inicialización y reset ────────────────────────────────────────

  void _inicializarValoresPorDefecto() {
    DateTime dia = DateTime.now().add(const Duration(days: 1));
    while (!esDiaHabil(dia)) {
      dia = dia.add(const Duration(days: 1));
    }
    _fecha = DateTime(dia.year, dia.month, dia.day);

    _actividad = espacio.actividades.isNotEmpty
        ? espacio.actividades.first
        : '';
    _asistentes = 1;
    _extrasSeleccionados.clear();

    final (ap, ci) = _rangoHorarioPara(_fecha);
    horaApertura = ap > 0 ? ap : 8;
    horaCierre = ci < 24 ? ci : 22;

    _horaInicio = horaApertura;
    _horaFin = (_horaInicio + 1 <= horaCierre) ? _horaInicio + 1 : horaCierre;

    _guardarEstadoInicial();
  }

  void _guardarEstadoInicial() {
    _actividadInicial = _actividad;
    _fechaInicial = _fecha;
    _horaInicioInicial = _horaInicio;
    _horaFinInicial = _horaFin;
    _asistentesInicial = _asistentes;
    _extrasIniciales = Set.from(_extrasSeleccionados);
  }

  bool get hayCambios {
    if (_actividad != _actividadInicial) return true;
    if (_fecha.year != _fechaInicial.year ||
        _fecha.month != _fechaInicial.month ||
        _fecha.day != _fechaInicial.day)
      return true;
    if (_horaInicio != _horaInicioInicial) return true;
    if (_horaFin != _horaFinInicial) return true;
    if (_asistentes != _asistentesInicial) return true;
    if (!setEquals(_extrasSeleccionados, _extrasIniciales)) return true;
    return false;
  }

  void limpiar() {
    _inicializarValoresPorDefecto();
    notifyListeners();
  }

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

  void _recalcularHorariosDia() {
    final (ap, ci) = _rangoHorarioPara(_fecha);
    horaApertura = ap > 0 ? ap : 8;
    horaCierre = ci < 24 ? ci : 22;

    if (_horaInicio < horaApertura || _horaInicio >= horaCierre) {
      _horaInicio = horaApertura;
    }
    if (_horaFin <= _horaInicio || _horaFin > horaCierre) {
      _horaFin = (_horaInicio + 1 <= horaCierre) ? _horaInicio + 1 : horaCierre;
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

  // ── Modificadores ──────────────────────────────────────────────────

  void setActividad(String valor) {
    _actividad = valor;
    notifyListeners();
  }

  void setFecha(DateTime nueva) {
    _fecha = DateTime(nueva.year, nueva.month, nueva.day);
    _recalcularHorariosDia();
    notifyListeners();
  }

  void setHoraInicio(int hora) {
    _horaInicio = hora;
    if (_horaFin <= _horaInicio) {
      _horaFin = (_horaInicio + 1 <= horaCierre) ? _horaInicio + 1 : horaCierre;
    }
    notifyListeners();
  }

  void setHoraFin(int hora) {
    _horaFin = hora;
    notifyListeners();
  }

  void setAsistentes(int valor) {
    _asistentes = valor;
    notifyListeners();
  }

  void toggleExtra(String extraId) {
    if (_extrasSeleccionados.contains(extraId)) {
      _extrasSeleccionados.remove(extraId);
    } else {
      _extrasSeleccionados.add(extraId);
    }
    notifyListeners();
  }

  // ── Opciones para selectores en punto ─────────────────────────────

  List<int> get horasInicioDisponibles {
    final lista = <int>[];
    for (int h = horaApertura; h < horaCierre; h++) {
      lista.add(h);
    }
    return lista;
  }

  List<int> get horasFinDisponibles {
    final lista = <int>[];
    for (int h = _horaInicio + 1; h <= horaCierre; h++) {
      lista.add(h);
    }
    return lista;
  }

  // ── Validaciones ──────────────────────────────────────────────────

  String? validarFormulario() {
    if (_actividad.trim().isEmpty) {
      return 'Debes seleccionar o indicar la actividad del espacio.';
    }

    final ahora = DateTime.now();
    final fechaInicioReal = DateTime(
      _fecha.year,
      _fecha.month,
      _fecha.day,
      _horaInicio,
      0,
    );

    // Inicio futuro
    if (!fechaInicioReal.isAfter(ahora)) {
      return 'La fecha y hora de inicio debe ser en el futuro.';
    }

    // Día hábil
    if (!esDiaHabil(_fecha)) {
      return 'El espacio permanece cerrado en la fecha seleccionada.';
    }

    // Mismo día (garantizado al usar un selector de fecha único)
    // Fin posterior mínimo una hora
    if (_horaFin <= _horaInicio) {
      return 'La hora de fin debe ser posterior a la de inicio (mínimo 1 hora).';
    }

    if (_horaInicio < horaApertura || _horaFin > horaCierre) {
      return 'El horario permitido para este día es de $horaApertura:00 a $horaCierre:00.';
    }

    // Asistentes entre 1 y el aforo
    if (_asistentes < 1 || _asistentes > espacio.aforo) {
      return 'El número de asistentes debe estar entre 1 y ${espacio.aforo}.';
    }

    // Comprobar conflicto con reservas existentes
    if (hayConflicto) {
      return 'Franja no disponible por conflicto con otra reserva: ${descripcionConflicto()}';
    }

    return null;
  }

  // ── Detección de solapes ──────────────────────────────────────────

  List<Reserva> _reservasConflictivas() {
    final todasReservas = _repository.obtenerPorEspacio(espacio.id);
    final conflictos = <Reserva>[];

    for (final r in todasReservas) {
      if (r.estado == EstadoReserva.cancelada) continue;

      final diaR = DateTime(r.inicio.year, r.inicio.month, r.inicio.day);
      final diaDeseado = DateTime(_fecha.year, _fecha.month, _fecha.day);

      if (diaR.isAtSameMomentAs(diaDeseado)) {
        final hIniExistente = r.inicio.hour;
        final hFinExistente = r.fin.hour;

        if (_horaInicio < hFinExistente && _horaFin > hIniExistente) {
          if (!conflictos.contains(r)) {
            conflictos.add(r);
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
    return '"${r.actividad}" (de ${r.inicio.hour.toString().padLeft(2, '0')}:00 a ${r.fin.hour.toString().padLeft(2, '0')}:00)';
  }

  // ── Crear modelo de borrador sin guardar (para Revisión) ──────────

  Reserva construirBorradorReserva() {
    final serviciosNombres = listaExtrasContratados
        .map((s) => s.nombre)
        .toList();

    final inicio = DateTime(
      _fecha.year,
      _fecha.month,
      _fecha.day,
      _horaInicio,
      0,
    );
    final fin = DateTime(_fecha.year, _fecha.month, _fecha.day, _horaFin, 0);

    return Reserva(
      id: 'borrador-${DateTime.now().millisecondsSinceEpoch}',
      espacio: espacio,
      usuario: SesionViewModel.instancia.usuario!,
      actividad: _actividad,
      inicio: inicio,
      fin: fin,
      asistentes: _asistentes,
      estado: EstadoReserva.pendiente,
      servicios: serviciosNombres,
      precioTotalCentimos: precioTotalCentimos,
      moneda: espacio.moneda,
    );
  }

  // ── Guardar definitivamente en el repositorio ─────────────────────

  Reserva guardarReservaConfirmada(Reserva borrador) {
    return _repository.registrarReserva(
      espacioId: borrador.espacio.id,
      usuarioId: borrador.usuario.id,
      actividad: borrador.actividad,
      inicio: borrador.inicio,
      fin: borrador.fin,
      asistentes: borrador.asistentes,
      servicios: borrador.servicios,
      precioTotalCentimos: borrador.precioTotalCentimos,
      moneda: borrador.moneda,
    );
  }
}
