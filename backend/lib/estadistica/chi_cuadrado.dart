// Tabla cruzada con prueba Chi-cuadrado de independencia.
// Pregunta que responde: ¿dos variables categóricas están relacionadas?
// Ejemplo: ¿la carrera que eligen depende del sexo?
//
// Idea: si NO hubiera relación, cada celda de la tabla tendría un recuento
// "esperado" (total de su fila × total de su columna / total general).
// Chi² mide cuánto se alejan los recuentos reales de esos esperados.

import 'dart:math';

import '../distribuciones/distribuciones.dart';
import '../graficas/agrupar.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'formato.dart';

Resultado chiCuadrado(Dataset datos, int columnaFilas, int columnaColumnas) {
  final variableFilas = datos.variables[columnaFilas];
  final variableColumnas = datos.variables[columnaColumnas];
  final titulo = 'Chi-cuadrado: ${variableFilas.nombreVisible} × ${variableColumnas.nombreVisible}';

  // Paso 1: contar cada combinación (tabla de recuentos observados).
  final conteo = <String, int>{};
  final categoriasFila = <String>{};
  final categoriasColumna = <String>{};

  for (final fila in datos.filas) {
    final valorFila = fila[columnaFilas];
    final valorColumna = fila[columnaColumnas];
    if (valorFila.isEmpty || valorColumna.isEmpty) {
      continue;
    }

    categoriasFila.add(valorFila);
    categoriasColumna.add(valorColumna);
    final llave = '$valorFila|$valorColumna';
    conteo[llave] = (conteo[llave] ?? 0) + 1;
  }

  final filas = categoriasOrdenadas(categoriasFila);
  final columnas = categoriasOrdenadas(categoriasColumna);

  if (filas.length < 2 || columnas.length < 2) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['Cada variable necesita al menos 2 categorías.'],
    );
  }

  // Matriz de observados: observados[i][j]
  final observados = <List<double>>[];
  for (final categoriaFila in filas) {
    final filaDeConteos = <double>[];
    for (final categoriaColumna in columnas) {
      filaDeConteos.add((conteo['$categoriaFila|$categoriaColumna'] ?? 0).toDouble());
    }
    observados.add(filaDeConteos);
  }

  // Paso 2: totales de filas, de columnas y general.
  final totalesFila = <double>[];
  for (final filaDeConteos in observados) {
    var suma = 0.0;
    for (final valor in filaDeConteos) {
      suma += valor;
    }
    totalesFila.add(suma);
  }

  final totalesColumna = List<double>.filled(columnas.length, 0);
  for (final filaDeConteos in observados) {
    for (var j = 0; j < columnas.length; j++) {
      totalesColumna[j] += filaDeConteos[j];
    }
  }

  var totalGeneral = 0.0;
  for (final total in totalesFila) {
    totalGeneral += total;
  }

  // Paso 3: esperados y Chi².
  var chi2 = 0.0;
  var celdasConEsperadoBajo = 0;
  final esperados = <List<double>>[];

  for (var i = 0; i < filas.length; i++) {
    final filaEsperada = <double>[];
    for (var j = 0; j < columnas.length; j++) {
      final esperado = totalesFila[i] * totalesColumna[j] / totalGeneral;
      filaEsperada.add(esperado);

      final diferencia = observados[i][j] - esperado;
      chi2 += diferencia * diferencia / esperado;

      if (esperado < 5) {
        celdasConEsperadoBajo++;
      }
    }
    esperados.add(filaEsperada);
  }

  final gl = ((filas.length - 1) * (columnas.length - 1)).toDouble();
  final pValor = pValorChiCuadrado(chi2, gl);

  // V de Cramer: fuerza de la relación, de 0 (nada) a 1 (total).
  final menorDimension = min(filas.length, columnas.length) - 1;
  final vCramer = sqrt(chi2 / (totalGeneral * menorDimension));

  // Paso 4: tablas.
  final encabezados = [variableFilas.nombreVisible];
  for (final columna in columnas) {
    encabezados.add(variableColumnas.textoDeValor(columna));
  }
  encabezados.add('Total');

  final filasTabla = <List<String>>[];
  for (var i = 0; i < filas.length; i++) {
    final filaTabla = [variableFilas.textoDeValor(filas[i])];
    for (var j = 0; j < columnas.length; j++) {
      // Observado y, entre paréntesis, el esperado.
      filaTabla.add('${formatearValor(observados[i][j])} (${formatear(esperados[i][j], decimales: 1)})');
    }
    filaTabla.add(formatearValor(totalesFila[i]));
    filasTabla.add(filaTabla);
  }
  final filaTotales = ['Total'];
  for (final total in totalesColumna) {
    filaTotales.add(formatearValor(total));
  }
  filaTotales.add(formatearValor(totalGeneral));
  filasTabla.add(filaTotales);

  final tablaCruzada = TablaResultado(
    titulo: 'Tabla cruzada',
    encabezados: encabezados,
    filas: filasTabla,
    nota: 'En cada celda: recuento observado y, entre paréntesis, el esperado si no hubiera relación.',
  );

  final tablaPrueba = TablaResultado(
    titulo: 'Prueba Chi-cuadrado',
    encabezados: ['', 'Valor', 'gl', 'p'],
    filas: [
      ['Chi-cuadrado de Pearson', formatear(chi2), formatearValor(gl), formatearPValor(pValor)],
      ['V de Cramer', formatear(vCramer), '', ''],
      ['N de casos válidos', formatearValor(totalGeneral), '', ''],
    ],
  );

  // Paso 5: pasos, advertencias e interpretación.
  final pasos = [
    PasoSolucion(
      titulo: 'Recuento esperado de cada celda',
      formula: 'E = (total de la fila × total de la columna) / N',
      sustitucion: 'ej. primera celda: E = ${formatearValor(totalesFila[0])} × '
          '${formatearValor(totalesColumna[0])} / ${formatearValor(totalGeneral)}',
      valor: formatear(esperados[0][0]),
      explicacion: 'Lo que habría en la celda si las variables no tuvieran relación.',
    ),
    PasoSolucion(
      titulo: 'Estadístico Chi²',
      formula: 'χ² = Σ (O - E)² / E',
      sustitucion: 'suma sobre las ${filas.length * columnas.length} celdas',
      valor: formatear(chi2),
    ),
    PasoSolucion(
      titulo: 'Grados de libertad',
      formula: 'gl = (filas - 1) × (columnas - 1)',
      sustitucion: 'gl = (${filas.length} - 1) × (${columnas.length} - 1)',
      valor: formatearValor(gl),
    ),
    PasoSolucion(
      titulo: 'V de Cramer',
      formula: 'V = √(χ² / (N × (min(f, c) - 1)))',
      sustitucion: 'V = √(${formatear(chi2)} / (${formatearValor(totalGeneral)} × $menorDimension))',
      valor: formatear(vCramer),
      explicacion: 'Fuerza de la relación: cerca de 0 = débil, cerca de 1 = fuerte.',
    ),
  ];

  final totalCeldas = filas.length * columnas.length;
  final advertencias = <String>[];
  if (celdasConEsperadoBajo / totalCeldas > 0.2) {
    advertencias.add(
      '$celdasConEsperadoBajo de $totalCeldas celdas tienen un recuento esperado menor que 5 '
      '(más del 20 %). El resultado de Chi² no es confiable: junta categorías o usa la prueba '
      'exacta de Fisher.',
    );
  }

  final interpretacion = 'La relación entre ${variableFilas.nombreVisible} y '
      '${variableColumnas.nombreVisible} ${describirSignificancia(pValor)}, '
      'χ²(${gl.toInt()}) = ${formatear(chi2, decimales: 2)}, V de Cramer = ${formatear(vCramer, decimales: 2)}.';

  // Gráfica: barras agrupadas con los recuentos observados.
  final etiquetas = <String>[];
  for (final categoria in filas) {
    etiquetas.add(variableFilas.textoDeValor(categoria));
  }
  final series = <SerieGrafica>[];
  for (var j = 0; j < columnas.length; j++) {
    final valores = <double>[];
    for (var i = 0; i < filas.length; i++) {
      valores.add(observados[i][j]);
    }
    series.add(SerieGrafica(variableColumnas.textoDeValor(columnas[j]), valores));
  }

  return Resultado(
    titulo: titulo,
    tablas: [tablaCruzada, tablaPrueba],
    pasos: pasos,
    advertencias: advertencias,
    interpretacion: interpretacion,
    grafica: DatosGrafica(
      tipo: TipoGrafica.barrasAgrupadas,
      titulo: 'Recuentos: ${variableFilas.nombreVisible} por ${variableColumnas.nombreVisible}',
      tituloEjeX: variableFilas.nombreVisible,
      tituloEjeY: 'Recuento',
      etiquetas: etiquetas,
      series: series,
    ),
  );
}
