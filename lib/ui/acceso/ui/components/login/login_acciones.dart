import 'package:flutter/material.dart';

import '../../../../core/ui/button.dart';

class LoginAcciones extends StatelessWidget {
  const LoginAcciones({
    super.key,
    required this.onEntrar,
    required this.onLimpiar,
    required this.onCrearCuenta,
    required this.onExplorar,
  });

  final VoidCallback onEntrar;
  final VoidCallback onLimpiar;
  final VoidCallback onCrearCuenta;
  final VoidCallback onExplorar;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Boton(
          texto: 'Entrar',
          icono: Icons.login,
          ancho: double.infinity,
          onPressed: onEntrar,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Boton(
                texto: 'Limpiar',
                tipo: TipoBoton.secundario,
                icono: Icons.cleaning_services_outlined,
                onPressed: onLimpiar,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Boton(
                texto: 'Crear cuenta',
                tipo: TipoBoton.secundario,
                icono: Icons.person_add_outlined,
                onPressed: onCrearCuenta,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Boton(
          texto: 'Explorar espacios',
          tipo: TipoBoton.texto,
          icono: Icons.explore_outlined,
          ancho: double.infinity,
          onPressed: onExplorar,
        ),
      ],
    );
  }
}
