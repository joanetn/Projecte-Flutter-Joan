import 'package:flutter/material.dart';

import '../../../../core/ui/button.dart';
import '../../../../core/ui/tema_app.dart';

class EspacioBarraReserva extends StatelessWidget {
  const EspacioBarraReserva({
    super.key,
    required this.precioHoraCentimos,
    required this.onReservar,
  });

  final int precioHoraCentimos;
  final VoidCallback onReservar;

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: esOscuro ? const Color.fromRGBO(35, 40, 42, 1) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Precio desde',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColores.textoSecundario,
                  ),
                ),
                Text(
                  '${(precioHoraCentimos / 100).toStringAsFixed(2)} €/h',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: esOscuro
                        ? AppColores.colorSecundario
                        : AppColores.colorPrincipal,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Boton(
                texto: 'Reservar espacio',
                icono: Icons.calendar_month,
                onPressed: onReservar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
