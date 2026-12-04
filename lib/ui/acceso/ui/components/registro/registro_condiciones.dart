import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class RegistroCondiciones extends StatelessWidget {
  const RegistroCondiciones({
    super.key,
    required this.aceptaCondiciones,
    required this.mostrarError,
    required this.onChanged,
  });

  final bool aceptaCondiciones;
  final bool mostrarError;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: aceptaCondiciones,
          onChanged: onChanged,
          title: const Text(
            'Acepto las condiciones de uso y la política de privacidad *',
            style: TextStyle(fontSize: 14),
          ),
        ),
        if (mostrarError)
          const Padding(
            padding: EdgeInsets.only(left: 12, bottom: 8),
            child: Text(
              'Debes aceptar las condiciones para registrarte',
              style: TextStyle(color: AppColores.error, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
