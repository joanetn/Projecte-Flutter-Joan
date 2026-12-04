import 'package:flutter/material.dart';

import '../../../../core/ui/tema_app.dart';

class RegistroCampos extends StatelessWidget {
  const RegistroCampos({
    super.key,
    required this.nombreController,
    required this.correoController,
    required this.confirmacionCorreoController,
    required this.validarNombre,
    required this.validarCorreo,
    required this.validarConfirmacionCorreo,
  });

  final TextEditingController nombreController;
  final TextEditingController correoController;
  final TextEditingController confirmacionCorreoController;
  final FormFieldValidator<String> validarNombre;
  final FormFieldValidator<String> validarCorreo;
  final FormFieldValidator<String> validarConfirmacionCorreo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: nombreController,
          decoration: _decoracion(
            context,
            'Nombre y apellidos *',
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
          controller: confirmacionCorreoController,
          keyboardType: TextInputType.emailAddress,
          decoration: _decoracion(
            context,
            'Confirmación del correo *',
            Icons.mark_email_read_outlined,
          ),
          validator: validarConfirmacionCorreo,
        ),
      ],
    );
  }

  InputDecoration _decoracion(
    BuildContext context,
    String etiqueta,
    IconData icono,
  ) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return InputDecoration(
      labelText: etiqueta,
      prefixIcon: Icon(icono),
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
