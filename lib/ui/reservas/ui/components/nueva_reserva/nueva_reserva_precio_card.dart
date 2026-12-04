import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class NuevaReservaPrecioCard extends StatelessWidget {
  const NuevaReservaPrecioCard({
    super.key,
    required this.duracionHoras,
    required this.precioHoraCentimos,
    required this.precioBaseCentimos,
    required this.cantidadExtras,
    required this.precioExtrasCentimos,
    required this.precioTotalCentimos,
  });

  final int duracionHoras;
  final int precioHoraCentimos;
  final int precioBaseCentimos;
  final int cantidadExtras;
  final int precioExtrasCentimos;
  final int precioTotalCentimos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Card(
      color: esOscuro
          ? const Color.fromRGBO(45, 50, 52, 1)
          : AppColores.fondoAlternativo,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tarifa base (${duracionHoras}h × '
                  '${(precioHoraCentimos / 100).toStringAsFixed(2)} EUR):',
                ),
                Text(
                  '${(precioBaseCentimos / 100).toStringAsFixed(2)} EUR',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            if (precioExtrasCentimos > 0) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Extras seleccionados ($cantidadExtras):'),
                  Text(
                    '+ ${(precioExtrasCentimos / 100).toStringAsFixed(2)} EUR',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total estimado:',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${(precioTotalCentimos / 100).toStringAsFixed(2)} EUR',
                  style: TextStyle(
                    color: esOscuro
                        ? AppColores.colorSecundario
                        : AppColores.colorPrincipal,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
