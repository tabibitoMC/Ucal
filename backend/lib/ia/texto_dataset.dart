// Convierte el Dataset en texto para que Gemini lo pueda leer.

import '../modelos/dataset.dart';
import '../modelos/variable.dart';

/// Máximo de filas que mandamos, para no gastar demasiados tokens.
const _filasMaximas = 300;

String datasetComoTexto(Dataset datos) {
  if (datos.estaVacio) {
    return '(La tabla de datos está vacía.)';
  }

  final texto = StringBuffer();

  texto.writeln('VARIABLES:');
  for (final variable in datos.variables) {
    texto.writeln('- ${_describirVariable(variable)}');
  }

  texto.writeln();
  texto.writeln('DATOS (${datos.cantidadDeFilas} filas):');
  texto.writeln('fila | ${_nombres(datos).join(' | ')}');

  final filasAMostrar =
      datos.cantidadDeFilas < _filasMaximas ? datos.cantidadDeFilas : _filasMaximas;

  for (var i = 0; i < filasAMostrar; i++) {
    final celdas = <String>[];
    for (final celda in datos.filas[i]) {
      celdas.add(celda.isEmpty ? '(vacío)' : celda);
    }
    texto.writeln('${i + 1} | ${celdas.join(' | ')}');
  }

  if (datos.cantidadDeFilas > _filasMaximas) {
    texto.writeln('... (se omitieron ${datos.cantidadDeFilas - _filasMaximas} filas)');
  }

  return texto.toString();
}

List<String> _nombres(Dataset datos) {
  final nombres = <String>[];
  for (final variable in datos.variables) {
    nombres.add(variable.nombre);
  }
  return nombres;
}

String _describirVariable(Variable variable) {
  final partes = <String>[
    variable.nombre,
    'tipo: ${variable.tipo.name}',
    'nivel: ${variable.nivel.name}',
  ];

  if (variable.etiqueta.isNotEmpty) {
    partes.add('etiqueta: "${variable.etiqueta}"');
  }
  if (variable.etiquetasDeValor.isNotEmpty) {
    partes.add('códigos: ${variable.etiquetasDeValor}');
  }

  return partes.join(', ');
}
