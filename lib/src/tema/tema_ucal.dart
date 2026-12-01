// Tema general de la app: colores, bordes redondeados, campos de texto, botones.
// Si quieres cambiar el "look" de toda la app, este es el archivo.

import 'package:material_ui/material_ui.dart';

import 'colores.dart';

const radioTarjeta = 12.0;

/// Nombre de la familia de letra declarada en pubspec.yaml (IBM Plex Sans).
const fuenteUcal = 'Plex';

/// Cifras del mismo ancho: así las columnas de números quedan alineadas.
const cifrasTabulares = [FontFeature.tabularFigures()];

ThemeData crearTemaUcal() {
  final esquema = ColorScheme.fromSeed(
    seedColor: ColoresUcal.primario,
    primary: ColoresUcal.primario,
    surface: ColoresUcal.tarjeta,
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: fuenteUcal,
    colorScheme: esquema,
    scaffoldBackgroundColor: ColoresUcal.fondo,
    dividerColor: ColoresUcal.borde,

    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.w700, color: ColoresUcal.texto, letterSpacing: -0.4),
      titleLarge: TextStyle(fontWeight: FontWeight.w600, color: ColoresUcal.texto, letterSpacing: -0.3),
      titleMedium: TextStyle(fontWeight: FontWeight.w600, color: ColoresUcal.texto),
      bodyMedium: TextStyle(color: ColoresUcal.texto),
      bodySmall: TextStyle(color: ColoresUcal.textoSuave),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ColoresUcal.fondo,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: ColoresUcal.primario, width: 1.5),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ColoresUcal.primario,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ColoresUcal.texto,
        side: const BorderSide(color: ColoresUcal.borde),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: ColoresUcal.tarjeta,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radioTarjeta)),
    ),
  );
}
