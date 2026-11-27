import 'package:flutter/material.dart';

import '../../core/ui/button.dart';
import '../../core/ui/tema_app.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _ocultarContrasena = true;
  bool _ocultarConfirmacion = true;

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Registro completado'),
          content: const Text(
            'Tu cuenta se ha creado de forma simulada. '
            'No se ha guardado ningún usuario real en la base de datos externa.',
          ),
          actions: [
            Boton(
              texto: 'Volver al login',
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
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
              'Crea una cuenta ficticia para probar la aplicación.',
              style: TextStyle(
                color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              decoration: _decoracion(context, 'Nombre completo', Icons.person_outline),
              validator: _campoObligatorio,
            ),
            const SizedBox(height: 16),
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              decoration: _decoracion(
                context,
                'Correo electrónico',
                Icons.email_outlined,
              ),
              validator: _campoObligatorio,
            ),
            const SizedBox(height: 16),
            TextFormField(
              obscureText: _ocultarContrasena,
              decoration: _decoracion(
                context,
                'Contraseña',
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
              validator: _campoObligatorio,
            ),
            const SizedBox(height: 16),
            TextFormField(
              obscureText: _ocultarConfirmacion,
              decoration: _decoracion(
                context,
                'Repite la contraseña',
                Icons.lock_reset_outlined,
                IconButton(
                  onPressed: () {
                    setState(() {
                      _ocultarConfirmacion = !_ocultarConfirmacion;
                    });
                  },
                  icon: Icon(
                    _ocultarConfirmacion
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                ),
              ),
              validator: _campoObligatorio,
            ),
            const SizedBox(height: 28),
            Boton(
              texto: 'Registrarme',
              icono: Icons.person_add_alt_1,
              ancho: double.infinity,
              onPressed: _registrar,
            ),
            const SizedBox(height: 12),
            Boton(
              texto: 'Ya tengo una cuenta',
              tipo: TipoBoton.texto,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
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

  String? _campoObligatorio(String? valor) {
    return valor == null || valor.trim().isEmpty
        ? 'Este campo es obligatorio'
        : null;
  }
}
