import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:projecte_flutter/ui/core/ui/main_shell_screen.dart';

void main() {
  testWidgets('Principal vuelve al catálogo raíz y no restaura el formulario', (
    tester,
  ) async {
    final modoOscuroNotifier = ValueNotifier(false);
    final escalaTextoNotifier = ValueNotifier(1.0);
    final router = GoRouter(
      initialLocation: '/espacios',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => MainShellScreen(
            navigationShell: navigationShell,
            modoOscuroNotifier: modoOscuroNotifier,
            escalaTextoNotifier: escalaTextoNotifier,
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/espacios',
                  builder: (context, state) => const Text('Catálogo'),
                  routes: [
                    GoRoute(
                      path: 'editar',
                      builder: (context, state) => const Text('Formulario'),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/reservas',
                  builder: (context, state) => const Text('Reservas'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/perfil',
                  builder: (context, state) => const Text('Perfil'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(() {
      router.dispose();
      modoOscuroNotifier.dispose();
      escalaTextoNotifier.dispose();
    });

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.go('/espacios/editar');
    await tester.pumpAndSettle();
    expect(find.text('Formulario'), findsOneWidget);

    await tester.tap(find.text('Mis reservas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Principal'));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/espacios');
    expect(find.text('Catálogo'), findsOneWidget);
  });
}
