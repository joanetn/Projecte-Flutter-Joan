import 'package:flutter/foundation.dart';

import '../../data/repositories/usuarios_repository.dart';
import '../../domain/models/usuario.dart';
import 'app_contenedor.dart';

/// ViewModel de sesión. Es el único punto de verdad sobre quién está autenticado.
/// El GoRouter lo escucha con [refreshListenable] para disparar redirects
/// automáticamente en cada cambio de estado.
class SesionViewModel extends ChangeNotifier {
  SesionViewModel._({UsuariosRepository? usuariosRepository})
      : _usuariosRepository = usuariosRepository;

  static final SesionViewModel instancia = SesionViewModel._();

  final UsuariosRepository? _usuariosRepository;
  UsuariosRepository get _repo =>
      _usuariosRepository ?? AppContenedor.instancia.usuariosRepository;

  // ── Estado ────────────────────────────────────────────────────────

  Usuario? _usuario;

  /// Ruta que el usuario intentaba visitar antes de ser redirigido al login.
  /// Se lee y se borra en el primer redirect post-login.
  String? _rutaDestino;

  // ── Getters ───────────────────────────────────────────────────────

  bool get autenticado => _usuario != null;
  Usuario? get usuario => _usuario;

  /// Devuelve y borra la ruta guardada (consumo único).
  String? consumirRutaDestino() {
    final ruta = _rutaDestino;
    _rutaDestino = null;
    return ruta;
  }

  // ── Acciones ──────────────────────────────────────────────────────

  /// Guarda la ruta destino interna sin notificar.
  /// Rechaza destinos externos o maliciosos.
  void guardarRutaDestino(String ruta) {
    if (ruta.startsWith('/') && !ruta.startsWith('//')) {
      _rutaDestino = ruta;
    }
  }

  /// Intenta autenticar un usuario comprobando credenciales en el repositorio.
  /// Cumple la comprobación (8) del Formulario de Acceso: la validación y la consulta
  /// al repositorio residen en el ViewModel; la pantalla solo muestra resultado y navega.
  bool intentarAcceso({
    required String nombre,
    required String correo,
  }) {
    final nombreLimpio = nombre.trim();
    final correoLimpio = correo.trim();

    if (nombreLimpio.isEmpty || correoLimpio.isEmpty) {
      return false;
    }

    final usuarioEncontrado = _repo.buscarPorCredenciales(
      nombre: nombreLimpio,
      correo: correoLimpio,
    );

    if (usuarioEncontrado != null) {
      iniciarSesion(usuarioEncontrado);
      return true;
    }

    return false;
  }

  /// Inicia sesión con el usuario dado. Notifica al router para que haga
  /// el redirect al destino guardado (o a /espacios si no había ninguno).
  void iniciarSesion(Usuario usuario) {
    _usuario = usuario;
    notifyListeners();
  }

  /// Cierra sesión: borra el usuario, el destino guardado y cualquier borrador
  /// en memoria. Notifica al router, que redirigirá a /acceso.
  void cerrarSesion() {
    _usuario = null;
    _rutaDestino = null;
    notifyListeners();
  }
}
