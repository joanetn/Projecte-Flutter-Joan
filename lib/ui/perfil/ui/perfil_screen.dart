import 'package:flutter/material.dart';

import '../../core/sesion_viewmodel.dart';
import '../../core/ui/button.dart';
import '../../core/ui/dialogo_confirmacion.dart';
import '../../core/ui/tema_app.dart';
import '../viewmodel/perfil_viewmodel.dart';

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

  String _etiquetaEscala(double valor) {
    if (valor <= 0.88) return 'Compacto (85%)';
    if (valor <= 1.05) return 'Normal (100%)';
    if (valor <= 1.18) return 'Grande (115%)';
    return 'Muy grande (130%)';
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
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;
    final usuario = SesionViewModel.instancia.usuario;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final escalaActual = _viewModel.escalaTexto;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Perfil y Ajustes'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: AppColores.colorPrincipal,
                child: const Icon(Icons.person_outline,
                    color: Colors.white, size: 44),
              ),
              const SizedBox(height: 12),
              Text(
                usuario?.nombre ?? 'Usuario Demo',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: esOscuro
                      ? Colors.white
                      : AppColores.colorPrincipalOscuro,
                ),
              ),
              Text(
                usuario?.correo ?? 'demo@espacios.local',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Accesibilidad y preferencias',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(
                        Icons.dark_mode_outlined,
                        color: AppColores.colorSecundario,
                      ),
                      title: const Text('Modo oscuro'),
                      subtitle: const Text('Ajusta el fondo y el contraste'),
                      value: _viewModel.modoOscuro,
                      onChanged: _viewModel.setModoOscuro,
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
                                  style:
                                      TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  _etiquetaEscala(escalaActual),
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
                            onPressed: _viewModel.puedeDisminuir
                                ? _viewModel.disminuirEscala
                                : null,
                          ),
                          IconButton(
                            icon: const Icon(Icons.text_increase),
                            tooltip: 'Aumentar tamaño',
                            onPressed: _viewModel.puedeAumentar
                                ? _viewModel.aumentarEscala
                                : null,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Slider(
                        value: escalaActual.clamp(0.85, 1.30),
                        min: 0.85,
                        max: 1.30,
                        divisions: 3,
                        label: _etiquetaEscala(escalaActual),
                        onChanged: _viewModel.setEscalaTexto,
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
                        'con la escala elegida (${(escalaActual * 100).toInt()}%).',
                        style: TextStyle(
                          fontSize: 14 * escalaActual,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.language,
                          color: AppColores.colorPrincipal),
                      title: Text('Idioma'),
                      subtitle: Text('Español (Castellà)'),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.info_outline,
                          color: AppColores.colorPrincipal),
                      title: Text('Sobre la aplicación'),
                      subtitle: Text(
                          'Demo PMDM - Gestión y reserva de espacios simulados'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Boton(
                texto: 'Cerrar sesión',
                tipo: TipoBoton.secundario,
                colorTexto: AppColores.error,
                colorFondo: AppColores.error,
                icono: Icons.logout,
                ancho: double.infinity,
                onPressed: _cerrarSesionConConfirmacion,
              ),
            ],
          ),
        );
      },
    );
  }
}
