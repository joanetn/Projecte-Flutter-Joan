import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/sesion_viewmodel.dart';
import '../../core/ui/dialogo_confirmacion.dart';
import 'components/login/login_acciones.dart';
import 'components/login/login_ayuda_demo.dart';
import 'components/login/login_campos.dart';
import 'components/login/login_identidad.dart';
import 'components/shared/mensaje_formulario.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.nombreInicial,
    this.correoInicial,
    this.mensajeExitoInicial,
  });

  final String? nombreInicial;
  final String? correoInicial;
  final String? mensajeExitoInicial;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreController;
  late final TextEditingController _correoController;
  final _contrasenaController = TextEditingController();

  bool _ocultarContrasena = true;
  String? _mensajeError;
  String? _mensajeExito;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.nombreInicial ?? '');
    _correoController = TextEditingController(text: widget.correoInicial ?? '');
    _mensajeExito = widget.mensajeExitoInicial;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  bool get _hayTextoEnCampos {
    return _nombreController.text.isNotEmpty ||
        _correoController.text.isNotEmpty ||
        _contrasenaController.text.isNotEmpty;
  }

  static final RegExp _emailRegExp = RegExp(
    r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$',
  );

  String? _validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El nombre es obligatorio';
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

  Future<void> _limpiarConConfirmacion() async {
    if (!_hayTextoEnCampos && _mensajeError == null && _mensajeExito == null) {
      return;
    }

    final limpiar = await DialogoConfirmacion.mostrar(
      context: context,
      titulo: '¿Limpiar formulario?',
      mensaje:
          'Se borrarán todos los datos introducidos en los campos de acceso.',
      etiquetaConfirmar: 'Limpiar campos',
      etiquetaCancelar: 'Mantener datos',
      esDestructivo: true,
      icono: Icons.cleaning_services_outlined,
    );

    if (limpiar && mounted) {
      setState(() {
        _nombreController.clear();
        _correoController.clear();
        _contrasenaController.clear();
        _mensajeError = null;
        _mensajeExito = null;
      });
      _formKey.currentState?.reset();
    }
  }

  void _entrar() {
    setState(() {
      _mensajeError = null;
      _mensajeExito = null;
    });

    if (!_formKey.currentState!.validate()) return;

    final nombre = _nombreController.text;
    final correo = _correoController.text;

    // La validación de negocio y la consulta al repositorio están centralizadas en SesionViewModel
    final exito = SesionViewModel.instancia.intentarAcceso(
      nombre: nombre,
      correo: correo,
    );

    if (!exito) {
      setState(() {
        _mensajeError = 'Los datos de acceso no son correctos';
      });
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const LoginIdentidad(),
              if (_mensajeExito != null) ...[
                MensajeFormulario(mensaje: _mensajeExito!),
                const SizedBox(height: 16),
              ],
              if (_mensajeError != null) ...[
                MensajeFormulario(mensaje: _mensajeError!, esError: true),
                const SizedBox(height: 16),
              ],
              LoginCampos(
                nombreController: _nombreController,
                correoController: _correoController,
                contrasenaController: _contrasenaController,
                ocultarContrasena: _ocultarContrasena,
                onCambiarVisibilidad: () {
                  setState(() {
                    _ocultarContrasena = !_ocultarContrasena;
                  });
                },
                validarNombre: _validarNombre,
                validarCorreo: _validarCorreo,
              ),
              const SizedBox(height: 24),
              LoginAcciones(
                onEntrar: _entrar,
                onLimpiar: _limpiarConConfirmacion,
                onCrearCuenta: () => context.go('/registro'),
                onExplorar: () => context.go('/espacios'),
              ),
              const SizedBox(height: 16),
              const LoginAyudaDemo(),
            ],
          ),
        ),
      ),
    );
  }
}
