import 'package:flutter/foundation.dart';

import '../../../data/repositories/espacios_repository.dart';
import '../../../data/repositories/reservas_repository.dart';
import '../../../domain/models/espacio.dart';
import '../../../domain/models/reserva.dart';

class EspacioDetalleViewModel extends ChangeNotifier {
  EspacioDetalleViewModel({
    required Espacio espacioInicial,
    required EspaciosRepository repository,
    required ReservasRepository reservasRepository,
    required String? Function() usuarioIdActual,
  }) : _espacio = espacioInicial,
       _repository = repository,
       _reservasRepository = reservasRepository,
       _usuarioIdActual = usuarioIdActual;

  final EspaciosRepository _repository;
  final ReservasRepository _reservasRepository;
  final String? Function() _usuarioIdActual;
  Espacio _espacio;
  int _indiceImagen = 0;

  Espacio get espacio => _espacio;
  int get indiceImagen => _indiceImagen;

  bool get puedeAgregarOpinion {
    final usuarioId = _usuarioIdActual();
    if (usuarioId == null) return false;

    final ahora = DateTime.now();
    return _reservasRepository
        .obtenerPorUsuario(usuarioId)
        .any(
          (reserva) =>
              reserva.espacio.id == _espacio.id &&
              reserva.estado == EstadoReserva.confirmada &&
              !reserva.fin.isAfter(ahora),
        );
  }

  String get mensajeRestriccionOpinion {
    if (_usuarioIdActual() == null) {
      return 'Inicia sesión para poder escribir una opinión.';
    }
    return 'Solo puedes opinar sobre espacios con una reserva confirmada que ya haya finalizado.';
  }

  void cambiarIndiceImagen(int nuevoIndice) {
    if (_indiceImagen != nuevoIndice) {
      _indiceImagen = nuevoIndice;
      notifyListeners();
    }
  }

  bool agregarOpinion(String opinion) {
    if (opinion.trim().isEmpty || !puedeAgregarOpinion) return false;

    final exito = _repository.agregarOpinion(_espacio.id, opinion.trim());
    if (exito) {
      final actualizado = _repository.obtenerPorId(_espacio.id);
      if (actualizado != null) {
        _espacio = actualizado;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void refrescar() {
    final actualizado = _repository.obtenerPorId(_espacio.id);
    if (actualizado != null) {
      _espacio = actualizado;
      notifyListeners();
    }
  }
}
