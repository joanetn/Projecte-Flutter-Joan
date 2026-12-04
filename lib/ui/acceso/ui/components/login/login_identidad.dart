import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class LoginIdentidad extends StatelessWidget {
  const LoginIdentidad({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Column(
      children: [
        const SizedBox(height: 24),
        Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: esOscuro
                  ? AppColores.colorPrincipalOscuro
                  : AppColores.colorPrincipal,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.meeting_room_outlined,
              color: Colors.white,
              size: 42,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Acceso a Espacios',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Identifícate con tu nombre y correo para gestionar reservas.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
