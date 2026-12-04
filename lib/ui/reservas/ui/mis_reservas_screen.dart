import 'package:flutter/material.dart';

import '../../core/app_contenedor.dart';
import '../../core/sesion_viewmodel.dart';
import '../viewmodel/mis_reservas_viewmodel.dart';
import 'components/listado/mis_reservas_contenido.dart';

class MisReservasScreen extends StatefulWidget {
  const MisReservasScreen({super.key});

  @override
  State<MisReservasScreen> createState() => _MisReservasScreenState();
}

class _MisReservasScreenState extends State<MisReservasScreen> {
  late final MisReservasViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final usuarioId = SesionViewModel.instancia.usuario?.id ?? 'u1';
    _viewModel = MisReservasViewModel(
      repository: AppContenedor.instancia.reservasRepository,
      usuarioId: usuarioId,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = SesionViewModel.instancia.usuario;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mis reservas'),
            actions: [
              if (usuario != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Chip(
                    avatar: const Icon(Icons.person_outline, size: 16),
                    label: Text(
                      usuario.nombre,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
            ],
          ),
          body: _viewModel.cargando
              ? const Center(child: CircularProgressIndicator())
              : MisReservasContenido(
                  reservas: _viewModel.reservas,
                  onRefresh: () async {
                    _viewModel.cargarReservas();
                  },
                ),
        );
      },
    );
  }
}
