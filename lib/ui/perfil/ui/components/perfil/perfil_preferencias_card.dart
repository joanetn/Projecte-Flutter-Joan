import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class PerfilPreferenciasCard extends StatelessWidget {
  const PerfilPreferenciasCard({
    super.key,
    required this.modoOscuro,
    required this.escalaTexto,
    required this.puedeDisminuir,
    required this.puedeAumentar,
    required this.onCambioModoOscuro,
    required this.onDisminuirEscala,
    required this.onAumentarEscala,
    required this.onCambioEscala,
  });

  final bool modoOscuro;
  final double escalaTexto;
  final bool puedeDisminuir;
  final bool puedeAumentar;
  final ValueChanged<bool> onCambioModoOscuro;
  final VoidCallback onDisminuirEscala;
  final VoidCallback onAumentarEscala;
  final ValueChanged<double> onCambioEscala;

  String _etiquetaEscala(double valor) {
    if (valor <= 0.88) return 'Compacto (85%)';
    if (valor <= 1.05) return 'Normal (100%)';
    if (valor <= 1.18) return 'Grande (115%)';
    return 'Muy grande (130%)';
  }

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(
              Icons.dark_mode_outlined,
              color: AppColores.colorSecundario,
            ),
            title: const Text('Modo oscuro'),
            subtitle: const Text('Ajusta el fondo y el contraste'),
            value: modoOscuro,
            onChanged: onCambioModoOscuro,
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                const Icon(
                  Icons.text_fields,
                  color: AppColores.colorSecundario,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tamaño del texto',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        _etiquetaEscala(escalaTexto),
                        style: TextStyle(
                          fontSize: 13,
                          color: esOscuro
                              ? Colors.white70
                              : AppColores.textoSecundario,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.text_decrease),
                  tooltip: 'Reducir tamaño',
                  onPressed: puedeDisminuir ? onDisminuirEscala : null,
                ),
                IconButton(
                  icon: const Icon(Icons.text_increase),
                  tooltip: 'Aumentar tamaño',
                  onPressed: puedeAumentar ? onAumentarEscala : null,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Slider(
              value: escalaTexto.clamp(0.85, 1.30),
              min: 0.85,
              max: 1.30,
              divisions: 3,
              label: _etiquetaEscala(escalaTexto),
              onChanged: onCambioEscala,
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: esOscuro
                  ? const Color.fromRGBO(35, 40, 42, 1)
                  : AppColores.fondoAlternativo,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color.fromRGBO(218, 215, 205, 0.5),
              ),
            ),
            child: Text(
              'Vista previa: Este texto se ajusta dinámicamente '
              'con la escala elegida (${(escalaTexto * 100).toInt()}%).',
              style: TextStyle(
                fontSize: 14 * escalaTexto,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
