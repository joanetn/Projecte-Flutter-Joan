import 'package:flutter/foundation.dart';

import '../../../data/repositories/reservas_repository.dart';
import '../../../domain/models/reserva.dart';

class MisReservasViewModel extends ChangeNotifier {
  MisReservasViewModel({
    required ReservasRepository repository,
    required String usuarioId,
  }) : _repository = repository,
       _usuarioId = usuarioId {
    _repository.addListener(cargarReservas);
    cargarReservas();
  }

  final ReservasRepository _repository;
  final String _usuarioId;

  List<Reserva> _reservas = [];
  bool _cargando = false;

  List<Reserva> get reservas => _reservas;
  bool get cargando => _cargando;

  void cargarReservas() {
    _cargando = true;
    notifyListeners();

    _reservas = _repository.obtenerPorUsuario(_usuarioId);
    _cargando = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.removeListener(cargarReservas);
    super.dispose();
  }
}
