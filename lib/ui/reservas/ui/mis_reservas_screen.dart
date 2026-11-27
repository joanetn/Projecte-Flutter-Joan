import 'package:flutter/material.dart';

import '../../core/app_contenedor.dart';
import '../../core/ui/reserva_tarjeta.dart';
import '../../core/ui/tema_app.dart';
import '../viewmodel/mis_reservas_viewmodel.dart';

class MisReservasScreen extends StatefulWidget {
  const MisReservasScreen({
    super.key,
    this.onRefreshRequested,
  });

  final VoidCallback? onRefreshRequested;

  @override
  State<MisReservasScreen> createState() => _MisReservasScreenState();
}

class _MisReservasScreenState extends State<MisReservasScreen> {
  late final MisReservasViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MisReservasViewModel(
      repository: AppContenedor.instancia.reservasRepository,
    );
  }

  @override
  void didUpdateWidget(covariant MisReservasScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.onRefreshRequested?.call();
    _viewModel.cargarReservas();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mis reservas'),
          ),
          body: _viewModel.cargando
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: () async {
                    _viewModel.cargarReservas();
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        'Tus reservas solicitadas',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Mostrando reservas activas y confirmadas de la demo.',
                        style: TextStyle(
                          color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_viewModel.reservas.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(
                            child: Text('Aún no tienes solicitudes de reserva.'),
                          ),
                        )
                      else
                        ..._viewModel.reservas.map(
                          (reserva) => ReservaTarjeta(reserva: reserva),
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
