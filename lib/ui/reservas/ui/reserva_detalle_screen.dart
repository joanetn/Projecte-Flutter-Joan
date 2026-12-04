import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/reserva.dart';
import 'components/detalle/reserva_confirmacion_banner.dart';
import 'components/detalle/reserva_detalle_acciones.dart';
import 'components/detalle/reserva_estado_badge.dart';
import 'components/detalle/reserva_informacion_card.dart';
import 'components/detalle/reserva_servicios_card.dart';
import 'components/detalle/reserva_total_card.dart';

/// Pantalla de detalle para /reservas/:id
class ReservaDetalleScreen extends StatelessWidget {
  const ReservaDetalleScreen({
    super.key,
    required this.reserva,
    this.recienConfirmada = false,
  });

  final Reserva reserva;
  final bool recienConfirmada;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // Al pulsar atrás desde la reserva confirmada, vuelve a Mis reservas
        // evitando volver a la revisión o repetir el envío.
        context.go('/reservas');
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => context.go('/reservas')),
          title: Text(
            recienConfirmada ? 'Reserva confirmada' : reserva.espacio.nombre,
          ),
          actions: [ReservaEstadoBadge(estado: reserva.estado)],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (recienConfirmada) ...[
              const ReservaConfirmacionBanner(),
              const SizedBox(height: 16),
            ],
            ReservaInformacionCard(reserva: reserva),
            const SizedBox(height: 16),
            if (reserva.servicios.isNotEmpty) ...[
              ReservaServiciosCard(servicios: reserva.servicios),
              const SizedBox(height: 16),
            ],
            ReservaTotalCard(
              totalCentimos: reserva.precioTotalCentimos,
              moneda: reserva.moneda,
            ),
            const SizedBox(height: 24),
            const ReservaDetalleAcciones(),
          ],
        ),
      ),
    );
  }
}
