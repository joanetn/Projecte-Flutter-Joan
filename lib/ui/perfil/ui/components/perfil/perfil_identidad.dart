import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class PerfilIdentidad extends StatelessWidget {
  const PerfilIdentidad({
    super.key,
    required this.nombre,
    required this.correo,
  });

  final String nombre;
  final String correo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Column(
      children: [
        CircleAvatar(
          radius: 42,
          backgroundColor: AppColores.colorPrincipal,
          child: const Icon(
            Icons.person_outline,
            color: Colors.white,
            size: 44,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          nombre,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
          ),
        ),
        Text(
          correo,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
          ),
        ),
      ],
    );
  }
}
