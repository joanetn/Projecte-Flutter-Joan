import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ui/core/app_router.dart';
import 'ui/core/sesion_viewmodel.dart';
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
  final _modoOscuroNotifier = ValueNotifier<bool>(false);
  final _escalaTextoNotifier = ValueNotifier<double>(1.0);

  late final _router = AppRouter.crear(
    sesion: SesionViewModel.instancia,
    modoOscuroNotifier: _modoOscuroNotifier,
    escalaTextoNotifier: _escalaTextoNotifier,
  );

  @override
  void dispose() {
    _modoOscuroNotifier.dispose();
    _escalaTextoNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _modoOscuroNotifier,
      builder: (context, modoOscuro, _) {
        return ValueListenableBuilder<double>(
          valueListenable: _escalaTextoNotifier,
          builder: (context, escalaTexto, _) {
            return MaterialApp.router(
              title: 'Espacios Demo',
              debugShowCheckedModeBanner: false,
              routerConfig: _router,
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
                modoOscuro ? Brightness.dark : Brightness.light,
              ),
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(escalaTexto),
                  ),
                  child: child!,
                );
              },
            );
          },
        );
      },
    );
  }
}
