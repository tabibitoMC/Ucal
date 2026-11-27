// Diagrama de dispersión: relación entre dos variables numéricas.
// Sin grupos dibuja la recta de regresión; con grupos pinta cada grupo de un color.

import '../estadistica/calculos_basicos.dart';
import '../estadistica/formato.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'graficas_numericas.dart' show sinVariable;

Resultado graficaDispersion(Dataset datos, int columnaX, int columnaY, int columnaGrupo) {
  final variableX = datos.variables[columnaX];
  final variableY = datos.variables[columnaY];
  final hayGrupos = columnaGrupo != sinVariable;
  var titulo = 'Dispersión: ${variableY.nombreVisible} vs ${variableX.nombreVisible}';

  // Paso 1: tomar las filas donde X e Y son números.
  final valoresX = <double>[];
  final valoresY = <double>[];
  final grupos = <String>[];

  for (final fila in datos.filas) {
    final x = convertirANumero(fila[columnaX]);
    final y = convertirANumero(fila[columnaY]);
    if (x == null || y == null) {
      continue;
    }

    // Con grupos, también saltamos las filas sin grupo.
    var grupo = '';
    if (hayGrupos) {
      grupo = fila[columnaGrupo];
      if (grupo.isEmpty) {
        continue;
      }
      grupo = datos.variables[columnaGrupo].textoDeValor(grupo);
    }

    valoresX.add(x);
    valoresY.add(y);
    grupos.add(grupo);
  }

  if (valoresX.length < 3) {
    return Resultado(titulo: titulo, tablas: [], advertencias: ['Se necesitan al menos 3 filas con X e Y completas.']);
  }

  // Paso 2a: con grupos, solo los puntos de colores.
  if (hayGrupos) {
    titulo = '$titulo por ${datos.variables[columnaGrupo].nombreVisible}';
    return Resultado(
      titulo: titulo,
      tablas: [],
      grafica: DatosGrafica(
        tipo: TipoGrafica.dispersion,
        titulo: titulo,
        tituloEjeX: variableX.nombreVisible,
        tituloEjeY: variableY.nombreVisible,
        valoresX: valoresX,
        valoresY: valoresY,
        gruposDePuntos: grupos,
      ),
    );
  }

  // Paso 2b: sin grupos, calculamos la recta de regresión.
  final recta = calcularRectaDeRegresion(valoresX, valoresY);
  final r2 = calcularR2(valoresX, valoresY, recta);

  return Resultado(
    titulo: titulo,
    tablas: [
      TablaResultado(
        titulo: 'Recta de ajuste',
        encabezados: ['Ecuación', 'R²', 'N'],
        filas: [
          [
            'y = ${formatear(recta.intercepto)} + ${formatear(recta.pendiente)}·x',
            formatear(r2),
            '${valoresX.length}',
          ],
        ],
      ),
    ],
    pasos: [
      PasoSolucion(
        titulo: 'Pendiente',
        formula: 'b = Σ(x - x̄)(y - ȳ) / Σ(x - x̄)²',
        sustitucion: 'b',
        valor: formatear(recta.pendiente),
        explicacion: 'Cuánto sube Y (en promedio) cuando X sube 1.',
      ),
      PasoSolucion(
        titulo: 'Intercepto',
        formula: 'a = ȳ - b · x̄',
        sustitucion: 'a = ${formatear(calcularMedia(valoresY))} - ${formatear(recta.pendiente)} · ${formatear(calcularMedia(valoresX))}',
        valor: formatear(recta.intercepto),
      ),
    ],
    interpretacion: 'La recta explica el ${formatear(r2 * 100, decimales: 1)} % de la variación '
        'de ${variableY.nombreVisible} (R² = ${formatear(r2, decimales: 2)}).',
    grafica: DatosGrafica(
      tipo: TipoGrafica.dispersion,
      titulo: titulo,
      tituloEjeX: variableX.nombreVisible,
      tituloEjeY: variableY.nombreVisible,
      valoresX: valoresX,
      valoresY: valoresY,
      recta: recta,
    ),
  );
}

/// Recta de mínimos cuadrados: la que pasa más cerca de todos los puntos.
Recta calcularRectaDeRegresion(List<double> valoresX, List<double> valoresY) {
  final mediaX = calcularMedia(valoresX);
  final mediaY = calcularMedia(valoresY);

  var sumaProductos = 0.0;
  for (var i = 0; i < valoresX.length; i++) {
    sumaProductos += (valoresX[i] - mediaX) * (valoresY[i] - mediaY);
  }
  final sumaCuadradosX = calcularSumaDeCuadrados(valoresX);

  // Si todos los X son iguales no hay recta posible: la dejamos horizontal.
  if (sumaCuadradosX == 0) {
    return Recta(intercepto: mediaY, pendiente: 0);
  }

  final pendiente = sumaProductos / sumaCuadradosX;
  final intercepto = mediaY - pendiente * mediaX;
  return Recta(intercepto: intercepto, pendiente: pendiente);
}

/// R²: qué parte de la variación de Y explica la recta (0 = nada, 1 = todo).
double calcularR2(List<double> valoresX, List<double> valoresY, Recta recta) {
  final sumaCuadradosTotal = calcularSumaDeCuadrados(valoresY);
  if (sumaCuadradosTotal == 0) {
    return 0;
  }

  var sumaCuadradosError = 0.0;
  for (var i = 0; i < valoresX.length; i++) {
    final error = valoresY[i] - recta.evaluar(valoresX[i]);
    sumaCuadradosError += error * error;
  }

  return 1 - sumaCuadradosError / sumaCuadradosTotal;
}
