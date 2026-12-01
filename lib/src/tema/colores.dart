// Paleta de colores de Ucal.
//
// La idea: un cuaderno de laboratorio de estadística.
//   - Tinta: azul oscuro de lapicero, para la barra lateral y los títulos.
//   - Papel milimetrado: fondo claro con una cuadrícula muy suave.
//   - Verde de papel milimetrado: el color de las acciones (botones, enlaces).
//   - Resaltador: amarillo de plumón, SOLO para marcar dónde estás.

import 'package:material_ui/material_ui.dart';

class ColoresUcal {
  // Marca (verde de papel milimetrado)
  static const primario = Color(0xFF1E7F64);
  static const primarioOscuro = Color(0xFF155C48);
  static const primarioSuave = Color(0xFFE2F1EA);

  // Resaltador: se usa poco, para que llame la atención cuando aparece.
  static const resaltador = Color(0xFFE6EE70);

  // Barra lateral (tinta)
  static const lateral = Color(0xFF1D2B53);
  static const lateralHover = Color(0xFF27376A);
  static const lateralTexto = Color(0xFFB3BCD6);
  static const lateralTextoSuave = Color(0xFF7D89AC);

  // Superficies (papel)
  static const fondo = Color(0xFFF3F5F1);
  static const cuadricula = Color(0xFFE3E8E0);
  static const tarjeta = Colors.white;
  static const borde = Color(0xFFDCE2DA);

  // Texto
  static const texto = Color(0xFF1A2230);
  static const textoSuave = Color(0xFF5B6573);

  // Acentos para indicadores y gráficas (tonos de tinta y lápices de color)
  static const azul = Color(0xFF3D5A99);
  static const verde = Color(0xFF2E9E6B);
  static const ambar = Color(0xFFC6862B);
  static const coral = Color(0xFFB4473A);
  static const violeta = Color(0xFF7556A8);
  static const turquesa = Color(0xFF2A8C9C);

  static const serieGraficas = [primario, azul, ambar, coral, violeta, turquesa];

  // Gemini (sus colores propios, para que se reconozca)
  static const geminiAzul = Color(0xFF4285F4);
  static const geminiVioleta = Color(0xFF9B72CB);
  static const degradadoGemini = LinearGradient(
    colors: [geminiAzul, geminiVioleta],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
