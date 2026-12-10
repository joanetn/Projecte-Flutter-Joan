import 'package:flutter/material.dart';

/// Paleta oficial sobria del proyecto (definida en instrucciones.md)
class AppColores {
  AppColores._();

  static const Color fondoPrincipal = Color.fromRGBO(
    246,
    243,
    236,
    1,
  ); // Crema claro
  static const Color superficieBlanca = Color.fromRGBO(
    255,
    255,
    255,
    1,
  ); // Blanco
  static const Color colorPrincipal = Color.fromRGBO(
    54,
    76,
    92,
    1,
  ); // Azul pizarra
  static const Color colorPrincipalOscuro = Color.fromRGBO(
    35,
    51,
    62,
    1,
  ); // Azul pizarra oscuro
  static const Color colorSecundario = Color.fromRGBO(
    190,
    150,
    82,
    1,
  ); // Mostaza apagado
  static const Color textoPrincipal = Color.fromRGBO(
    43,
    47,
    50,
    1,
  ); // Gris carbón
  static const Color textoSecundario = Color.fromRGBO(
    105,
    111,
    113,
    1,
  ); // Gris medio
  static const Color bordes = Color.fromRGBO(218, 215, 205, 1); // Arena claro
  static const Color fondoAlternativo = Color.fromRGBO(
    232,
    235,
    231,
    1,
  ); // Gris verdoso muy claro
  static const Color exito = Color.fromRGBO(115, 155, 139, 1); // Verde salvia
  static const Color error = Color.fromRGBO(157, 119, 78, 1); // Marrón suave
}

class AppTema {
  AppTema._();

  static ThemeData crearTema(Brightness brillo) {
    final oscuro = brillo == Brightness.dark;

    return ThemeData(
      brightness: brillo,
      useMaterial3: true,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      colorScheme: ColorScheme(
        brightness: brillo,
        primary: AppColores.colorPrincipal,
        onPrimary: Colors.white,
        secondary: AppColores.colorSecundario,
        onSecondary: Colors.white,
        surface: oscuro
            ? const Color.fromRGBO(50, 55, 58, 1)
            : AppColores.superficieBlanca,
        onSurface: oscuro ? Colors.white : AppColores.textoPrincipal,
        error: AppColores.error,
        onError: Colors.white,
        outline: oscuro
            ? const Color.fromRGBO(80, 85, 88, 1)
            : AppColores.bordes,
      ),
      scaffoldBackgroundColor: oscuro
          ? const Color.fromRGBO(32, 36, 38, 1)
          : AppColores.fondoPrincipal,
      canvasColor: oscuro
          ? const Color.fromRGBO(32, 36, 38, 1)
          : AppColores.fondoPrincipal,
      cardColor: oscuro
          ? const Color.fromRGBO(50, 55, 58, 1)
          : AppColores.superficieBlanca,
      appBarTheme: AppBarTheme(
        backgroundColor: oscuro
            ? const Color.fromRGBO(32, 36, 38, 1)
            : AppColores.fondoPrincipal,
        foregroundColor: oscuro
            ? Colors.white
            : AppColores.colorPrincipalOscuro,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: oscuro ? Colors.white : AppColores.colorPrincipalOscuro,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: oscuro
            ? const Color.fromRGBO(60, 65, 68, 1)
            : AppColores.fondoAlternativo,
        labelStyle: TextStyle(
          color: oscuro ? Colors.white : AppColores.textoPrincipal,
        ),
        side: BorderSide.none,
      ),
      cardTheme: CardThemeData(
        color: oscuro
            ? const Color.fromRGBO(50, 55, 58, 1)
            : AppColores.superficieBlanca,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: oscuro
                ? const Color.fromRGBO(70, 75, 78, 1)
                : const Color.fromRGBO(218, 215, 205, 0.5),
            width: 1,
          ),
        ),
      ),
      checkboxTheme: const CheckboxThemeData(
        overlayColor: WidgetStatePropertyAll(Colors.transparent),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: oscuro
            ? const Color.fromRGBO(40, 44, 46, 1)
            : AppColores.superficieBlanca,
        indicatorColor: const Color.fromRGBO(54, 76, 92, 0.2),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}
