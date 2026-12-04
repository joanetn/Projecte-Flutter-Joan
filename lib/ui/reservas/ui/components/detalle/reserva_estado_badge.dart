import 'package:flutter/material.dart';

import '../../../../../domain/models/reserva.dart';
import '../../../../core/ui/tema_app.dart';

class ReservaEstadoBadge extends StatelessWidget {
  const ReservaEstadoBadge({super.key, required this.estado});

  final EstadoReserva estado;

  @override
  Widget build(BuildContext context) {
    final (texto, color) = switch (estado) {
      EstadoReserva.confirmada => ('Confirmada', AppColores.exito),
      EstadoReserva.pendiente => ('Pendiente', AppColores.colorSecundario),
      EstadoReserva.cancelada => ('Cancelada', AppColores.error),
    };

    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }
}
