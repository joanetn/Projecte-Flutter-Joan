import 'package:flutter/material.dart';

import '../../core/sesion_viewmodel.dart';
import '../../core/ui/dialogo_confirmacion.dart';
import '../viewmodel/perfil_viewmodel.dart';
import 'components/perfil/perfil_cerrar_sesion_button.dart';
import 'components/perfil/perfil_identidad.dart';
import 'components/perfil/perfil_informacion_card.dart';
import 'components/perfil/perfil_preferencias_card.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({
    super.key,
    required this.modoOscuroNotifier,
    required this.escalaTextoNotifier,
  });

  final ValueNotifier<bool> modoOscuroNotifier;
  final ValueNotifier<double> escalaTextoNotifier;

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late final PerfilViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PerfilViewModel(
      modoOscuroInicial: widget.modoOscuroNotifier.value,
      escalaTextoInicial: widget.escalaTextoNotifier.value,
      onCambioPreferencias: (modoOscuro, escala) {
        widget.modoOscuroNotifier.value = modoOscuro;
        widget.escalaTextoNotifier.value = escala;
      },
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _cerrarSesionConConfirmacion() async {
    final confirmar = await DialogoConfirmacion.mostrar(
      context: context,
      titulo: '¿Cerrar sesión?',
      mensaje: '¿Estás seguro de que deseas salir de tu cuenta? Se cerrará la sesión actual.',
      etiquetaConfirmar: 'Cerrar sesión',
      etiquetaCancelar: 'Permanecer conectado',
      esDestructivo: true,
      icono: Icons.logout,
    );

    if (confirmar && mounted) {
      SesionViewModel.instancia.cerrarSesion();
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = SesionViewModel.instancia.usuario;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Perfil y Ajustes')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PerfilIdentidad(
                nombre: usuario?.nombre ?? 'Usuario Demo',
                correo: usuario?.correo ?? 'demo@espacios.local',
              ),
              const SizedBox(height: 24),
              Text(
                'Accesibilidad y preferencias',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              PerfilPreferenciasCard(
                modoOscuro: _viewModel.modoOscuro,
                escalaTexto: _viewModel.escalaTexto,
                puedeDisminuir: _viewModel.puedeDisminuir,
                puedeAumentar: _viewModel.puedeAumentar,
                onCambioModoOscuro: _viewModel.setModoOscuro,
                onDisminuirEscala: _viewModel.disminuirEscala,
                onAumentarEscala: _viewModel.aumentarEscala,
                onCambioEscala: _viewModel.setEscalaTexto,
              ),
              const SizedBox(height: 16),
              const PerfilInformacionCard(),
              const SizedBox(height: 24),
              PerfilCerrarSesionButton(onPressed: _cerrarSesionConConfirmacion),
            ],
          ),
        );
      },
    );
  }
}
