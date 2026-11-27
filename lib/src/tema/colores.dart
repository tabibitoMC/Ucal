// Paleta de colores de Ucal.
// Inspirada en dashboards modernos: barra lateral oscura, acento cian,
// fondo claro y tarjetas blancas.

import 'package:material_ui/material_ui.dart';

class ColoresUcal {
  // Marca
  static const primario = Color(0xFF13B5C8); // cian
  static const primarioOscuro = Color(0xFF0E8E9E);
  static const primarioSuave = Color(0xFFE3F7FA);

  // Barra lateral
  static const lateral = Color(0xFF1B2232);
  static const lateralHover = Color(0xFF252E42);
  static const lateralTexto = Color(0xFF97A1B4);

  // Superficies
  static const fondo = Color(0xFFF3F5F9);
  static const tarjeta = Colors.white;
  static const borde = Color(0xFFE5E8EF);

  // Texto
  static const texto = Color(0xFF1F2937);
  static const textoSuave = Color(0xFF6B7280);

  // Acentos para indicadores y gráficas
  static const azul = Color(0xFF3B82F6);
  static const verde = Color(0xFF22C55E);
  static const ambar = Color(0xFFF59E0B);
  static const coral = Color(0xFFF43F5E);
  static const violeta = Color(0xFF8B5CF6);

  static const serieGraficas = [primario, azul, violeta, ambar, verde, coral];

  // Gemini
  static const geminiAzul = Color(0xFF4285F4);
  static const geminiVioleta = Color(0xFF9B72CB);
  static const degradadoGemini = LinearGradient(
    colors: [geminiAzul, geminiVioleta],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
