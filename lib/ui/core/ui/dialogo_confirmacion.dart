import 'package:flutter/material.dart';

import 'tema_app.dart';

class DialogoConfirmacion extends StatelessWidget {
  const DialogoConfirmacion({
    super.key,
    required this.titulo,
    required this.mensaje,
    required this.etiquetaConfirmar,
    this.etiquetaCancelar = 'Cancelar',
    this.esDestructivo = true,
    this.icono = Icons.warning_amber_rounded,
  });

  final String titulo;
  final String mensaje;
  final String etiquetaConfirmar;
  final String etiquetaCancelar;
  final bool esDestructivo;
  final IconData icono;

  /// Muestra el diálogo modal estilizado y devuelve `true` si el usuario confirma.
  static Future<bool> mostrar({
    required BuildContext context,
    required String titulo,
    required String mensaje,
    required String etiquetaConfirmar,
    String etiquetaCancelar = 'Cancelar',
    bool esDestructivo = true,
    IconData icono = Icons.warning_amber_rounded,
  }) async {
    final resultado = await showDialog<bool>(
      context: context,
      builder: (ctx) => DialogoConfirmacion(
        titulo: titulo,
        mensaje: mensaje,
        etiquetaConfirmar: etiquetaConfirmar,
        etiquetaCancelar: etiquetaCancelar,
        esDestructivo: esDestructivo,
        icono: icono,
      ),
    );
    return resultado ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    final colorAccion = esDestructivo ? AppColores.error : AppColores.colorPrincipal;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      icon: Icon(
        icono,
        size: 36,
        color: colorAccion,
      ),
      title: Text(
        titulo,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
        ),
      ),
      content: Text(
        mensaje,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
        ),
      ),
      actionsAlignment: MainAxisAlignment.end,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            etiquetaCancelar,
            style: TextStyle(
              color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorAccion,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            etiquetaConfirmar,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
