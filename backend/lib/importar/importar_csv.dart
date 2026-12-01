// Importar un archivo .csv (texto separado por comas, punto y coma o tabulaciones).
//
// Excel en español guarda los CSV con punto y coma (porque la coma es el
// separador decimal). Detectamos solos cuál se usó.

import 'package:csv/csv.dart';

import 'detectar_tabla.dart';

ResultadoImportacion importarCsv(String texto) {
  final separador = detectarSeparador(texto);
  final filasCrudas = CsvDecoder(fieldDelimiter: separador).convert(texto);

  final tabla = <List<String>>[];
  for (final fila in filasCrudas) {
    final filaTexto = <String>[];
    for (final celda in fila) {
      filaTexto.add(celda.toString());
    }
    tabla.add(filaTexto);
  }

  return construirDatasetDesdeTabla(tabla);
}

/// Elige el separador que más aparece en las primeras 30 líneas.
/// Miramos varias líneas porque la primera puede ser un título sin separadores.
String detectarSeparador(String texto) {
  final lineas = texto.split('\n');
  final candidatos = [';', ',', '\t'];
  var mejor = ',';
  var mayorCantidad = 0;

  for (final candidato in candidatos) {
    var cantidad = 0;
    for (var i = 0; i < lineas.length && i < 30; i++) {
      cantidad += candidato.allMatches(lineas[i]).length;
    }
    if (cantidad > mayorCantidad) {
      mayorCantidad = cantidad;
      mejor = candidato;
    }
  }
  return mejor;
}
