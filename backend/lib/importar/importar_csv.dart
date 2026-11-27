// Importar un archivo .csv a un Dataset.
// La librería "csv" detecta sola si el separador es coma o punto y coma
// (Excel en español guarda los CSV con punto y coma).

import 'package:csv/csv.dart';

import '../modelos/dataset.dart';
import 'deducir_variables.dart';

/// Convierte el texto de un CSV en un Dataset.
/// La primera fila se usa como nombres de variables.
Dataset importarCsv(String texto) {
  final filasCrudas = csv.decode(texto);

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
