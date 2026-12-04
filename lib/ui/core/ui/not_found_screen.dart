import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'tema_app.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, this.ruta});

  final String? ruta;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 72, color: AppColores.error),
              const SizedBox(height: 20),
              Text(
                'Página no encontrada',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (ruta != null) ...[
                const SizedBox(height: 8),
                Text(
                  'La ruta "$ruta" no existe.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColores.textoSecundario),
                ),
              ],
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: () => context.go('/espacios'),
                icon: const Icon(Icons.home_outlined),
                label: const Text('Ir al inicio'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
