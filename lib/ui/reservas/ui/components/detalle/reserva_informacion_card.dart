import 'package:flutter/material.dart';

import '../../../../../domain/models/reserva.dart';
import '../../../../core/ui/tema_app.dart';

class ReservaInformacionCard extends StatelessWidget {
  const ReservaInformacionCard({super.key, required this.reserva});

  final Reserva reserva;

  String _formatFecha(DateTime fecha) =>
      '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

  @override
  Widget build(BuildContext context) {
    final mismoDia =
        reserva.inicio.year == reserva.fin.year &&
        reserva.inicio.month == reserva.fin.month &&
        reserva.inicio.day == reserva.fin.day;
    final fecha = mismoDia
        ? _formatFecha(reserva.inicio)
        : '${_formatFecha(reserva.inicio)} al ${_formatFecha(reserva.fin)}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información de la reserva',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 20),
            _FilaDetalle(etiqueta: 'Espacio', valor: reserva.espacio.nombre),
            _FilaDetalle(
              etiqueta: 'Ubicación',
              valor: reserva.espacio.ubicacion,
            ),
            _FilaDetalle(etiqueta: 'Actividad', valor: reserva.actividad),
            _FilaDetalle(
              etiqueta: 'Asistentes',
              valor: '${reserva.asistentes} personas',
            ),
            _FilaDetalle(etiqueta: mismoDia ? 'Fecha' : 'Fechas', valor: fecha),
            _FilaDetalle(
              etiqueta: 'Horario',
              valor:
                  '${reserva.inicio.hour.toString().padLeft(2, '0')}:00 – ${reserva.fin.hour.toString().padLeft(2, '0')}:00',
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaDetalle extends StatelessWidget {
  const _FilaDetalle({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              etiqueta,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
              ),
            ),
          ),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }
}
