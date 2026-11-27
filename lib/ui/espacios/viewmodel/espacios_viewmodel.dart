import 'package:flutter/foundation.dart';

import '../../../data/repositories/espacios_repository.dart';
import '../../../domain/models/espacio.dart';

class EspaciosViewModel extends ChangeNotifier {
  EspaciosViewModel({required EspaciosRepository repository})
      : _repository = repository {
    cargarEspacios();
  }

  final EspaciosRepository _repository;

  List<Espacio> _espacios = [];
  bool _cargando = false;
  String? _error;

  List<Espacio> get espacios => _espacios;
  bool get cargando => _cargando;
  String? get error => _error;

  void cargarEspacios() {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _espacios = _repository.obtenerTodos();
    } catch (e) {
      _error = 'Error al cargar los espacios: $e';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Espacio? obtenerPorId(String id) {
    return _repository.obtenerPorId(id);
  }
}
