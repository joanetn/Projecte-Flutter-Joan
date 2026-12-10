import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class EspacioOpinionesCard extends StatelessWidget {
  const EspacioOpinionesCard({
    super.key,
    required this.opiniones,
    required this.puedeOpinar,
    required this.mensajeRestriccion,
    required this.onNuevaOpinion,
  });

  final List<String> opiniones;
  final bool puedeOpinar;
  final String? mensajeRestriccion;
  final VoidCallback onNuevaOpinion;

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Opiniones (${opiniones.length})',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: puedeOpinar ? onNuevaOpinion : null,
                  icon: const Icon(Icons.rate_review_outlined, size: 18),
                  label: const Text('Escribir opinión'),
                ),
              ],
            ),
            if (mensajeRestriccion != null) ...[
              const SizedBox(height: 8),
              Text(
                mensajeRestriccion!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            if (opiniones.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Aún no hay opiniones. ¡Sé el primero en compartir tu experiencia!',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              )
            else
              ...opiniones.map(
                (opinion) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: esOscuro
                        ? const Color.fromRGBO(45, 50, 52, 1)
                        : AppColores.fondoPrincipal,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.format_quote,
                        size: 18,
                        color: AppColores.colorSecundario,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          opinion,
                          style: const TextStyle(
                            fontStyle: FontStyle.italic,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
