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
  String _filtroTexto = '';

  List<Espacio> get espacios {
    if (_filtroTexto.trim().isEmpty) return _espacios;
    final busqueda = _filtroTexto.trim().toLowerCase();
    return _espacios.where((e) {
      final nombre = e.nombre.toLowerCase();
      final ubicacion = e.ubicacion.toLowerCase();
      final actividades = e.actividades.join(' ').toLowerCase();
      return nombre.contains(busqueda) ||
          ubicacion.contains(busqueda) ||
          actividades.contains(busqueda);
    }).toList();
  }

  bool get cargando => _cargando;
  String? get error => _error;
  String get filtroTexto => _filtroTexto;

  void setFiltroTexto(String texto) {
    _filtroTexto = texto;
    notifyListeners();
  }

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
