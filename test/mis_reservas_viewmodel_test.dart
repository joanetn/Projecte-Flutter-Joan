import 'package:flutter_test/flutter_test.dart';
import 'package:projecte_flutter/data/repositories/reservas_repository.dart';
import 'package:projecte_flutter/data/services/espacios_local_service.dart';
import 'package:projecte_flutter/data/services/reservas_local_service.dart';
import 'package:projecte_flutter/data/services/usuarios_local_service.dart';
import 'package:projecte_flutter/domain/models/reserva.dart';
import 'package:projecte_flutter/ui/reservas/viewmodel/mis_reservas_viewmodel.dart';

void main() {
  test('el listado se actualiza al registrar varias reservas', () {
    final reservasService = ReservasLocalService();
    final repository = ReservasRepository(
      reservasService: reservasService,
      espaciosService: EspaciosLocalService(),
      usuariosService: UsuariosLocalService(),
    );
    final viewModel = MisReservasViewModel(
      repository: repository,
      usuarioId: 'u1',
    );
    addTearDown(() {
      viewModel.dispose();
      repository.dispose();
    });

    final primera = _registrar(repository);
    final segunda = _registrar(repository);

    expect(viewModel.reservas, hasLength(4));
    expect(
      viewModel.reservas.map((reserva) => reserva.id).toSet(),
      hasLength(4),
    );
    expect(primera.id, isNot(segunda.id));
  });
}

Reserva _registrar(ReservasRepository repository) =>
    repository.registrarReserva(
      espacioId: 'e1',
      usuarioId: 'u1',
      actividad: 'Reunión',
      inicio: DateTime(2027, 1, 1, 10),
      fin: DateTime(2027, 1, 1, 11),
      asistentes: 2,
      servicios: const [],
      precioTotalCentimos: 2800,
    );
