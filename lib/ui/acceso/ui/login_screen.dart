import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_contenedor.dart';
import '../../core/sesion_viewmodel.dart';
import '../../core/ui/button.dart';
import '../../core/ui/dialogo_confirmacion.dart';
import '../../core/ui/tema_app.dart';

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
      mensaje: 'Se borrarán todos los datos introducidos en los campos de acceso.',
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
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 24),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: esOscuro
                        ? AppColores.colorPrincipalOscuro
                        : AppColores.colorPrincipal,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.meeting_room_outlined,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Acceso a Espacios',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: esOscuro
                      ? Colors.white
                      : AppColores.colorPrincipalOscuro,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Identifícate con tu nombre y correo para gestionar reservas.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: esOscuro
                      ? Colors.white70
                      : AppColores.textoSecundario,
                ),
              ),
              const SizedBox(height: 24),

              if (_mensajeExito != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColores.exito.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColores.exito),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline,
                          color: AppColores.exito, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _mensajeExito!,
                          style: const TextStyle(
                            color: AppColores.exito,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (_mensajeError != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColores.error.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColores.error),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppColores.error, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _mensajeError!,
                          style: const TextStyle(
                            color: AppColores.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              TextFormField(
                controller: _nombreController,
                decoration: _decoracion(
                  context,
                  'Nombre completo *',
                  Icons.person_outline,
                ),
                validator: _validarNombre,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _correoController,
                keyboardType: TextInputType.emailAddress,
                decoration: _decoracion(
                  context,
                  'Correo electrónico *',
                  Icons.email_outlined,
                ),
                validator: _validarCorreo,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contrasenaController,
                obscureText: _ocultarContrasena,
                decoration: _decoracion(
                  context,
                  'Contraseña (opcional en demo)',
                  Icons.lock_outline,
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _ocultarContrasena = !_ocultarContrasena;
                      });
                    },
                    icon: Icon(
                      _ocultarContrasena
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Botón Entrar
              Boton(
                texto: 'Entrar',
                icono: Icons.login,
                ancho: double.infinity,
                onPressed: _entrar,
              ),
              const SizedBox(height: 12),

              // Fila con Limpiar y Crear cuenta
              Row(
                children: [
                  Expanded(
                    child: Boton(
                      texto: 'Limpiar',
                      tipo: TipoBoton.secundario,
                      icono: Icons.cleaning_services_outlined,
                      onPressed: _limpiarConConfirmacion,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Boton(
                      texto: 'Crear cuenta',
                      tipo: TipoBoton.secundario,
                      icono: Icons.person_add_outlined,
                      onPressed: () => context.go('/registro'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Botón Explorar espacios
              Boton(
                texto: 'Explorar espacios',
                tipo: TipoBoton.texto,
                icono: Icons.explore_outlined,
                ancho: double.infinity,
                onPressed: () => context.go('/espacios'),
              ),
              const SizedBox(height: 16),

              Text(
                'Usuarios de prueba: "Usuario Demo" (demo@espacios.local) o los que crees en Registro.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: esOscuro
                      ? Colors.white60
                      : AppColores.textoSecundario,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoracion(
    BuildContext context,
    String etiqueta,
    IconData icono, [
    Widget? sufijo,
  ]) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return InputDecoration(
      labelText: etiqueta,
      prefixIcon: Icon(icono),
      suffixIcon: sufijo,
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
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: esOscuro ? Colors.transparent : AppColores.bordes,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColores.colorSecundario,
          width: 2,
        ),
      ),
    );
  }
}
