// Tabla de frecuencias de una variable (como "Frecuencias" en SPSS).
// Sirve para cualquier tipo de variable, sobre todo nominales y ordinales.

import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'formato.dart';

Resultado analizarFrecuencias(Dataset datos, int columna) {
  final variable = datos.variables[columna];
  final valores = datos.columnaComoTexto(columna);
  final total = datos.cantidadDeFilas;
  final validos = valores.length;
  final perdidos = total - validos;
  final titulo = 'Frecuencias: ${variable.nombreVisible}';

  if (validos == 0) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['La variable no tiene valores.'],
    );
  }

  // Paso 1: contar cuántas veces aparece cada valor.
  final conteo = <String, int>{};
  for (final valor in valores) {
    conteo[valor] = (conteo[valor] ?? 0) + 1;
  }

  // Paso 2: ordenar las categorías (por número si se puede, si no alfabético).
  final categorias = conteo.keys.toList();
  categorias.sort(_compararCategorias);

  // Paso 3: armar las filas con porcentajes.
  final filas = <List<String>>[];
  final etiquetas = <String>[];
  final alturas = <double>[];
  var acumulado = 0.0;

  for (final categoria in categorias) {
    final frecuencia = conteo[categoria]!;
    final porcentaje = frecuencia / total * 100;
    final porcentajeValido = frecuencia / validos * 100;
    acumulado += porcentajeValido;

    final nombre = variable.textoDeValor(categoria);
    filas.add([
      nombre,
      '$frecuencia',
      formatear(porcentaje, decimales: 1),
      formatear(porcentajeValido, decimales: 1),
      formatear(acumulado, decimales: 1),
    ]);

    etiquetas.add(nombre);
    alturas.add(frecuencia.toDouble());
  }

  filas.add(['Total válido', '$validos', formatear(validos / total * 100, decimales: 1), '100.0', '']);
  if (perdidos > 0) {
    filas.add(['Perdidos', '$perdidos', formatear(perdidos / total * 100, decimales: 1), '', '']);
  }

  final tabla = TablaResultado(
    titulo: variable.nombreVisible,
    encabezados: ['Valor', 'Frecuencia', 'Porcentaje', '% válido', '% acumulado'],
    filas: filas,
  );

  // Paso 4: un paso de ejemplo con la categoría más frecuente.
  final masFrecuente = _categoriaMasFrecuente(conteo);
  final frecuenciaMayor = conteo[masFrecuente]!;
  final pasos = [
    PasoSolucion(
      titulo: 'Porcentaje válido de "${variable.textoDeValor(masFrecuente)}"',
      formula: '% = frecuencia / n válidos × 100',
      sustitucion: '% = $frecuenciaMayor / $validos × 100',
      valor: '${formatear(frecuenciaMayor / validos * 100, decimales: 1)} %',
      explicacion: 'El % válido no cuenta las celdas vacías; el % normal sí.',
    ),
  ];

  final advertencias = <String>[];
  if (categorias.length > 15) {
    advertencias.add(
      'La variable tiene ${categorias.length} valores distintos. '
      'Si es numérica continua, los Descriptivos o un histograma la resumen mejor.',
    );
  }

  return Resultado(
    titulo: titulo,
    tablas: [tabla],
    pasos: pasos,
    advertencias: advertencias,
    interpretacion:
        'La categoría más frecuente es "${variable.textoDeValor(masFrecuente)}" '
        'con $frecuenciaMayor casos (${formatear(frecuenciaMayor / validos * 100, decimales: 1)} % de los válidos).',
    grafica: DatosGrafica(
      tipo: TipoGrafica.barras,
      titulo: 'Frecuencias de ${variable.nombreVisible}',
      tituloEjeX: variable.nombreVisible,
      tituloEjeY: 'Frecuencia',
      etiquetas: etiquetas,
      alturas: alturas,
    ),
  );
}

/// Ordena "2" antes que "10" (como números) y "Alto" antes que "Bajo" (como texto).
int _compararCategorias(String a, String b) {
  final numeroA = convertirANumero(a);
  final numeroB = convertirANumero(b);

  if (numeroA != null && numeroB != null) {
    return numeroA.compareTo(numeroB);
  }
  return a.compareTo(b);
}

String _categoriaMasFrecuente(Map<String, int> conteo) {
  var mejorCategoria = conteo.keys.first;

  for (final categoria in conteo.keys) {
    if (conteo[categoria]! > conteo[mejorCategoria]!) {
      mejorCategoria = categoria;
    }
  }
  return mejorCategoria;
}
