import '../models/usuario_dto.dart';

class UsuariosLocalService {
  final List<UsuarioDto> _usuarios = [
    const UsuarioDto(
      id: 'u1',
      nombre: 'Usuario Demo',
      correo: 'demo@espacios.local',
    ),
  ];

  List<UsuarioDto> leerUsuarios() => List.unmodifiable(_usuarios);

  UsuarioDto agregarUsuario(UsuarioDto usuario) {
    _usuarios.add(usuario);
    return usuario;
  }
}
