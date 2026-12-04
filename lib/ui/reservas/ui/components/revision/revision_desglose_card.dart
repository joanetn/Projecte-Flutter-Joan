import 'package:flutter/material.dart';

import '../../../../../domain/models/reserva.dart';
import '../../../../core/ui/tema_app.dart';

class RevisionDesgloseCard extends StatelessWidget {
  const RevisionDesgloseCard({
    super.key,
    required this.reserva,
    required this.duracionHoras,
    required this.precioBaseCentimos,
    required this.precioExtrasCentimos,
  });

  final Reserva reserva;
  final int duracionHoras;
  final int precioBaseCentimos;
  final int precioExtrasCentimos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;
    final espacio = reserva.espacio;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Desglose económico',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _FilaPrecio(
                  concepto:
                      'Tarifa por hora (${(espacio.precioHoraCentimos / 100).toStringAsFixed(2)} EUR × $duracionHoras h):',
                  importe:
                      '${(precioBaseCentimos / 100).toStringAsFixed(2)} EUR',
                ),
                if (reserva.servicios.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...reserva.servicios.map(
                    (servicio) => _FilaPrecio(
                      concepto: 'Extra: $servicio (pago único)',
                      importe: 'Incluido en extras',
                      secundario: true,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _FilaPrecio(
                    concepto: 'Total extras seleccionados:',
                    importe:
                        '${(precioExtrasCentimos / 100).toStringAsFixed(2)} EUR',
                  ),
                ],
                const Divider(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total a abonar:',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${(reserva.precioTotalCentimos / 100).toStringAsFixed(2)} EUR',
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FilaPrecio extends StatelessWidget {
  const _FilaPrecio({
    required this.concepto,
    required this.importe,
    this.secundario = false,
  });

  final String concepto;
  final String importe;
  final bool secundario;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              concepto,
              style: TextStyle(
                fontSize: secundario ? 12 : 14,
                color: secundario ? AppColores.textoSecundario : null,
              ),
            ),
          ),
          Text(
            importe,
            style: TextStyle(
              fontSize: secundario ? 12 : 14,
              fontWeight: secundario ? FontWeight.normal : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
