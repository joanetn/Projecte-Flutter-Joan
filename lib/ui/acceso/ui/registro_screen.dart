import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_contenedor.dart';
import '../../core/ui/button.dart';
import '../../core/ui/dialogo_confirmacion.dart';
import '../../core/ui/tema_app.dart';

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
    repo.registrar(
      nombre: nombre,
      correo: correo,
    );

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
                  color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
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
                          _mensajeErrorCorreoRepetido!,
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
                controller: _nombreApellidosController,
                decoration: _decoracion(
                  context,
                  'Nombre y apellidos *',
                  Icons.person_outline,
                ),
                validator: _validarNombreApellidos,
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
                controller: _confirmacionCorreoController,
                keyboardType: TextInputType.emailAddress,
                decoration: _decoracion(
                  context,
                  'Confirmación del correo *',
                  Icons.mark_email_read_outlined,
                ),
                validator: _validarConfirmacionCorreo,
              ),
              const SizedBox(height: 16),

              // Casilla de condiciones con validación
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _aceptaCondiciones,
                onChanged: (valor) {
                  setState(() {
                    _aceptaCondiciones = valor ?? false;
                    if (_aceptaCondiciones) {
                      _mostrarErrorCondiciones = false;
                    }
                  });
                },
                title: const Text(
                  'Acepto las condiciones de uso y la política de privacidad *',
                  style: TextStyle(fontSize: 14),
                ),
              ),
              if (_mostrarErrorCondiciones)
                const Padding(
                  padding: EdgeInsets.only(left: 12, bottom: 8),
                  child: Text(
                    'Debes aceptar las condiciones para registrarte',
                    style: TextStyle(color: AppColores.error, fontSize: 12),
                  ),
                ),

              const SizedBox(height: 24),
              Boton(
                texto: 'Crear cuenta',
                icono: Icons.person_add_alt_1,
                ancho: double.infinity,
                onPressed: _registrar,
              ),
              const SizedBox(height: 12),
              Boton(
                texto: 'Ya tengo una cuenta',
                tipo: TipoBoton.texto,
                onPressed: _volverConConfirmacion,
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
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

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
