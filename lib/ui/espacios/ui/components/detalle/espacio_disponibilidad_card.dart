import 'package:flutter/material.dart';

import '../../../../../domain/models/espacio.dart';
import '../../../../core/ui/tema_app.dart';

class EspacioDisponibilidadCard extends StatelessWidget {
  const EspacioDisponibilidadCard({super.key, required this.espacio});

  final Espacio espacio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_month,
                  color: AppColores.colorPrincipal,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Disponibilidad semanal',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Horarios de apertura por día de la semana:',
              style: TextStyle(
                fontSize: 13,
                color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
              ),
            ),
            const SizedBox(height: 12),
            ...espacio.disponibilidad.map((linea) {
              final partes = linea.split(':');
              final dia = partes.first.trim();
              final horario = partes.length > 1
                  ? partes.sublist(1).join(':').trim()
                  : '';
              final estaCerrado = horario.toLowerCase().contains('cerrado');

              return _FilaDisponibilidad(
                dia: dia,
                horario: horario,
                estaCerrado: estaCerrado,
                esOscuro: esOscuro,
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _FilaDisponibilidad extends StatelessWidget {
  const _FilaDisponibilidad({
    required this.dia,
    required this.horario,
    required this.estaCerrado,
    required this.esOscuro,
  });

  final String dia;
  final String horario;
  final bool estaCerrado;
  final bool esOscuro;

  @override
  Widget build(BuildContext context) {
    final colorCierre = Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: estaCerrado
            ? (esOscuro
                  ? colorCierre.withValues(alpha: 0.08)
                  : colorCierre.withValues(alpha: 0.05))
            : (esOscuro
                  ? const Color.fromRGBO(45, 50, 52, 1)
                  : AppColores.fondoPrincipal),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: estaCerrado
              ? colorCierre.withValues(alpha: 0.3)
              : const Color.fromRGBO(218, 215, 205, 0.4),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(dia, style: const TextStyle(fontWeight: FontWeight.w600)),
          Row(
            children: [
              Icon(
                estaCerrado
                    ? Icons.cancel_outlined
                    : Icons.check_circle_outline,
                size: 16,
                color: estaCerrado ? colorCierre : AppColores.exito,
              ),
              const SizedBox(width: 6),
              Text(
                horario,
                style: TextStyle(
                  fontWeight: estaCerrado ? FontWeight.bold : FontWeight.normal,
                  color: estaCerrado
                      ? colorCierre
                      : (esOscuro ? Colors.white : AppColores.textoPrincipal),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
