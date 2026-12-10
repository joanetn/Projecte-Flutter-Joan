import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/espacio.dart';
import '../../core/app_contenedor.dart';
import '../../core/sesion_viewmodel.dart';
import '../../core/ui/button.dart';
import '../viewmodel/espacio_detalle_viewmodel.dart';
import 'components/detalle/espacio_barra_reserva.dart';
import 'components/detalle/espacio_condiciones_card.dart';
import 'components/detalle/espacio_descripcion_card.dart';
import 'components/detalle/espacio_disponibilidad_card.dart';
import 'components/detalle/espacio_equipamiento_card.dart';
import 'components/detalle/espacio_galeria.dart';
import 'components/detalle/espacio_opiniones_card.dart';
import 'components/detalle/espacio_resumen.dart';
import 'components/detalle/espacio_servicios_card.dart';

class EspacioDetalleScreen extends StatefulWidget {
  const EspacioDetalleScreen({super.key, required this.espacio});

  final Espacio espacio;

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
      reservasRepository: AppContenedor.instancia.reservasRepository,
      usuarioIdActual: () => SesionViewModel.instancia.usuario?.id,
    );
  }

  @override
  void dispose() {
    _opinionController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _irANuevaReserva(Espacio espacio) {
    context.go('/espacios/${espacio.id}/reservar');
  }

  void _mostrarDialogoNuevaOpinion() {
    if (!_viewModel.puedeAgregarOpinion) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_viewModel.mensajeRestriccionOpinion)),
      );
      return;
    }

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
                final opinion = _opinionController.text.trim();
                if (opinion.isEmpty) return;

                if (!_viewModel.agregarOpinion(opinion)) {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _viewModel.puedeAgregarOpinion
                            ? 'No se pudo guardar la opinión.'
                            : _viewModel.mensajeRestriccionOpinion,
                      ),
                    ),
                  );
                  return;
                }

                _opinionController.clear();
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Opinión añadida correctamente.'),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final espacio = _viewModel.espacio;

        return Scaffold(
          appBar: AppBar(title: Text(espacio.nombre)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              EspacioGaleria(
                espacio: espacio,
                indiceActual: _viewModel.indiceImagen,
                onCambioIndice: _viewModel.cambiarIndiceImagen,
              ),
              const SizedBox(height: 16),
              EspacioResumen(espacio: espacio),
              const SizedBox(height: 16),
              EspacioDescripcionCard(espacio: espacio),
              const SizedBox(height: 14),
              EspacioEquipamientoCard(espacio: espacio),
              const SizedBox(height: 14),
              EspacioDisponibilidadCard(espacio: espacio),
              const SizedBox(height: 14),
              if (espacio.serviciosDisponibles.isNotEmpty) ...[
                EspacioServiciosCard(espacio: espacio),
                const SizedBox(height: 14),
              ],
              EspacioCondicionesCard(espacio: espacio),
              const SizedBox(height: 14),
              ListenableBuilder(
                listenable: SesionViewModel.instancia,
                builder: (context, _) {
                  final puedeOpinar = _viewModel.puedeAgregarOpinion;
                  return EspacioOpinionesCard(
                    opiniones: espacio.opiniones,
                    puedeOpinar: puedeOpinar,
                    mensajeRestriccion: puedeOpinar
                        ? null
                        : _viewModel.mensajeRestriccionOpinion,
                    onNuevaOpinion: _mostrarDialogoNuevaOpinion,
                  );
                },
              ),
            ],
          ),
          bottomNavigationBar: EspacioBarraReserva(
            precioHoraCentimos: espacio.precioHoraCentimos,
            onReservar: () => _irANuevaReserva(espacio),
          ),
        );
      },
    );
  }
}
