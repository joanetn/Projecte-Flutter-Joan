import 'package:flutter/material.dart';

import '../../../../core/ui/button.dart';

class RevisionAcciones extends StatelessWidget {
  const RevisionAcciones({
    super.key,
    required this.guardando,
    required this.onConfirmar,
    required this.onVolver,
  });

  final bool guardando;
  final VoidCallback onConfirmar;
  final VoidCallback onVolver;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Boton(
          texto: guardando ? 'Confirmando reserva...' : 'Confirmar reserva',
          icono: Icons.check_circle_outline,
          ancho: double.infinity,
          onPressed: guardando ? () {} : onConfirmar,
        ),
        const SizedBox(height: 10),
        Boton(
          texto: 'Volver a editar',
          tipo: TipoBoton.secundario,
          icono: Icons.edit_outlined,
          ancho: double.infinity,
          onPressed: onVolver,
        ),
      ],
    );
  }
}
