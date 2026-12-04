import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'components/navigation/main_navigation_bar.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({
    super.key,
    required this.navigationShell,
    required this.modoOscuroNotifier,
    required this.escalaTextoNotifier,
  });

  final StatefulNavigationShell navigationShell;
  final ValueNotifier<bool> modoOscuroNotifier;
  final ValueNotifier<double> escalaTextoNotifier;

  void _irARama(int indice) {
    navigationShell.goBranch(
      indice,
      // Si ya estamos en esa rama, vuelve a la raíz de la misma
      initialLocation: indice == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: MainNavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _irARama,
      ),
    );
  }
}
