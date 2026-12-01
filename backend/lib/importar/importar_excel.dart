// Importar un archivo .xlsx.
//
// Hay dos formas de usarlo:
//   1. importarExcel()       -> lectura directa, sin IA. Busca la tabla dentro
//                               de la hoja elegida (o la primera con datos).
//   2. excelComoTextoParaIA() -> convierte TODAS las hojas y celdas a texto,
//                               incluidas las notas sueltas, para que Gemini
//                               entienda el contexto (modo autollenado).

import 'detectar_tabla.dart';
import 'lector_xlsx.dart';

/// Los nombres de las hojas que tienen algo escrito, en orden.
/// La interfaz los usa para preguntar qué hoja importar.
List<String> hojasConDatos(List<int> bytes) {
  final nombres = <String>[];
  for (final hoja in _hojasNoVacias(leerXlsx(bytes))) {
    nombres.add(hoja.nombre);
  }
  return nombres;
}

List<HojaExcel> _hojasNoVacias(List<HojaExcel> hojas) {
  return hojas.where((hoja) => !hoja.estaVacia).toList();
}

/// Importa la hoja llamada [hoja], o la primera con datos si no se indica.
ResultadoImportacion importarExcel(List<int> bytes, {String? hoja}) {
  final hojas = _hojasNoVacias(leerXlsx(bytes));

  HojaExcel? hojaElegida;
  for (final candidata in hojas) {
    if (hoja == null || candidata.nombre == hoja) {
      hojaElegida = candidata;
      break;
    }
  }

  if (hojaElegida == null) {
    throw FormatException(
      hoja == null ? 'El archivo de Excel no tiene datos.' : 'No se encontró la hoja "$hoja".',
    );
  }

  final resultado = construirDatasetDesdeTabla(hojaElegida.filas, nombresConLetras: true);

  // Si hay más hojas con datos, avisamos cuál se usó.
  if (hojas.length > 1) {
    resultado.avisos.insert(
      0,
      'El archivo tiene ${hojas.length} hojas con datos; se importó "${hojaElegida.nombre}".',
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
