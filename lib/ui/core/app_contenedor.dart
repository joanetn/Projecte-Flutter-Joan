import '../../data/repositories/espacios_repository.dart';
import '../../data/repositories/reservas_repository.dart';
import '../../data/repositories/usuarios_repository.dart';
import '../../data/services/datos_simulados_service.dart';
import '../../data/services/espacios_local_service.dart';
import '../../data/services/reservas_local_service.dart';
import '../../data/services/usuarios_local_service.dart';

/// Contenedor de dependencias singleton en memoria para la demo
class AppContenedor {
  AppContenedor._();

  static final AppContenedor instancia = AppContenedor._();

  late final EspaciosLocalService espaciosService = EspaciosLocalService();
  late final ReservasLocalService reservasService = ReservasLocalService();
  late final UsuariosLocalService usuariosService = UsuariosLocalService();
  late final DatosSimuladosService datosSimuladosService = DatosSimuladosService();

  late final EspaciosRepository espaciosRepository = EspaciosRepository(
    service: espaciosService,
  );

  late final ReservasRepository reservasRepository = ReservasRepository(
    reservasService: reservasService,
    espaciosService: espaciosService,
    usuariosService: usuariosService,
  );

  late final UsuariosRepository usuariosRepository = UsuariosRepository(
    service: datosSimuladosService,
  );
}
