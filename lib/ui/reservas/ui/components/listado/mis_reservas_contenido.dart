import 'package:flutter/material.dart';

import '../../../../../domain/models/reserva.dart';
import '../../../../core/ui/reserva_tarjeta.dart';
import '../../../../core/ui/tema_app.dart';

class MisReservasContenido extends StatelessWidget {
  const MisReservasContenido({
    super.key,
    required this.reservas,
    required this.onRefresh,
  });

  final List<Reserva> reservas;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Tus reservas solicitadas',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Mostrando solo tus reservas activas y confirmadas.',
            style: TextStyle(
              color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
            ),
          ),
          const SizedBox(height: 20),
          if (reservas.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text('Aún no tienes solicitudes de reserva.'),
              ),
            )
          else
            ...reservas.map((reserva) => ReservaTarjeta(reserva: reserva)),
        ],
      ),
    );
  }
}
