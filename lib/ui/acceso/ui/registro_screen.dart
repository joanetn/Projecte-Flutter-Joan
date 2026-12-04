import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_contenedor.dart';
import '../../core/ui/dialogo_confirmacion.dart';
import '../../core/ui/tema_app.dart';
import 'components/registro/registro_acciones.dart';
import 'components/registro/registro_campos.dart';
import 'components/registro/registro_condiciones.dart';
import 'components/shared/mensaje_formulario.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreApellidosController = TextEditingController();
  final _correoController = TextEditingController();
  final _confirmacionCorreoController = TextEditingController();

  bool _aceptaCondiciones = false;
  bool _mostrarErrorCondiciones = false;
  String? _mensajeErrorCorreoRepetido;

  @override
  void dispose() {
    _nombreApellidosController.dispose();
    _correoController.dispose();
    _confirmacionCorreoController.dispose();
    super.dispose();
  }

  bool get _hayCambios {
    return _nombreApellidosController.text.isNotEmpty ||
        _correoController.text.isNotEmpty ||
        _confirmacionCorreoController.text.isNotEmpty ||
        _aceptaCondiciones;
  }

  Future<void> _volverConConfirmacion() async {
    if (!_hayCambios) {
      context.go('/acceso');
      return;
    }

    final descartar = await DialogoConfirmacion.mostrar(
      context: context,
      titulo: '¿Descartar cambios?',
      mensaje: 'Has introducido datos en el registro. Si sales ahora, los datos no se guardarán.',
      etiquetaConfirmar: 'Descartar cambios',
      etiquetaCancelar: 'Continuar registro',
      esDestructivo: true,
      icono: Icons.person_off_outlined,
    );

    if (descartar && mounted) {
      context.go('/acceso');
    }
  }

  static final RegExp _emailRegExp = RegExp(
    r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$',
  );

  String? _validarNombreApellidos(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El nombre y apellidos son obligatorios';
    }
    return null;
  }

  String? _validarCorreo(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El correo es obligatorio';
    }
    if (!_emailRegExp.hasMatch(valor.trim())) {
      return 'Introduce un correo con formato válido';
    }
    return null;
  }

  String? _validarConfirmacionCorreo(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'La confirmación del correo es obligatoria';
    }
    final correoPrincipal = _correoController.text.trim().toLowerCase();
    final confirmacion = valor.trim().toLowerCase();
    if (correoPrincipal != confirmacion) {
      return 'Los correos electrónicos no coinciden';
    }
    return null;
  }

  void _registrar() {
    setState(() {
      _mensajeErrorCorreoRepetido = null;
      _mostrarErrorCondiciones = !_aceptaCondiciones;
    });

    final formValido = _formKey.currentState!.validate();
    if (!formValido || !_aceptaCondiciones) {
      return;
    }

    final nombre = _nombreApellidosController.text.trim();
    final correo = _correoController.text.trim();

    // Comprobar si el correo ya existe
    final repo = AppContenedor.instancia.usuariosRepository;
    if (repo.existeCorreo(correo)) {
      setState(() {
        _mensajeErrorCorreoRepetido = 'Este correo ya está registrado';
      });
      return;
    }

    // Alta única en el repositorio
    repo.registrar(nombre: nombre, correo: correo);

    // Regreso a Acceso con los datos precargados y mensaje de éxito (sin iniciar sesión)
    context.go(
      '/acceso',
      extra: {
        'nombrePrecargado': nombre,
        'correoPrecargado': correo,
        'mensajeExito': 'Cuenta creada. Ya puedes iniciar sesión',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: !_hayCambios,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _volverConConfirmacion();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _volverConConfirmacion),
          title: const Text('Crear cuenta'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Regístrate',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: esOscuro
                      ? Colors.white
                      : AppColores.colorPrincipalOscuro,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Introduce tus datos para registrarte y poder realizar reservas.',
                style: TextStyle(
                  color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
                ),
              ),
              const SizedBox(height: 24),

              if (_mensajeErrorCorreoRepetido != null) ...[
                MensajeFormulario(
                  mensaje: _mensajeErrorCorreoRepetido!,
                  esError: true,
                ),
                const SizedBox(height: 16),
              ],
              RegistroCampos(
                nombreController: _nombreApellidosController,
                correoController: _correoController,
                confirmacionCorreoController: _confirmacionCorreoController,
                validarNombre: _validarNombreApellidos,
                validarCorreo: _validarCorreo,
                validarConfirmacionCorreo: _validarConfirmacionCorreo,
              ),
              const SizedBox(height: 16),
              RegistroCondiciones(
                aceptaCondiciones: _aceptaCondiciones,
                mostrarError: _mostrarErrorCondiciones,
                onChanged: (valor) {
                  setState(() {
                    _aceptaCondiciones = valor ?? false;
                    if (_aceptaCondiciones) {
                      _mostrarErrorCondiciones = false;
                    }
                  });
                },
              ),
              const SizedBox(height: 24),
              RegistroAcciones(
                onRegistrar: _registrar,
                onVolver: _volverConConfirmacion,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
