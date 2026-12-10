import 'package:flutter/foundation.dart';

import '../../domain/models/espacio.dart';
import '../../domain/models/reserva.dart';
import '../../domain/models/servicio_extra.dart';
import '../../domain/models/usuario.dart';
import '../models/reserva_dto.dart';
import '../services/espacios_local_service.dart';
import '../services/reservas_local_service.dart';
import '../services/usuarios_local_service.dart';

class ReservasRepository extends ChangeNotifier {
  ReservasRepository({
    required ReservasLocalService reservasService,
    required EspaciosLocalService espaciosService,
    required UsuariosLocalService usuariosService,
  }) : _reservasService = reservasService,
       _espaciosService = espaciosService,
       _usuariosService = usuariosService {
    _reservasService.addListener(notifyListeners);
  }

  final ReservasLocalService _reservasService;
  final EspaciosLocalService _espaciosService;
  final UsuariosLocalService _usuariosService;

  List<Reserva> obtenerPorUsuario(String usuarioId) {
    final dtos = _reservasService.leerReservas();
    return _convertir(
      dtos,
      _espaciosService,
      _usuariosService,
    ).where((reserva) => reserva.usuario.id == usuarioId).toList();
  }

  List<Reserva> obtenerPorEspacio(String espacioId) {
    final dtos = _reservasService.leerReservas();
    return _convertir(
      dtos,
      _espaciosService,
      _usuariosService,
    ).where((reserva) => reserva.espacio.id == espacioId).toList();
  }

  Reserva? obtenerPorId(String id) {
    final dtos = _reservasService.leerReservas();
    final todos = _convertir(dtos, _espaciosService, _usuariosService);
    try {
      return todos.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Reserva> obtenerTodas() {
    final dtos = _reservasService.leerReservas();
    return _convertir(dtos, _espaciosService, _usuariosService);
  }

  Reserva registrarReserva({
    required String espacioId,
    required String usuarioId,
    required String actividad,
    required DateTime inicio,
    required DateTime fin,
    required int asistentes,
    required List<String> servicios,
    required int precioTotalCentimos,
    String moneda = 'EUR',
  }) {
    final idsExistentes = _reservasService
        .leerReservas()
        .map((reserva) => reserva.id)
        .toSet();
    final prefijoId = 'r${DateTime.now().microsecondsSinceEpoch}';
    var nuevoId = prefijoId;
    var sufijo = 1;
    while (idsExistentes.contains(nuevoId)) {
      nuevoId = '$prefijoId-$sufijo';
      sufijo++;
    }

    final dto = ReservaDto(
      id: nuevoId,
      espacioId: espacioId,
      usuarioId: usuarioId,
      actividad: actividad,
      inicio: inicio,
      fin: fin,
      asistentes: asistentes,
      estado: 'CONF',
      servicios: servicios,
      precioTotalCentimos: precioTotalCentimos,
      moneda: moneda,
    );

    _reservasService.agregarReserva(dto);

    final convertidas = _convertir([dto], _espaciosService, _usuariosService);
    return convertidas.first;
  }

  @override
  void dispose() {
    _reservasService.removeListener(notifyListeners);
    super.dispose();
  }

  static List<Reserva> _convertir(
    List<ReservaDto> dtos,
    EspaciosLocalService espaciosService,
    UsuariosLocalService usuariosService,
  ) {
    final espacios = espaciosService.leerEspacios();
    final usuarios = usuariosService.leerUsuarios();

    return dtos
        .map((dto) {
          final espacioDto = espacios.firstWhere(
            (espacio) => espacio.id == dto.espacioId,
            orElse: () => espacios.first,
          );
          final usuarioDto = usuarios.firstWhere(
            (usuario) => usuario.id == dto.usuarioId,
            orElse: () => const Usuario(
              id: 'u1',
              nombre: 'Usuario Demo',
              correo: 'demo@espacios.local',
            ) as dynamic,
          );

          final estado = switch (dto.estado) {
            'CONF' => EstadoReserva.confirmada,
            'CANC' => EstadoReserva.cancelada,
            _ => EstadoReserva.pendiente,
          };

          return Reserva(
            id: dto.id,
            espacio: Espacio(
              id: espacioDto.id,
              nombre: espacioDto.nombre,
              descripcion: espacioDto.descripcion,
              ubicacion: espacioDto.ubicacion,
              horario: espacioDto.horario,
              condicionesUso: espacioDto.condicionesUso,
              aforo: espacioDto.aforo,
              imagenAsset: espacioDto.imagenAsset,
              imagenesAssets: List.unmodifiable(espacioDto.imagenesAssets),
              serviciosDisponibles: espacioDto.serviciosDisponibles
                  .map(
                    (servicio) => ServicioExtra(
                      id: servicio.id,
                      nombre: servicio.nombre,
                      descripcion: servicio.descripcion,
                      precioCentimos: servicio.precioCentimos,
                    ),
                  )
                  .toList(growable: false),
              actividades: List.unmodifiable(espacioDto.actividades),
              equipamiento: List.unmodifiable(espacioDto.equipamiento),
              disponibilidad: List.unmodifiable(espacioDto.disponibilidad),
              opiniones: List.unmodifiable(espacioDto.opiniones),
              precioHoraCentimos: espacioDto.precioHoraCentimos,
              moneda: espacioDto.moneda,
            ),
            usuario: Usuario(
              id: usuarioDto.id,
              nombre: usuarioDto.nombre,
              correo: usuarioDto.correo,
            ),
            actividad: dto.actividad,
            inicio: dto.inicio,
            fin: dto.fin,
            asistentes: dto.asistentes,
            estado: estado,
            servicios: List.unmodifiable(dto.servicios),
            precioTotalCentimos: dto.precioTotalCentimos,
            moneda: dto.moneda,
          );
        })
        .toList(growable: false);
  }
}
