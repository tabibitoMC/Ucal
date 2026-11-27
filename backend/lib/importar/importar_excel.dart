// Importar un archivo .xlsx.
//
// Hay dos formas de usarlo:
//   1. importarExcel()       -> lectura directa, sin IA (primera hoja, primera
//                               fila = nombres). Sirve para Excels "limpios".
//   2. excelComoTextoParaIA() -> convierte TODAS las hojas y celdas a texto,
//                               incluidas las notas sueltas, para que Gemini
//                               entienda el contexto (modo autollenado).

import 'package:excel/excel.dart';

import '../modelos/dataset.dart';
import 'deducir_variables.dart';

Dataset importarExcel(List<int> bytes) {
  final libro = Excel.decodeBytes(bytes);
  final primeraHoja = libro.tables.values.first;
  final tabla = _hojaComoTabla(primeraHoja);

  return construirDatasetDesdeTabla(tabla);
}

String excelComoTextoParaIA(List<int> bytes) {
  final libro = Excel.decodeBytes(bytes);
  final texto = StringBuffer();

  libro.tables.forEach((nombreHoja, hoja) {
    texto.writeln('=== Hoja: $nombreHoja ===');

    final tabla = _hojaComoTabla(hoja);
    for (var i = 0; i < tabla.length; i++) {
      final fila = tabla[i];

      // Saltamos filas totalmente vacías para no gastar tokens.
      final tieneAlgo = fila.any((celda) => celda.isNotEmpty);
      if (!tieneAlgo) {
        continue;
      }

      texto.writeln('Fila ${i + 1}: ${fila.join(' | ')}');
    }
    texto.writeln();
  });

  return texto.toString();
}

/// Pasa una hoja de Excel a una lista de filas de texto.
List<List<String>> _hojaComoTabla(Sheet hoja) {
  final tabla = <List<String>>[];

  for (final fila in hoja.rows) {
    final filaTexto = <String>[];
    for (final celda in fila) {
      filaTexto.add(celda?.value?.toString() ?? '');
    }
    tabla.add(filaTexto);
  }
  return tabla;
}
