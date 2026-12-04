import 'package:flutter/material.dart';

import '../../../../../domain/models/reserva.dart';
import '../../../../core/ui/tema_app.dart';

class RevisionDatosCard extends StatelessWidget {
  const RevisionDatosCard({
    super.key,
    required this.reserva,
    required this.duracionHoras,
  });

  final Reserva reserva;
  final int duracionHoras;

  String _formatFecha(DateTime fecha) =>
      '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

  @override
  Widget build(BuildContext context) {
    final espacio = reserva.espacio;

    return _SeccionRevision(
      titulo: 'Detalles de la reserva',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FilaRevision(
            etiqueta: 'Espacio:',
            valor: espacio.nombre,
            destacado: true,
          ),
          _FilaRevision(etiqueta: 'Ubicación:', valor: espacio.ubicacion),
          _FilaRevision(etiqueta: 'Actividad:', valor: reserva.actividad),
          _FilaRevision(
            etiqueta: 'Asistentes:',
            valor:
                '${reserva.asistentes} personas (aforo máx. ${espacio.aforo})',
          ),
          const Divider(height: 20),
          _FilaRevision(
            etiqueta: 'Fecha:',
            valor: _formatFecha(reserva.inicio),
          ),
          _FilaRevision(
            etiqueta: 'Horario:',
            valor:
                '${reserva.inicio.hour.toString().padLeft(2, '0')}:00 a ${reserva.fin.hour.toString().padLeft(2, '0')}:00',
          ),
          _FilaRevision(
            etiqueta: 'Duración:',
            valor:
                '$duracionHoras hora${duracionHoras == 1 ? '' : 's'} exacta${duracionHoras == 1 ? '' : 's'}',
          ),
        ],
      ),
    );
  }
}

class _SeccionRevision extends StatelessWidget {
  const _SeccionRevision({required this.titulo, required this.child});

  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ],
    );
  }
}

class _FilaRevision extends StatelessWidget {
  const _FilaRevision({
    required this.etiqueta,
    required this.valor,
    this.destacado = false,
  });

  final String etiqueta;
  final String valor;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              etiqueta,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColores.textoSecundario,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: TextStyle(
                fontWeight: destacado ? FontWeight.bold : FontWeight.normal,
                fontSize: destacado ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
