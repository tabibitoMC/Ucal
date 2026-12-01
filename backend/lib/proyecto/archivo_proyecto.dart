// Guardar y abrir proyectos de Ucal (archivos .ucal).
//
// Un .ucal es un archivo de texto en formato JSON con las variables (nombre,
// etiqueta, tipo, nivel, códigos) y todas las filas. Es como el .sav de SPSS.
// Ejemplo:
//   {
//     "formato": "ucal", "version": 1, "nombre": "notas_curso",
//     "variables": [ {"nombre": "nota", "tipo": "numerica", ...} ],
//     "filas": [ ["15", "1"], ["12", "2"] ]
//   }

import 'dart:convert';

import '../modelos/dataset.dart';
import '../modelos/variable.dart';

const versionDelFormato = 1;

/// Convierte el proyecto en texto JSON para guardarlo.
String proyectoComoJson(Dataset datos, String nombreDelProyecto) {
  final variables = <Map<String, dynamic>>[];
  for (final variable in datos.variables) {
    variables.add({
      'nombre': variable.nombre,
      'etiqueta': variable.etiqueta,
      'tipo': variable.tipo.name,
      'nivel': variable.nivel.name,
      'etiquetasDeValor': variable.etiquetasDeValor,
    });
  }

  final proyecto = {
    'formato': 'ucal',
    'version': versionDelFormato,
    'nombre': nombreDelProyecto,
    'guardado': DateTime.now().toIso8601String(),
    'variables': variables,
    'filas': datos.filas,
  };

  // Con sangría para que, si alguien lo abre con el Bloc de notas, se entienda.
  return const JsonEncoder.withIndent('  ').convert(proyecto);
}

/// Lee un proyecto guardado. Lanza FormatException si el archivo no es válido.
Dataset proyectoDesdeJson(String texto) {
  final Map<String, dynamic> proyecto;
  try {
    proyecto = jsonDecode(texto) as Map<String, dynamic>;
  } catch (error) {
    throw const FormatException('El archivo no es un proyecto de Ucal (.ucal).');
  }

  if (proyecto['formato'] != 'ucal') {
    throw const FormatException('El archivo no es un proyecto de Ucal (.ucal).');
  }

  final datos = Dataset();

  for (final guardada in (proyecto['variables'] as List? ?? [])) {
    final etiquetas = <String, String>{};
    final etiquetasGuardadas = guardada['etiquetasDeValor'] as Map? ?? {};
    for (final entrada in etiquetasGuardadas.entries) {
      etiquetas['${entrada.key}'] = '${entrada.value}';
    }

    datos.agregarVariable(Variable(
      nombre: '${guardada['nombre']}',
      etiqueta: '${guardada['etiqueta'] ?? ''}',
      tipo: _tipoDesdeTexto('${guardada['tipo']}'),
      nivel: _nivelDesdeTexto('${guardada['nivel']}'),
      etiquetasDeValor: etiquetas,
    ));
  }

  final filas = proyecto['filas'] as List? ?? [];
  for (var fila = 0; fila < filas.length; fila++) {
    datos.agregarFilaVacia();
    final celdas = filas[fila] as List;

    for (var columna = 0; columna < celdas.length && columna < datos.cantidadDeVariables; columna++) {
      datos.escribirCelda(fila, columna, '${celdas[columna]}');
    }
  }

  return datos;
}

TipoVariable _tipoDesdeTexto(String texto) {
  for (final tipo in TipoVariable.values) {
    if (tipo.name == texto) {
      return tipo;
    }
  }
  return TipoVariable.numerica;
}

NivelMedida _nivelDesdeTexto(String texto) {
  for (final nivel in NivelMedida.values) {
    if (nivel.name == texto) {
      return nivel;
    }
  }
  return NivelMedida.escala;
}
