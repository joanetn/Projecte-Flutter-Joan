import 'package:flutter/material.dart';

import '../../../domain/models/espacio.dart';
import '../../core/app_contenedor.dart';
import '../../core/ui/espacio_tarjeta.dart';
import '../../core/ui/tema_app.dart';
import '../viewmodel/espacios_viewmodel.dart';
import 'espacio_detalle_screen.dart';

class EspaciosScreen extends StatefulWidget {
  const EspaciosScreen({
    super.key,
    this.onNavegarMisReservas,
  });

  final VoidCallback? onNavegarMisReservas;

  @override
  State<EspaciosScreen> createState() => _EspaciosScreenState();
}

class _EspaciosScreenState extends State<EspaciosScreen> {
  late final EspaciosViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EspaciosViewModel(
      repository: AppContenedor.instancia.espaciosRepository,
    );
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
            title: const Text('Catálogo de Espacios'),
          ),
          body: _viewModel.cargando
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: () async {
                    _viewModel.cargarEspacios();
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        'Espacios disponibles',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Selecciona un espacio para ver detalles, disponibilidad y reservar.',
                        style: TextStyle(
                          color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_viewModel.espacios.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: Text('No hay espacios disponibles')),
                        )
                      else
                        ..._viewModel.espacios.map(
                          (espacio) => EspacioTarjeta(
                            espacio: espacio,
                            onVerDetalle: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => EspacioDetalleScreen(
                                    espacio: espacio,
                                    onNavegarMisReservas: widget.onNavegarMisReservas,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
