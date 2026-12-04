import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class MensajeFormulario extends StatelessWidget {
  const MensajeFormulario({
    super.key,
    required this.mensaje,
    this.esError = false,
  });

  final String mensaje;
  final bool esError;

  @override
  Widget build(BuildContext context) {
    final color = esError ? AppColores.error : AppColores.exito;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(
            esError ? Icons.error_outline : Icons.check_circle_outline,
            color: color,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              mensaje,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
