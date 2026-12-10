import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/reserva.dart';
import '../../core/ui/tema_app.dart';

class ReservaTarjeta extends StatelessWidget {
  const ReservaTarjeta({super.key, required this.reserva});

  final Reserva reserva;

  String _formatFecha(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    final (estadoTexto, estadoColor) = switch (reserva.estado) {
      EstadoReserva.confirmada => ('Confirmada', AppColores.exito),
      EstadoReserva.pendiente => ('Pendiente', AppColores.colorSecundario),
      EstadoReserva.cancelada => ('Cancelada', AppColores.error),
    };

    final esMismoDia =
        reserva.inicio.year == reserva.fin.year &&
        reserva.inicio.month == reserva.fin.month &&
        reserva.inicio.day == reserva.fin.day;

    final fechaTexto = esMismoDia
        ? '${_formatFecha(reserva.inicio)} · ${reserva.inicio.hour.toString().padLeft(2, '0')}:00 - ${reserva.fin.hour.toString().padLeft(2, '0')}:00'
        : '${_formatFecha(reserva.inicio)} al ${_formatFecha(reserva.fin)} · ${reserva.inicio.hour.toString().padLeft(2, '0')}:00 - ${reserva.fin.hour.toString().padLeft(2, '0')}:00';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.go('/reservas/${reserva.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      reserva.espacio.nombre,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: estadoColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: estadoColor, width: 1),
                    ),
                    child: Text(
                      estadoTexto,
                      style: TextStyle(
                        color: estadoColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                reserva.actividad,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: AppColores.colorSecundario,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(fechaTexto, style: theme.textTheme.bodySmall),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.people_outline,
                    size: 16,
                    color: AppColores.colorSecundario,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${reserva.asistentes} asistentes',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              if (reserva.servicios.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: reserva.servicios.map((s) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: esOscuro
                            ? const Color.fromRGBO(60, 65, 68, 1)
                            : AppColores.fondoAlternativo,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '+ $s',
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total abonado/previsto:',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    '${(reserva.precioTotalCentimos / 100).toStringAsFixed(2)} ${reserva.moneda}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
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
    );
  }
}
