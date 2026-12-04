import 'package:flutter/material.dart';

import '../../../../../domain/models/espacio.dart';

class NuevaReservaDatosForm extends StatelessWidget {
  const NuevaReservaDatosForm({
    super.key,
    required this.espacio,
    required this.actividad,
    required this.onActividadChanged,
    required this.asistentesController,
    required this.onAsistentesChanged,
  });

  final Espacio espacio;
  final String actividad;
  final ValueChanged<String> onActividadChanged;
  final TextEditingController asistentesController;
  final ValueChanged<String> onAsistentesChanged;

  String? _validarActividad(String? valor) =>
      valor == null || valor.isEmpty ? 'Selecciona una actividad' : null;

  String? _validarAsistentes(String? valor) {
    final asistentes = int.tryParse(valor ?? '');
    if (asistentes == null || asistentes < 1) {
      return 'Indica un número válido mayor o igual a 1';
    }
    if (asistentes > espacio.aforo) {
      return 'Supera el aforo máximo permitido (${espacio.aforo})';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField<String>(
          value: espacio.actividades.contains(actividad)
              ? actividad
              : (espacio.actividades.isNotEmpty
                    ? espacio.actividades.first
                    : null),
          decoration: const InputDecoration(
            labelText: 'Actividad del espacio *',
            prefixIcon: Icon(Icons.event_available_outlined),
          ),
          items: espacio.actividades
              .map(
                (actividad) =>
                    DropdownMenuItem(value: actividad, child: Text(actividad)),
              )
              .toList(),
          onChanged: (valor) {
            if (valor != null) onActividadChanged(valor);
          },
          validator: _validarActividad,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: asistentesController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Nº de asistentes * (1 a ${espacio.aforo})',
            prefixIcon: const Icon(Icons.people_outline),
            helperText: 'Aforo máximo permitido: ${espacio.aforo}',
          ),
          onChanged: onAsistentesChanged,
          validator: _validarAsistentes,
        ),
      ],
    );
  }
}
