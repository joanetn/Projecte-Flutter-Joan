import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
// import '../../perfil/ui/perfil_screen.dart';
// import '../sesion_viewmodel.dart';
// import '../app_contenedor.dart';
// import 'main_shell_screen.dart';
// import 'not_found_screen.dart';

import '../acceso/ui/registro_screen.dart';
import '../acceso/ui/login_screen.dart';
import '../espacios/ui/espacio_detalle_screen.dart';
import '../espacios/ui/espacios_screen.dart';
import '../reservas/ui/mis_reservas_screen.dart';
import '../reservas/ui/nueva_reserva_screen.dart';
import '../reservas/ui/reserva_confirmada_screen.dart';
import '../reservas/ui/reserva_detalle_screen.dart';
import '../perfil/ui/perfil_screen.dart';
import 'sesion_viewmodel.dart';
import 'app_contenedor.dart';
import 'ui/main_shell_screen.dart';
import 'ui/not_found_screen.dart';

/// Rutas públicas (sin sesión permitidas).
bool _esRutaPublica(String ruta) {
  if (ruta == '/acceso' || ruta == '/registro') return true;
  if (ruta == '/espacios') return true;
  // Catálogo y detalle de espacio son públicos, pero no el formulario de reserva
  if (ruta.startsWith('/espacios/') && !ruta.contains('/reservar')) return true;
  return false;
}

class AppRouter {
  AppRouter._();

  static GoRouter crear({
    required SesionViewModel sesion,
    required ValueNotifier<bool> modoOscuroNotifier,
    required ValueNotifier<double> escalaTextoNotifier,
  }) {
    return GoRouter(
      debugLogDiagnostics: true,
      initialLocation: '/acceso',
      refreshListenable: sesion,
      redirect: (context, state) {
        final ruta = state.matchedLocation;
        final autenticado = sesion.autenticado;
        final esPublica = _esRutaPublica(ruta);
        final esAuthForm = ruta == '/acceso' || ruta == '/registro';

        // Sin sesión en ruta protegida → guarda destino y redirige a /acceso
        if (!autenticado && !esPublica) {
          sesion.guardarRutaDestino(state.uri.toString());
          return '/acceso';
        }

        // Con sesión en login o registro → redirige al destino previo o /espacios
        if (autenticado && esAuthForm) {
          final destino = sesion.consumirRutaDestino();
          return destino ?? '/espacios';
        }

        return null;
      },
      errorBuilder: (context, state) =>
          NotFoundScreen(ruta: state.uri.toString()),
      routes: [
        // ── Acceso (fuera del shell) ─────────────────────────────────
        GoRoute(
          path: '/acceso',
          name: 'acceso',
          builder: (context, state) {
            final extra = state.extra;
            if (extra is Map<String, dynamic>) {
              return LoginScreen(
                nombreInicial: extra['nombrePrecargado'] as String?,
                correoInicial: extra['correoPrecargado'] as String?,
                mensajeExitoInicial: extra['mensajeExito'] as String?,
              );
            }
            return const LoginScreen();
          },
        ),

        // ── Registro (fuera del shell) ───────────────────────────────
        GoRoute(
          path: '/registro',
          name: 'registro',
          builder: (context, state) => const RegistroScreen(),
        ),

        // ── Shell con NavigationBar ──────────────────────────────────
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => MainShellScreen(
            navigationShell: navigationShell,
            modoOscuroNotifier: modoOscuroNotifier,
            escalaTextoNotifier: escalaTextoNotifier,
          ),
          branches: [
            // ── Rama Espacios ────────────────────────────────────────
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/espacios',
                  name: 'espacios',
                  builder: (context, state) => const EspaciosScreen(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      name: 'espacio-detalle',
                      builder: (context, state) {
                        final id = state.pathParameters['id']!;
                        final espacio = AppContenedor
                            .instancia
                            .espaciosRepository
                            .obtenerPorId(id);
                        if (espacio == null) {
                          return const EspacioNoEncontradoScreen();
                        }
                        return EspacioDetalleScreen(espacio: espacio);
                      },
                      routes: [
                        GoRoute(
                          path: 'reservar',
                          name: 'nueva-reserva',
                          builder: (context, state) {
                            final id = state.pathParameters['id']!;
                            final espacio = AppContenedor
                                .instancia
                                .espaciosRepository
                                .obtenerPorId(id);
                            if (espacio == null) {
                              return const EspacioNoEncontradoScreen();
                            }
                            return NuevaReservaScreen(espacio: espacio);
                          },
                          routes: [
                            GoRoute(
                              path: 'revision',
                              name: 'reserva-revision',
                              builder: (context, state) {
                                final id = state.pathParameters['id']!;
                                final extra = state.extra;

                                // Solo muestra la revisión si llega un borrador válido
                                // del mismo espacio y del usuario de sesión actual.
                                if (extra is RevisionReservaExtra) {
                                  final usuarioActual = sesion.usuario;
                                  final espacioCoincide =
                                      extra.borrador.espacio.id == id;
                                  final usuarioCoincide =
                                      usuarioActual != null &&
                                      extra.borrador.usuario.id ==
                                          usuarioActual.id;

                                  if (espacioCoincide && usuarioCoincide) {
                                    return ReservaRevisionScreen(
                                      datosRevision: extra,
                                    );
                                  }
                                }

                                // Sin borrador válido → vuelve al formulario
                                final espacio = AppContenedor
                                    .instancia
                                    .espaciosRepository
                                    .obtenerPorId(id);
                                if (espacio == null) {
                                  return const EspacioNoEncontradoScreen();
                                }
                                return NuevaReservaScreen(espacio: espacio);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),

            // ── Rama Mis Reservas ────────────────────────────────────
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/reservas',
                  name: 'mis-reservas',
                  builder: (context, state) => const MisReservasScreen(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      name: 'reserva-detalle',
                      builder: (context, state) {
                        final id = state.pathParameters['id']!;
                        final usuarioId = sesion.usuario?.id ?? '';
                        final reserva = AppContenedor
                            .instancia
                            .reservasRepository
                            .obtenerPorId(id);

                        // Inexistente o de otro usuario → pantalla de acceso denegado
                        if (reserva == null ||
                            reserva.usuario.id != usuarioId) {
                          return const ReservaNoDisponibleScreen();
                        }

                        final extra = state.extra;
                        final recienConfirmada =
                            extra is Map && extra['recienConfirmada'] == true;

                        return ReservaDetalleScreen(
                          reserva: reserva,
                          recienConfirmada: recienConfirmada,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),

            // ── Rama Perfil ──────────────────────────────────────────
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/perfil',
                  name: 'perfil',
                  builder: (context, state) => PerfilScreen(
                    modoOscuroNotifier: modoOscuroNotifier,
                    escalaTextoNotifier: escalaTextoNotifier,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

// ── Pantallas de error reutilizables ────────────────────────────────────────

/// Pantalla para /espacios/:id con un id que no existe en el repositorio.
class EspacioNoEncontradoScreen extends StatelessWidget {
  const EspacioNoEncontradoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Espacio no encontrado')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.meeting_room_outlined,
                size: 72,
                color: Colors.grey,
              ),
              const SizedBox(height: 20),
              const Text(
                'Espacio no encontrado',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'El espacio que buscas no existe o ha sido eliminado.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: () => context.go('/espacios'),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Ver catálogo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pantalla para /reservas/:id inexistente o de otro usuario.
class ReservaNoDisponibleScreen extends StatelessWidget {
  const ReservaNoDisponibleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reserva no disponible')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 72, color: Colors.grey),
              const SizedBox(height: 20),
              const Text(
                'Reserva no disponible',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Esta reserva no existe o no pertenece a tu cuenta.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: () => context.go('/reservas'),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Mis reservas'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
