import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class ReservaTotalCard extends StatelessWidget {
  const ReservaTotalCard({
    super.key,
    required this.totalCentimos,
    required this.moneda,
  });

  final int totalCentimos;
  final String moneda;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total abonado/previsto:',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${(totalCentimos / 100).toStringAsFixed(2)} $moneda',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: esOscuro
                    ? AppColores.colorSecundario
                    : AppColores.colorPrincipal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
