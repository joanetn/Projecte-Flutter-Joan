import 'package:flutter/material.dart';

import '../../../../components/selector.dart';

class NuevaReservaHorarioCard extends StatelessWidget {
  const NuevaReservaHorarioCard({
    super.key,
    required this.fecha,
    required this.horaInicio,
    required this.horaFin,
    required this.duracionHoras,
    required this.onSeleccionarFecha,
    required this.onSeleccionarHoraInicio,
    required this.onSeleccionarHoraFin,
  });

  final String fecha;
  final String horaInicio;
  final String horaFin;
  final int duracionHoras;
  final VoidCallback onSeleccionarFecha;
  final VoidCallback onSeleccionarHoraInicio;
  final VoidCallback onSeleccionarHoraFin;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Selector(
            titulo: 'Fecha de la reserva (mismo día)',
            valor: fecha,
            icono: Icons.calendar_month_outlined,
            onPressed: onSeleccionarFecha,
          ),
          const Divider(height: 1),
          Selector(
            titulo: 'Hora de inicio (en punto)',
            valor: horaInicio,
            icono: Icons.access_time_outlined,
            onPressed: onSeleccionarHoraInicio,
          ),
          const Divider(height: 1),
          Selector(
            titulo: 'Hora de fin (en punto, posterior)',
            valor: horaFin,
            subtitulo:
                'Duración: $duracionHoras hora${duracionHoras == 1 ? '' : 's'}',
            icono: Icons.timelapse_outlined,
            onPressed: onSeleccionarHoraFin,
          ),
        ],
      ),
    );
  }
}
