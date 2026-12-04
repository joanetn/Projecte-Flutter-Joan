import 'package:flutter/material.dart';

import '../../../../core/ui/button.dart';
import '../../../../core/ui/tema_app.dart';

class PerfilCerrarSesionButton extends StatelessWidget {
  const PerfilCerrarSesionButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Boton(
      texto: 'Cerrar sesión',
      tipo: TipoBoton.secundario,
      colorTexto: AppColores.error,
      colorFondo: AppColores.error,
      icono: Icons.logout,
      ancho: double.infinity,
      onPressed: onPressed,
    );
  }
}
