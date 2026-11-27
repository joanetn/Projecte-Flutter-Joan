import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ui/acceso/ui/login_screen.dart';
import 'ui/core/ui/tema_app.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _modoOscuro = false;
  double _escalaTexto = 1.0;

  void _actualizarPreferencias(bool modoOscuro, double escalaTexto) {
    setState(() {
      _modoOscuro = modoOscuro;
      _escalaTexto = escalaTexto;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Espacios Demo',
      debugShowCheckedModeBanner: false,
      // Localización en español, semana empieza en lunes
      locale: const Locale('es', 'ES'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'ES'),
        Locale('en', 'US'),
      ],
      theme: AppTema.crearTema(
        _modoOscuro ? Brightness.dark : Brightness.light,
      ),
      home: LoginScreen(
        modoOscuro: _modoOscuro,
        escalaTexto: _escalaTexto,
        onPreferenciasActualizadas: _actualizarPreferencias,
      ),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(_escalaTexto),
          ),
          child: child!,
        );
      },
    );
  }
}
