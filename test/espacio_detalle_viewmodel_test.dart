import 'package:flutter_test/flutter_test.dart';
import 'package:projecte_flutter/data/models/reserva_dto.dart';
import 'package:projecte_flutter/data/repositories/espacios_repository.dart';
import 'package:projecte_flutter/data/repositories/reservas_repository.dart';
import 'package:projecte_flutter/data/services/espacios_local_service.dart';
import 'package:projecte_flutter/data/services/reservas_local_service.dart';
import 'package:projecte_flutter/data/services/usuarios_local_service.dart';
import 'package:projecte_flutter/data/models/usuario_dto.dart';
import 'package:projecte_flutter/ui/espacios/viewmodel/espacio_detalle_viewmodel.dart';

void main() {
  group('opiniones de espacio', () {
    test('no permite publicar sin sesión', () {
      final (viewModel, espaciosRepository) = _crearViewModel(
        usuarioId: null,
        reservas: [
          _reserva(fin: DateTime.now().subtract(const Duration(days: 1))),
        ],
      );
      addTearDown(viewModel.dispose);

      expect(viewModel.puedeAgregarOpinion, isFalse);
      expect(viewModel.agregarOpinion('Opinión sin sesión'), isFalse);
      expect(
        espaciosRepository.obtenerPorId('e1')!.opiniones,
        viewModel.espacio.opiniones,
      );
    });

    test('exige una reserva confirmada y finalizada del mismo espacio', () {
      final (viewModel, _) = _crearViewModel(
        usuarioId: 'u1',
        reservas: [
          _reserva(fin: DateTime.now().add(const Duration(days: 1))),
          _reserva(
            id: 'pendiente',
            estado: 'PEND',
            fin: DateTime.now().subtract(const Duration(days: 1)),
          ),
          _reserva(
            id: 'otro-espacio',
            espacioId: 'e2',
            fin: DateTime.now().subtract(const Duration(days: 1)),
          ),
          _reserva(
            id: 'otro-usuario',
            usuarioId: 'u2',
            fin: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ],
      );
      addTearDown(viewModel.dispose);

      expect(viewModel.puedeAgregarOpinion, isFalse);
      expect(
        viewModel.agregarOpinion('Opinión sin reserva finalizada'),
        isFalse,
      );
    });

    test('permite opinar si el usuario terminó una reserva confirmada', () {
      final (viewModel, _) = _crearViewModel(
        usuarioId: 'u1',
        reservas: [
          _reserva(fin: DateTime.now().subtract(const Duration(minutes: 1))),
        ],
      );
      addTearDown(viewModel.dispose);

      expect(viewModel.puedeAgregarOpinion, isTrue);
      expect(viewModel.agregarOpinion('Opinión tras la reserva'), isTrue);
      expect(viewModel.espacio.opiniones, contains('Opinión tras la reserva'));
    });
  });
}

(EspacioDetalleViewModel, EspaciosRepository) _crearViewModel({
  required String? usuarioId,
  required List<ReservaDto> reservas,
}) {
  final espaciosService = EspaciosLocalService();
  final espaciosRepository = EspaciosRepository(service: espaciosService);
  final usuariosService = UsuariosLocalService()
    ..agregarUsuario(
      const UsuarioDto(
        id: 'u2',
        nombre: 'Otro usuario',
        correo: 'otro@espacios.local',
      ),
    );
  final reservasRepository = ReservasRepository(
    reservasService: ReservasLocalService(reservasIniciales: reservas),
    espaciosService: espaciosService,
    usuariosService: usuariosService,
  );
  final espacio = espaciosRepository.obtenerPorId('e1')!;

  return (
    EspacioDetalleViewModel(
      espacioInicial: espacio,
      repository: espaciosRepository,
      reservasRepository: reservasRepository,
      usuarioIdActual: () => usuarioId,
    ),
    espaciosRepository,
  );
}

ReservaDto _reserva({
  String id = 'reserva',
  String espacioId = 'e1',
  String usuarioId = 'u1',
  String estado = 'CONF',
  required DateTime fin,
}) {
  return ReservaDto(
    id: id,
    espacioId: espacioId,
    usuarioId: usuarioId,
    actividad: 'Reunión',
    inicio: fin.subtract(const Duration(hours: 2)),
    fin: fin,
    asistentes: 2,
    estado: estado,
    servicios: const [],
    precioTotalCentimos: 1000,
    moneda: 'EUR',
  );
}
