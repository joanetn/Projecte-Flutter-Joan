import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ui/button.dart';

class ReservaDetalleAcciones extends StatelessWidget {
  const ReservaDetalleAcciones({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Boton(
          texto: 'Ver mis reservas',
          icono: Icons.calendar_today_outlined,
          ancho: double.infinity,
          onPressed: () => context.go('/reservas'),
        ),
        const SizedBox(height: 10),
        Boton(
          texto: 'Volver al catálogo',
          tipo: TipoBoton.secundario,
          icono: Icons.home_outlined,
          ancho: double.infinity,
          onPressed: () => context.go('/espacios'),
        ),
      ],
    );
  }
}
