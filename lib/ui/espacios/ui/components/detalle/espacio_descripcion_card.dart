import 'package:flutter/material.dart';

import '../../../../../domain/models/espacio.dart';
import '../../../../core/ui/tema_app.dart';

class EspacioDescripcionCard extends StatelessWidget {
  const EspacioDescripcionCard({super.key, required this.espacio});

  final Espacio espacio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Descripción',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              espacio.descripcion,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.4,
                color: esOscuro ? Colors.white70 : AppColores.textoPrincipal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
