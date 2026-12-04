import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class ReservaConfirmacionBanner extends StatelessWidget {
  const ReservaConfirmacionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(115, 155, 139, 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColores.exito, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColores.exito, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reserva confirmada',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: esOscuro
                        ? Colors.white
                        : AppColores.colorPrincipalOscuro,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Tu solicitud ha quedado guardada con éxito en tu cuenta.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColores.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
