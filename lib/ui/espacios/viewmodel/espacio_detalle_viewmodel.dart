import 'package:flutter/foundation.dart';

import '../../../data/repositories/espacios_repository.dart';
import '../../../domain/models/espacio.dart';

class EspacioDetalleViewModel extends ChangeNotifier {
  EspacioDetalleViewModel({
    required Espacio espacioInicial,
    required EspaciosRepository repository,
  })  : _espacio = espacioInicial,
        _repository = repository;

  final EspaciosRepository _repository;
  Espacio _espacio;
  int _indiceImagen = 0;

  Espacio get espacio => _espacio;
  int get indiceImagen => _indiceImagen;

  void cambiarIndiceImagen(int nuevoIndice) {
    if (_indiceImagen != nuevoIndice) {
      _indiceImagen = nuevoIndice;
      notifyListeners();
    }
  }

  void agregarOpinion(String opinion) {
    if (opinion.trim().isEmpty) return;
    final exito = _repository.agregarOpinion(_espacio.id, opinion.trim());
    if (exito) {
      final actualizado = _repository.obtenerPorId(_espacio.id);
      if (actualizado != null) {
        _espacio = actualizado;
        notifyListeners();
      }
    }
  }

  void refrescar() {
    final actualizado = _repository.obtenerPorId(_espacio.id);
    if (actualizado != null) {
      _espacio = actualizado;
      notifyListeners();
    }
  }
}
