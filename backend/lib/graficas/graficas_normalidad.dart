// Gráficos de normalidad Q-Q y P-P (como en SPSS).
//
// Los dos comparan los datos reales con lo que se esperaría si fueran normales.
// Si los puntos caen cerca de la línea diagonal, los datos son aproximadamente
// normales.
//
// Para la "posición esperada" de cada dato usamos la fórmula de Blom, que es
// la que usa SPSS por defecto:  p = (rango - 3/8) / (n + 1/4)

import '../distribuciones/distribuciones.dart';
import '../estadistica/calculos_basicos.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';

/// Proporción de Blom para el dato en la posición [rango] (empieza en 1).
double proporcionDeBlom(int rango, int n) {
  return (rango - 3 / 8) / (n + 1 / 4);
}

/// Q-Q: eje X = valor observado, eje Y = valor que tendría si fuera normal.
Resultado graficaQQ(Dataset datos, int columna) {
  final variable = datos.variables[columna];
  final titulo = 'Gráfico Q-Q normal: ${variable.nombreVisible}';
  final valores = datos.columnaComoNumeros(columna);

  if (valores.length < 5) {
    return Resultado(titulo: titulo, tablas: [], advertencias: ['Se necesitan al menos 5 valores numéricos.']);
  }

  final ordenados = [...valores]..sort();
  final n = ordenados.length;
  final media = calcularMedia(ordenados);
  final desviacion = calcularDesviacion(ordenados);

  final valoresEsperados = <double>[];
  for (var i = 0; i < n; i++) {
    final z = cuantilNormal(proporcionDeBlom(i + 1, n));
    valoresEsperados.add(media + z * desviacion);
  }

  return Resultado(
    titulo: titulo,
    tablas: [],
    interpretacion: _comoLeer,
    grafica: DatosGrafica(
      tipo: TipoGrafica.qqNormal,
      titulo: titulo,
      tituloEjeX: 'Valor observado',
      tituloEjeY: 'Valor normal esperado',
      valoresX: ordenados,
      valoresY: valoresEsperados,
      recta: Recta(intercepto: 0, pendiente: 1),
    ),
  );
}

/// P-P: eje X = probabilidad acumulada observada, eje Y = la esperada si fuera normal.
Resultado graficaPP(Dataset datos, int columna) {
  final variable = datos.variables[columna];
  final titulo = 'Gráfico P-P normal: ${variable.nombreVisible}';
  final valores = datos.columnaComoNumeros(columna);

  if (valores.length < 5) {
    return Resultado(titulo: titulo, tablas: [], advertencias: ['Se necesitan al menos 5 valores numéricos.']);
  }

  final ordenados = [...valores]..sort();
  final n = ordenados.length;
  final media = calcularMedia(ordenados);
  final desviacion = calcularDesviacion(ordenados);

  final observadas = <double>[];
  final esperadas = <double>[];
  for (var i = 0; i < n; i++) {
    observadas.add(proporcionDeBlom(i + 1, n));
    final z = (ordenados[i] - media) / desviacion;
    esperadas.add(probabilidadNormal(z));
  }

  return Resultado(
    titulo: titulo,
    tablas: [],
    interpretacion: _comoLeer,
    grafica: DatosGrafica(
      tipo: TipoGrafica.ppNormal,
      titulo: titulo,
      tituloEjeX: 'Prob. acumulada observada',
      tituloEjeY: 'Prob. acumulada esperada',
      valoresX: observadas,
      valoresY: esperadas,
      recta: Recta(intercepto: 0, pendiente: 1),
    ),
  );
}

const _comoLeer = 'Si los puntos siguen la línea diagonal, los datos son aproximadamente '
    'normales. Una curva en forma de "S" o puntos que se alejan en los extremos indican '
    'asimetría o colas pesadas.';
