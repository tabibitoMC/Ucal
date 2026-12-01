// Sacar los datos y resultados de Ucal hacia otros programas.

import 'package:csv/csv.dart';

import '../modelos/dataset.dart';
import '../modelos/resultado.dart';

/// La tabla de datos como CSV con punto y coma, que es lo que abre bien
/// Excel en español (la coma se usa para decimales).
/// Si [usarEtiquetas] es true, en vez de "1" escribe "Hombre".
String datasetComoCsv(Dataset datos, {bool usarEtiquetas = false}) {
  final filas = <List<String>>[];

  final encabezados = <String>[];
  for (final variable in datos.variables) {
    encabezados.add(variable.nombre);
  }
  filas.add(encabezados);

  for (final fila in datos.filas) {
    final celdas = <String>[];
    for (var columna = 0; columna < fila.length; columna++) {
      final valor = fila[columna];
      if (usarEtiquetas) {
        celdas.add(datos.variables[columna].textoDeValor(valor));
      } else {
        celdas.add(valor);
      }
    }
    filas.add(celdas);
  }

  return const CsvEncoder(fieldDelimiter: ';').convert(filas);
}

/// Las tablas de un resultado separadas por tabulaciones. Al pegarlo en
/// Excel o Word, cada valor cae en su propia celda.
String resultadoComoTextoParaPegar(Resultado resultado) {
  final texto = StringBuffer();
  texto.writeln(resultado.titulo);

  for (final tabla in resultado.tablas) {
    texto.writeln();
    texto.writeln(tabla.titulo);
    texto.writeln(tabla.encabezados.join('\t'));
    for (final fila in tabla.filas) {
      texto.writeln(fila.join('\t'));
    }
    if (tabla.nota.isNotEmpty) {
      texto.writeln('Nota: ${tabla.nota}');
    }
  }

  if (resultado.interpretacion.isNotEmpty) {
    texto.writeln();
    texto.writeln('Interpretación: ${resultado.interpretacion}');
  }

  return texto.toString();
}
