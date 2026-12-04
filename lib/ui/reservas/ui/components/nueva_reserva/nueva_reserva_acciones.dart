import 'package:flutter/material.dart';

import '../../../../core/ui/button.dart';

class NuevaReservaAcciones extends StatelessWidget {
  const NuevaReservaAcciones({
    super.key,
    required this.onContinuar,
    required this.onLimpiar,
    required this.onVolver,
  });

  final VoidCallback onContinuar;
  final VoidCallback onLimpiar;
  final VoidCallback onVolver;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Boton(
          texto: 'Continuar a revisión',
          icono: Icons.arrow_forward,
          ancho: double.infinity,
          onPressed: onContinuar,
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
                texto: 'Volver',
                tipo: TipoBoton.secundario,
                icono: Icons.arrow_back,
                onPressed: onVolver,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
