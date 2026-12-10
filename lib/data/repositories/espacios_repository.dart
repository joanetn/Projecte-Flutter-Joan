import '../../domain/models/espacio.dart';
import '../../domain/models/servicio_extra.dart';
import '../models/espacio_dto.dart';
import '../services/espacios_local_service.dart';

class EspaciosRepository {
  EspaciosRepository({required EspaciosLocalService service})
    : _service = service;

  final EspaciosLocalService _service;

  List<Espacio> obtenerTodos() {
    return _service.leerEspacios().map(_mapearEspacio).toList(growable: false);
  }

  Espacio? obtenerPorId(String id) {
    final dto = _service.obtenerPorId(id);
    return dto != null ? _mapearEspacio(dto) : null;
  }

  bool agregarOpinion(String espacioId, String opinion) {
    return _service.agregarOpinion(espacioId, opinion);
  }

  static Espacio _mapearEspacio(EspacioDto dto) {
    return Espacio(
      id: dto.id,
      nombre: dto.nombre,
      descripcion: dto.descripcion,
      ubicacion: dto.ubicacion,
      horario: dto.horario,
      condicionesUso: dto.condicionesUso,
      aforo: dto.aforo,
      imagenAsset: dto.imagenAsset,
      imagenesAssets: List.unmodifiable(dto.imagenesAssets),
      serviciosDisponibles: dto.serviciosDisponibles
          .map(
            (s) => ServicioExtra(
              id: s.id,
              nombre: s.nombre,
              descripcion: s.descripcion,
              precioCentimos: s.precioCentimos,
            ),
          )
          .toList(growable: false),
      actividades: List.unmodifiable(dto.actividades),
      equipamiento: List.unmodifiable(dto.equipamiento),
      disponibilidad: List.unmodifiable(dto.disponibilidad),
      opiniones: List.unmodifiable(dto.opiniones),
      precioHoraCentimos: dto.precioHoraCentimos,
      moneda: dto.moneda,
    );
  }
}
