import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class CatalogoCabecera extends StatelessWidget {
  const CatalogoCabecera({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Espacios disponibles',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Selecciona un espacio para ver detalles, disponibilidad y reservar.',
          style: TextStyle(
            color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
          ),
        ),
      ],
    );
  }
}
