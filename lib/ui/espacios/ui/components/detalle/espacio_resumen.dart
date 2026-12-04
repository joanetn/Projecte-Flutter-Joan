import 'package:flutter/material.dart';

import '../../../../../domain/models/espacio.dart';
import '../../../../core/ui/tema_app.dart';

class EspacioResumen extends StatelessWidget {
  const EspacioResumen({super.key, required this.espacio});

  final Espacio espacio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          espacio.nombre,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(
              Icons.location_on,
              size: 18,
              color: AppColores.colorSecundario,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                espacio.ubicacion,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _BadgeInfo(
              icono: Icons.people,
              texto: 'Hasta ${espacio.aforo} personas',
            ),
            _BadgeInfo(
              icono: Icons.euro,
              texto:
                  '${(espacio.precioHoraCentimos / 100).toStringAsFixed(2)} € / hora',
              esDestacado: true,
            ),
            _BadgeInfo(
              icono: Icons.schedule,
              texto: espacio.horario.split(',').first,
            ),
          ],
        ),
      ],
    );
  }
}

class _BadgeInfo extends StatelessWidget {
  const _BadgeInfo({
    required this.icono,
    required this.texto,
    this.esDestacado = false,
  });

  final IconData icono;
  final String texto;
  final bool esDestacado;

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: esDestacado
            ? AppColores.colorPrincipal.withValues(alpha: 0.12)
            : (esOscuro
                  ? const Color.fromRGBO(50, 55, 58, 1)
                  : AppColores.fondoAlternativo),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: esDestacado
              ? AppColores.colorPrincipal.withValues(alpha: 0.4)
              : const Color.fromRGBO(218, 215, 205, 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icono,
            size: 15,
            color: esDestacado
                ? AppColores.colorPrincipal
                : AppColores.colorSecundario,
          ),
          const SizedBox(width: 6),
          Text(
            texto,
            style: TextStyle(
              fontSize: 12,
              fontWeight: esDestacado ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
