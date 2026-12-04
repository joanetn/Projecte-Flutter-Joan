import 'package:flutter/material.dart';

import '../../../../../domain/models/espacio.dart';
import '../../../../core/ui/tema_app.dart';

class NuevaReservaEncabezado extends StatelessWidget {
  const NuevaReservaEncabezado({
    super.key,
    required this.espacio,
    required this.horaApertura,
    required this.horaCierre,
  });

  final Espacio espacio;
  final String horaApertura;
  final String horaCierre;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          espacio.nombre,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${espacio.ubicacion} · Horario permitido: $horaApertura:00 a $horaCierre:00 · '
          'Tarifa: ${(espacio.precioHoraCentimos / 100).toStringAsFixed(2)} EUR/hora',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
          ),
        ),
      ],
    );
  }
}
