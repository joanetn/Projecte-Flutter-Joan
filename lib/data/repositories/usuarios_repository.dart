import '../../domain/models/usuario.dart';
import '../models/usuario_dto.dart';
import '../services/usuarios_local_service.dart';

class UsuariosRepository {
  UsuariosRepository({required UsuariosLocalService service})
      : _service = service;

  final UsuariosLocalService _service;

  List<Usuario> obtenerTodos() {
    return _service.leerUsuarios().map(_mapear).toList(growable: false);
  }

  bool existeCorreo(String correo) {
    final correoNorm = correo.trim().toLowerCase();
    final dtos = _service.leerUsuarios();
    return dtos.any((dto) => dto.correo.trim().toLowerCase() == correoNorm);
  }

  Usuario? buscarPorCredenciales({
    required String nombre,
    required String correo,
  }) {
    final nombreNorm = nombre.trim();
    final correoNorm = correo.trim().toLowerCase();

    final dtos = _service.leerUsuarios();
    for (final dto in dtos) {
      if (dto.nombre.trim().toLowerCase() == nombreNorm.toLowerCase() &&
          dto.correo.trim().toLowerCase() == correoNorm) {
        return _mapear(dto);
      }
    }
    return null;
  }

  Usuario registrar({
    required String nombre,
    required String correo,
    String? contrasena,
  }) {
    final nombreNorm = nombre.trim();
    final correoNorm = correo.trim();
    final nuevoId = 'u${DateTime.now().millisecondsSinceEpoch}';

    final dto = UsuarioDto(
      id: nuevoId,
      nombre: nombreNorm,
      correo: correoNorm,
    );
    _service.agregarUsuario(dto);
    return _mapear(dto);
  }

  static Usuario _mapear(UsuarioDto dto) {
    return Usuario(
      id: dto.id,
      nombre: dto.nombre,
      correo: dto.correo,
    );
  }
}
