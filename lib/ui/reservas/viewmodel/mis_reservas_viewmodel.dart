import 'package:flutter/foundation.dart';

import '../../../data/repositories/reservas_repository.dart';
import '../../../domain/models/reserva.dart';

class MisReservasViewModel extends ChangeNotifier {
  MisReservasViewModel({required ReservasRepository repository})
      : _repository = repository {
    cargarReservas();
  }

  final ReservasRepository _repository;

  List<Reserva> _reservas = [];
  bool _cargando = false;

  List<Reserva> get reservas => _reservas;
  bool get cargando => _cargando;

  void cargarReservas() {
    _cargando = true;
    notifyListeners();

    _reservas = _repository.obtenerPorUsuario('u1');
    _cargando = false;
    notifyListeners();
  }
}
