import 'package:flutter/material.dart';

import '../../espacios/ui/espacios_screen.dart';
import '../../perfil/ui/perfil_screen.dart';
import '../../reservas/ui/mis_reservas_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.onCerrarSesion,
    required this.modoOscuro,
    required this.escalaTexto,
    required this.onPreferenciasActualizadas,
  });

  final VoidCallback onCerrarSesion;
  final bool modoOscuro;
  final double escalaTexto;
  final void Function(bool modoOscuro, double escalaTexto) onPreferenciasActualizadas;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _indice = 0;

  void _irAMisReservas() {
    setState(() {
      _indice = 1;
    });
  }

  void _cerrarSesion() {
    // Navegamos desde aquí donde el widget sigue montado, no desde LoginScreen
    widget.onCerrarSesion();
  }

  @override
  Widget build(BuildContext context) {
    final pantallas = [
      EspaciosScreen(
        key: const PageStorageKey('pantalla_espacios'),
        onNavegarMisReservas: _irAMisReservas,
      ),
      MisReservasScreen(
        key: const PageStorageKey('pantalla_mis_reservas'),
        onRefreshRequested: () {},
      ),
      PerfilScreen(
        key: const PageStorageKey('pantalla_perfil'),
        onCerrarSesion: _cerrarSesion,
        modoOscuro: widget.modoOscuro,
        escalaTexto: widget.escalaTexto,
        onPreferenciasActualizadas: widget.onPreferenciasActualizadas,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _indice,
        children: pantallas,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (indice) {
          setState(() => _indice = indice);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Principal',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Mis reservas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
