import 'package:flutter/material.dart';

import '../../../domain/models/espacio.dart';
import '../../core/app_contenedor.dart';
import '../../core/ui/button.dart';
import '../../core/ui/tema_app.dart';
import '../viewmodel/espacio_detalle_viewmodel.dart';
import '../../reservas/ui/nueva_reserva_screen.dart';

class EspacioDetalleScreen extends StatefulWidget {
  const EspacioDetalleScreen({
    super.key,
    required this.espacio,
    this.onNavegarMisReservas,
  });

  final Espacio espacio;
  final VoidCallback? onNavegarMisReservas;

  @override
  State<EspacioDetalleScreen> createState() => _EspacioDetalleScreenState();
}

class _EspacioDetalleScreenState extends State<EspacioDetalleScreen> {
  late final EspacioDetalleViewModel _viewModel;
  final _opinionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = EspacioDetalleViewModel(
      espacioInicial: widget.espacio,
      repository: AppContenedor.instancia.espaciosRepository,
    );
  }

  @override
  void dispose() {
    _opinionController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _irANuevaReserva(Espacio espacio) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NuevaReservaScreen(
          espacio: espacio,
          onReservaCompletada: () {
            widget.onNavegarMisReservas?.call();
          },
        ),
      ),
    );
  }

  void _mostrarDialogoNuevaOpinion() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Añadir opinión'),
          content: TextField(
            controller: _opinionController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Comparte tu experiencia en este espacio...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            Boton(
              texto: 'Publicar',
              onPressed: () {
                if (_opinionController.text.trim().isNotEmpty) {
                  _viewModel.agregarOpinion(_opinionController.text.trim());
                  _opinionController.clear();
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Opinión añadida correctamente.'),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final espacio = _viewModel.espacio;

        return Scaffold(
          appBar: AppBar(
            title: Text(espacio.nombre),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              // 1. Galería de imágenes
              _GaleriaConIndicador(
                espacio: espacio,
                indiceActual: _viewModel.indiceImagen,
                onCambioIndice: _viewModel.cambiarIndiceImagen,
              ),
              const SizedBox(height: 16),

              // 2. Encabezado principal: Nombre, Ubicación y Badges
              Text(
                espacio.nombre,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 18,
                    color: AppColores.colorSecundario,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      espacio.ubicacion,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Badges destacados
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _BadgeInfo(
                    icono: Icons.people,
                    texto: 'Hasta ${espacio.aforo} personas',
                  ),
                  _BadgeInfo(
                    icono: Icons.euro,
                    texto: '${(espacio.precioHoraCentimos / 100).toStringAsFixed(2)} € / hora',
                    esDestacado: true,
                  ),
                  _BadgeInfo(
                    icono: Icons.schedule,
                    texto: espacio.horario.split(',').first,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Descripción
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Descripción',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        espacio.descripcion,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.4,
                          color: esOscuro ? Colors.white70 : AppColores.textoPrincipal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 3. Equipamiento y Actividades agrupados
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Equipamiento y Actividades',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Equipamiento incluido:',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: espacio.equipamiento
                            .map((item) => Chip(
                                  avatar: const Icon(Icons.check, size: 16),
                                  label: Text(item),
                                  visualDensity: VisualDensity.compact,
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Actividades recomendadas:',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: espacio.actividades
                            .map((act) => Chip(
                                  label: Text(act),
                                  backgroundColor: esOscuro
                                      ? const Color.fromRGBO(55, 60, 63, 1)
                                      : AppColores.fondoAlternativo,
                                  visualDensity: VisualDensity.compact,
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 4. Disponibilidad Semanal en cuadrícula compacta y visual
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_month,
                              color: AppColores.colorPrincipal, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Disponibilidad semanal',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Horarios de apertura por día de la semana:',
                        style: TextStyle(
                          fontSize: 13,
                          color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...espacio.disponibilidad.map((linea) {
                        final partes = linea.split(':');
                        final dia = partes.first.trim();
                        final horario = partes.length > 1
                            ? partes.sublist(1).join(':').trim()
                            : '';
                        final estaCerrado = horario.toLowerCase().contains('cerrado');

                        return Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: estaCerrado
                                ? (esOscuro
                                    ? Colors.red.withOpacity(0.08)
                                    : Colors.red.withOpacity(0.05))
                                : (esOscuro
                                    ? const Color.fromRGBO(45, 50, 52, 1)
                                    : AppColores.fondoPrincipal),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: estaCerrado
                                  ? Colors.red.withOpacity(0.3)
                                  : const Color.fromRGBO(218, 215, 205, 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                dia,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Row(
                                children: [
                                  Icon(
                                    estaCerrado ? Icons.cancel_outlined : Icons.check_circle_outline,
                                    size: 16,
                                    color: estaCerrado ? Colors.red : AppColores.exito,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    horario,
                                    style: TextStyle(
                                      fontWeight: estaCerrado ? FontWeight.bold : FontWeight.normal,
                                      color: estaCerrado
                                          ? Colors.red
                                          : (esOscuro ? Colors.white : AppColores.textoPrincipal),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 5. Servicios adicionales
              if (espacio.serviciosDisponibles.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Servicios adicionales opcionales',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...espacio.serviciosDisponibles.map((servicio) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.add_circle_outline,
                                    color: AppColores.colorSecundario,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          servicio.nombre,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          servicio.descripcion,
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
                                  Text(
                                    '+${(servicio.precioCentimos / 100).toStringAsFixed(2)} €',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColores.colorPrincipal,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // 6. Condiciones y normas de uso
              Card(
                color: esOscuro
                    ? const Color.fromRGBO(40, 44, 46, 1)
                    : const Color.fromRGBO(245, 243, 238, 1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColores.colorSecundario,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Condiciones y normas de uso',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              espacio.condicionesUso,
                              style: TextStyle(
                                fontSize: 13,
                                color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 7. Opiniones de usuarios
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Opiniones (${espacio.opiniones.length})',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _mostrarDialogoNuevaOpinion,
                            icon: const Icon(Icons.rate_review_outlined, size: 18),
                            label: const Text('Escribir opinión'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (espacio.opiniones.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Aún no hay opiniones. ¡Sé el primero en compartir tu experiencia!',
                            style: TextStyle(fontStyle: FontStyle.italic),
                          ),
                        )
                      else
                        ...espacio.opiniones.map((op) => Container(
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
                                      op,
                                      style: const TextStyle(
                                        fontStyle: FontStyle.italic,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Barra inferior fija con el botón de reserva
          bottomNavigationBar: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: esOscuro
                  ? const Color.fromRGBO(35, 40, 42, 1)
                  : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  offset: const Offset(0, -2),
                  blurRadius: 8,
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Precio desde',
                        style: TextStyle(fontSize: 11, color: AppColores.textoSecundario),
                      ),
                      Text(
                        '${(espacio.precioHoraCentimos / 100).toStringAsFixed(2)} €/h',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: esOscuro ? AppColores.colorSecundario : AppColores.colorPrincipal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Boton(
                      texto: 'Reservar espacio',
                      icono: Icons.calendar_month,
                      onPressed: () => _irANuevaReserva(espacio),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BadgeInfo extends StatelessWidget {
  const _BadgeInfo({
    required this.icono,
    required this.texto,
    this.esDestacado = false,
  });

  final IconData icono;
  final String texto;
  final bool esDestacado;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: esDestacado
            ? AppColores.colorPrincipal.withOpacity(0.12)
            : (esOscuro ? const Color.fromRGBO(50, 55, 58, 1) : AppColores.fondoAlternativo),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: esDestacado
              ? AppColores.colorPrincipal.withOpacity(0.4)
              : const Color.fromRGBO(218, 215, 205, 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icono,
            size: 15,
            color: esDestacado
                ? AppColores.colorPrincipal
                : AppColores.colorSecundario,
          ),
          const SizedBox(width: 6),
          Text(
            texto,
            style: TextStyle(
              fontSize: 12,
              fontWeight: esDestacado ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _GaleriaConIndicador extends StatelessWidget {
  const _GaleriaConIndicador({
    required this.espacio,
    required this.indiceActual,
    required this.onCambioIndice,
  });

  final Espacio espacio;
  final int indiceActual;
  final ValueChanged<int> onCambioIndice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;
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
            itemBuilder: (_, index) {
              final rutaImagen = imagenes[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    rutaImagen,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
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
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              );
            },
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
