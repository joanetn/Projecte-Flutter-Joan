import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class RevisionBanner extends StatelessWidget {
  const RevisionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColores.colorSecundario, width: 1.5),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.assignment_outlined,
            color: AppColores.colorSecundario,
            size: 48,
          ),
          const SizedBox(height: 8),
          Text(
            'Revisa los datos antes de confirmar',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Puedes volver atrás a editar sin perder ningún dato antes de confirmar.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}
