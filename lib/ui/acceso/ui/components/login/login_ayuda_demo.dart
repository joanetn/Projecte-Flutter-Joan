import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class LoginAyudaDemo extends StatelessWidget {
  const LoginAyudaDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Text(
      'Usuarios de prueba: "Usuario Demo" (demo@espacios.local) o los que crees en Registro.',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: esOscuro ? Colors.white60 : AppColores.textoSecundario,
        fontSize: 12,
      ),
    );
  }
}
