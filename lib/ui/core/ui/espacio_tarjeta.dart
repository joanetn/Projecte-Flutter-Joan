import 'package:flutter/material.dart';

import '../../../domain/models/espacio.dart';
import '../../core/ui/button.dart';
import '../../core/ui/tema_app.dart';

class EspacioTarjeta extends StatelessWidget {
  const EspacioTarjeta({
    super.key,
    required this.espacio,
    required this.onVerDetalle,
  });

  final Espacio espacio;
  final VoidCallback onVerDetalle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 160,
            width: double.infinity,
            child: Image.asset(
              espacio.imagenAsset,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: esOscuro
                      ? AppColores.colorPrincipalOscuro
                      : AppColores.colorPrincipal,
                  child: const Center(
                    child: Icon(
                      Icons.location_city_outlined,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  espacio.nombre,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  espacio.descripcion,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: esOscuro
                        ? Colors.white70
                        : AppColores.textoSecundario,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppColores.colorSecundario,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        espacio.ubicacion,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    const Icon(
                      Icons.people_outline,
                      color: AppColores.colorSecundario,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${espacio.aforo} personas',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${(espacio.precioHoraCentimos / 100).toStringAsFixed(2)} ${espacio.moneda} / h',
                        style: TextStyle(
                          color: esOscuro
                              ? AppColores.colorSecundario
                              : AppColores.colorPrincipal,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Boton(
                      texto: 'Ver detalle',
                      tipo: TipoBoton.secundario,
                      onPressed: onVerDetalle,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
