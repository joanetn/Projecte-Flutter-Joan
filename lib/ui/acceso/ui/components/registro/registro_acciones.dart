import 'package:flutter/material.dart';

import '../../../../core/ui/button.dart';

class RegistroAcciones extends StatelessWidget {
  const RegistroAcciones({
    super.key,
    required this.onRegistrar,
    required this.onVolver,
  });

  final VoidCallback onRegistrar;
  final VoidCallback onVolver;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Boton(
          texto: 'Crear cuenta',
          icono: Icons.person_add_alt_1,
          ancho: double.infinity,
          onPressed: onRegistrar,
        ),
        const SizedBox(height: 12),
        Boton(
          texto: 'Ya tengo una cuenta',
          tipo: TipoBoton.texto,
          onPressed: onVolver,
        ),
      ],
    );
  }
}
