import 'package:flutter/material.dart';

import '../../../../../domain/models/espacio.dart';
import '../../../../core/ui/tema_app.dart';

class EspacioGaleria extends StatelessWidget {
  const EspacioGaleria({
    super.key,
    required this.espacio,
    required this.indiceActual,
    required this.onCambioIndice,
  });

  final Espacio espacio;
  final int indiceActual;
  final ValueChanged<int> onCambioIndice;

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    final imagenes = espacio.imagenesAssets.isNotEmpty
        ? espacio.imagenesAssets
        : [espacio.imagenAsset];

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            itemCount: imagenes.length,
            onPageChanged: onCambioIndice,
            itemBuilder: (_, index) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  imagenes[index],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) => Container(
                    decoration: BoxDecoration(
                      color: esOscuro
                          ? AppColores.colorPrincipalOscuro
                          : AppColores.colorPrincipal,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.image_outlined,
                          color: Colors.white,
                          size: 48,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Imagen ${index + 1} de ${imagenes.length}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            imagenes.length,
            (index) => Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: indiceActual == index
                    ? AppColores.colorSecundario
                    : AppColores.bordes,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
