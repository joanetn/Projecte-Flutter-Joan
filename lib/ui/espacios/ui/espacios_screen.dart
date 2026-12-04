import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/espacio.dart';
import '../../core/app_contenedor.dart';
import '../../core/ui/espacio_tarjeta.dart';
import '../../core/ui/tema_app.dart';
import '../viewmodel/espacios_viewmodel.dart';

class EspaciosScreen extends StatefulWidget {
  const EspaciosScreen({super.key});

  @override
  State<EspaciosScreen> createState() => _EspaciosScreenState();
}

class _EspaciosScreenState extends State<EspaciosScreen> {
  late final EspaciosViewModel _viewModel;
  late final TextEditingController _busquedaController;

  @override
  void initState() {
    super.initState();
    _viewModel = EspaciosViewModel(
      repository: AppContenedor.instancia.espaciosRepository,
    );
    _busquedaController = TextEditingController(text: _viewModel.filtroTexto);
  }

  @override
  void dispose() {
    _busquedaController.dispose();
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
                          color: esOscuro
                              ? Colors.white
                              : AppColores.colorPrincipalOscuro,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Selecciona un espacio para ver detalles, disponibilidad y reservar.',
                        style: TextStyle(
                          color: esOscuro
                              ? Colors.white70
                              : AppColores.textoSecundario,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Campo de búsqueda y filtrado
                      TextField(
                        controller: _busquedaController,
                        decoration: InputDecoration(
                          hintText: 'Buscar por nombre, ubicación o actividad...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _busquedaController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _busquedaController.clear();
                                    _viewModel.setFiltroTexto('');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: esOscuro
                              ? const Color.fromRGBO(50, 55, 58, 1)
                              : AppColores.superficieBlanca,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: esOscuro ? Colors.transparent : AppColores.bordes,
                            ),
                          ),
                        ),
                        onChanged: (texto) {
                          _viewModel.setFiltroTexto(texto);
                        },
                      ),
                      const SizedBox(height: 16),

                      if (_viewModel.espacios.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Column(
                              children: [
                                const Icon(Icons.search_off, size: 48, color: Colors.grey),
                                const SizedBox(height: 12),
                                Text(
                                  _viewModel.filtroTexto.isNotEmpty
                                      ? 'No se encontraron espacios que coincidan con "${_viewModel.filtroTexto}"'
                                      : 'No hay espacios disponibles',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ..._viewModel.espacios.map(
                          (espacio) => EspacioTarjeta(
                            espacio: espacio,
                            onVerDetalle: () =>
                                context.go('/espacios/${espacio.id}'),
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
