// Importar un archivo .xlsx.
//
// Hay dos formas de usarlo:
//   1. importarExcel()       -> lectura directa, sin IA. Busca la tabla dentro
//                               de la primera hoja que tenga datos.
//   2. excelComoTextoParaIA() -> convierte TODAS las hojas y celdas a texto,
//                               incluidas las notas sueltas, para que Gemini
//                               entienda el contexto (modo autollenado).

import 'detectar_tabla.dart';
import 'lector_xlsx.dart';

ResultadoImportacion importarExcel(List<int> bytes) {
  final hojas = leerXlsx(bytes);

  // Usamos la primera hoja que tenga algo escrito.
  HojaExcel? hojaElegida;
  for (final hoja in hojas) {
    if (!hoja.estaVacia) {
      hojaElegida = hoja;
      break;
    }
  }

  if (hojaElegida == null) {
    throw const FormatException('El archivo de Excel no tiene datos.');
  }

  final resultado = construirDatasetDesdeTabla(hojaElegida.filas, nombresConLetras: true);

  // Si hay más hojas con datos, avisamos cuál se usó.
  var hojasConDatos = 0;
  for (final hoja in hojas) {
    if (!hoja.estaVacia) {
      hojasConDatos++;
    }
  }
  if (hojasConDatos > 1) {
    resultado.avisos.insert(
      0,
      'El archivo tiene $hojasConDatos hojas con datos; se importó "${hojaElegida.nombre}". '
      'Para otra hoja, usa "Autollenar con Gemini" e indícale cuál.',
    );
  }

  return resultado;
}

String excelComoTextoParaIA(List<int> bytes) {
  final texto = StringBuffer();

  for (final hoja in leerXlsx(bytes)) {
    texto.writeln('=== Hoja: ${hoja.nombre} ===');

    for (var i = 0; i < hoja.filas.length; i++) {
      final fila = hoja.filas[i];

      // Saltamos filas totalmente vacías para no gastar tokens.
      final tieneAlgo = fila.any((celda) => celda.isNotEmpty);
      if (!tieneAlgo) {
        continue;
      }

      texto.writeln('Fila ${i + 1}: ${fila.join(' | ')}');
    }
    texto.writeln();
  }

  return texto.toString();
}
