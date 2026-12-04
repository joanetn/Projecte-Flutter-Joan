import 'package:flutter/material.dart';

import '../../../../../domain/models/espacio.dart';
import '../../../../core/ui/tema_app.dart';

class EspacioCondicionesCard extends StatelessWidget {
  const EspacioCondicionesCard({super.key, required this.espacio});

  final Espacio espacio;

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Card(
      color: esOscuro
          ? const Color.fromRGBO(40, 44, 46, 1)
          : const Color.fromRGBO(245, 243, 238, 1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline,
              color: AppColores.colorSecundario,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Condiciones y normas de uso',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    espacio.condicionesUso,
                    style: TextStyle(
                      fontSize: 13,
                      color: esOscuro
                          ? Colors.white70
                          : AppColores.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
