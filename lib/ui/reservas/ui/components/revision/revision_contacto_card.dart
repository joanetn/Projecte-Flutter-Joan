import 'package:flutter/material.dart';

import '../../../../../domain/models/espacio.dart';
import '../../../../core/ui/tema_app.dart';

class RevisionContactoCard extends StatelessWidget {
  const RevisionContactoCard({super.key, required this.espacio});

  final Espacio espacio;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contacto y condiciones del local',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FilaContacto(etiqueta: 'Ubicación:', valor: espacio.ubicacion),
                _FilaContacto(
                  etiqueta: 'Horario general:',
                  valor: espacio.horario,
                ),
                _FilaContacto(
                  etiqueta: 'Condiciones:',
                  valor: espacio.condicionesUso,
                ),
                const SizedBox(height: 6),
                const Row(
                  children: [
                    Icon(
                      Icons.contact_mail_outlined,
                      size: 16,
                      color: AppColores.colorSecundario,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Soporte y dudas: administracion@espacios.local',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColores.textoSecundario,
                        ),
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

class _FilaContacto extends StatelessWidget {
  const _FilaContacto({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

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
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }
}
