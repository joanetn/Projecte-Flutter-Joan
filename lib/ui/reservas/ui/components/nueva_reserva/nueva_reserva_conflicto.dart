import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class NuevaReservaConflicto extends StatelessWidget {
  const NuevaReservaConflicto({super.key, required this.descripcion});

  final String descripcion;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColores.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColores.error, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColores.error),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Franja ocupada por otra reserva:',
                  style: TextStyle(
                    color: AppColores.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  descripcion,
                  style: const TextStyle(color: AppColores.error, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
