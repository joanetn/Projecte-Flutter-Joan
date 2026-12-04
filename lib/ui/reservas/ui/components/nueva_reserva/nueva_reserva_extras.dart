import 'package:flutter/material.dart';

import '../../../../../domain/models/espacio.dart';

class NuevaReservaExtras extends StatelessWidget {
  const NuevaReservaExtras({
    super.key,
    required this.espacio,
    required this.extrasSeleccionados,
    required this.onToggle,
  });

  final Espacio espacio;
  final Set<String> extrasSeleccionados;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Extras disponibles del espacio',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (espacio.serviciosDisponibles.isEmpty)
          const Text('No hay extras disponibles para este espacio.')
        else
          ...espacio.serviciosDisponibles.map(
            (servicio) => CheckboxListTile(
              value: extrasSeleccionados.contains(servicio.id),
              title: Text(servicio.nombre),
              subtitle: Text(
                '${servicio.descripcion} (+${(servicio.precioCentimos / 100).toStringAsFixed(2)} EUR cobro único)',
              ),
              onChanged: (_) => onToggle(servicio.id),
            ),
          ),
      ],
    );
  }
}
