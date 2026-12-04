import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_contenedor.dart';
import '../../core/ui/espacio_tarjeta.dart';
import '../viewmodel/espacios_viewmodel.dart';
import 'components/catalogo/catalogo_busqueda.dart';
import 'components/catalogo/catalogo_cabecera.dart';
import 'components/catalogo/catalogo_vacio.dart';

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
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Catálogo de Espacios')),
          body: _viewModel.cargando
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: () async {
                    _viewModel.cargarEspacios();
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const CatalogoCabecera(),
                      const SizedBox(height: 16),
                      CatalogoBusqueda(
                        controller: _busquedaController,
                        onChanged: _viewModel.setFiltroTexto,
                        onLimpiar: () {
                          _busquedaController.clear();
                          _viewModel.setFiltroTexto('');
                        },
                      ),
                      const SizedBox(height: 16),

                      if (_viewModel.espacios.isEmpty)
                        CatalogoVacio(
                          mensaje: _viewModel.filtroTexto.isNotEmpty
                              ? 'No se encontraron espacios que coincidan con "${_viewModel.filtroTexto}"'
                              : 'No hay espacios disponibles',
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
