import 'package:flutter/material.dart';

import '../../core/ui/button.dart';
import '../../core/ui/main_shell_screen.dart';
import '../../core/ui/tema_app.dart';
import 'registro_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.modoOscuro = false,
    this.escalaTexto = 1.0,
    this.onPreferenciasActualizadas,
  });

  final bool modoOscuro;
  final double escalaTexto;
  final void Function(bool modoOscuro, double escalaTexto)? onPreferenciasActualizadas;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _ocultarContrasena = true;

  void _entrar() {
    if (!_formKey.currentState!.validate()) return;
    if (!mounted) return;
    // Guardamos el navigator antes de cualquier posible desmontaje
    final nav = Navigator.of(context);
    nav.pushReplacement(
      MaterialPageRoute(
        builder: (ctx) => MainShellScreen(
          modoOscuro: widget.modoOscuro,
          escalaTexto: widget.escalaTexto,
          onPreferenciasActualizadas:
              widget.onPreferenciasActualizadas ?? (_, __) {},
          // El callback de logout navega desde ctx (el contexto de MainShellScreen),
          // no desde el contexto de LoginScreen que ya estará desmontado.
          onCerrarSesion: () {
            Navigator.of(ctx).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => LoginScreen(
                  modoOscuro: widget.modoOscuro,
                  escalaTexto: widget.escalaTexto,
                  onPreferenciasActualizadas:
                      widget.onPreferenciasActualizadas,
                ),
              ),
              (route) => false,
            );
          },
        ),
      ),
    );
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
              const SizedBox(height: 32),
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
              const SizedBox(height: 28),
              Text(
                'Bienvenido',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: esOscuro
                      ? Colors.white
                      : AppColores.colorPrincipalOscuro,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Accede para descubrir espacios y simular reservas.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: esOscuro
                      ? Colors.white70
                      : AppColores.textoSecundario,
                ),
              ),
              const SizedBox(height: 32),
              TextFormField(
                keyboardType: TextInputType.emailAddress,
                decoration: _decoracion(
                    context, 'Correo electrónico', Icons.email_outlined),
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
              const SizedBox(height: 28),
              Boton(
                texto: 'Entrar',
                icono: Icons.arrow_forward,
                ancho: double.infinity,
                onPressed: _entrar,
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '¿No tienes cuenta?',
                    style: TextStyle(
                      color: esOscuro
                          ? Colors.white70
                          : AppColores.textoSecundario,
                    ),
                  ),
                  Boton(
                    texto: 'Regístrate',
                    tipo: TipoBoton.texto,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const RegistroScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Acceso de demostración: no se comprueban credenciales reales.',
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

  String? _campoObligatorio(String? valor) {
    return valor == null || valor.trim().isEmpty
        ? 'Este campo es obligatorio'
        : null;
  }
}
