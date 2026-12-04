import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class CatalogoBusqueda extends StatelessWidget {
  const CatalogoBusqueda({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onLimpiar,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onLimpiar;

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: 'Buscar por nombre, ubicación o actividad...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(icon: const Icon(Icons.clear), onPressed: onLimpiar)
            : null,
        filled: true,
        fillColor: esOscuro
            ? const Color.fromRGBO(50, 55, 58, 1)
            : AppColores.superficieBlanca,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: esOscuro ? Colors.transparent : AppColores.bordes,
          ),
        ),
      ),
      onChanged: onChanged,
    );
  }
}
