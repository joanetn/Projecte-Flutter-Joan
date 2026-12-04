import 'package:flutter/material.dart';

import '../core/ui/tema_app.dart';

/// Reusable selector widget used in reservation screens.
class Selector extends StatelessWidget {
  const Selector({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.onPressed,
    this.subtitulo,
    super.key,
  });

  final String titulo;
  final String valor;
  final IconData icono;
  final VoidCallback onPressed;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icono, color: AppColores.colorPrincipal),
      title: Text(titulo, style: const TextStyle(fontSize: 13)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valor,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          if (subtitulo != null)
            Text(
              subtitulo!,
              style: const TextStyle(
                fontSize: 12,
                color: AppColores.textoSecundario,
              ),
            ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onPressed,
    );
  }
}
