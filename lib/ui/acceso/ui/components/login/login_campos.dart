import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class LoginCampos extends StatelessWidget {
  const LoginCampos({
    super.key,
    required this.nombreController,
    required this.correoController,
    required this.contrasenaController,
    required this.ocultarContrasena,
    required this.onCambiarVisibilidad,
    required this.validarNombre,
    required this.validarCorreo,
  });

  final TextEditingController nombreController;
  final TextEditingController correoController;
  final TextEditingController contrasenaController;
  final bool ocultarContrasena;
  final VoidCallback onCambiarVisibilidad;
  final FormFieldValidator<String> validarNombre;
  final FormFieldValidator<String> validarCorreo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: nombreController,
          decoration: _decoracion(
            context,
            'Nombre completo *',
            Icons.person_outline,
          ),
          validator: validarNombre,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: correoController,
          keyboardType: TextInputType.emailAddress,
          decoration: _decoracion(
            context,
            'Correo electrónico *',
            Icons.email_outlined,
          ),
          validator: validarCorreo,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: contrasenaController,
          obscureText: ocultarContrasena,
          decoration: _decoracion(
            context,
            'Contraseña (opcional en demo)',
            Icons.lock_outline,
            IconButton(
              onPressed: onCambiarVisibilidad,
              icon: Icon(
                ocultarContrasena ? Icons.visibility : Icons.visibility_off,
              ),
            ),
          ),
        ),
      ],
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
