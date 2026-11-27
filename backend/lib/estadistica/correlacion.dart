// Correlación de Pearson entre dos variables numéricas.
// Pregunta que responde: ¿cuando una sube, la otra también sube (o baja)?
// r va de -1 a 1:  cerca de 1 = relación positiva fuerte,
//                  cerca de -1 = relación negativa fuerte,
//                  cerca de 0 = no hay relación lineal.

import 'dart:math';

import '../distribuciones/distribuciones.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import '../graficas/graficas_relacion.dart';
import 'calculos_basicos.dart';
import 'formato.dart';

Resultado correlacionPearson(Dataset datos, int columnaX, int columnaY) {
  final variableX = datos.variables[columnaX];
  final variableY = datos.variables[columnaY];
  final titulo = 'Correlación: ${variableX.nombreVisible} y ${variableY.nombreVisible}';

  // Paso 1: tomar solo las filas donde AMBAS variables tienen número.
  final valoresX = <double>[];
  final valoresY = <double>[];

  for (final fila in datos.filas) {
    final x = convertirANumero(fila[columnaX]);
    final y = convertirANumero(fila[columnaY]);

    if (x != null && y != null) {
      valoresX.add(x);
      valoresY.add(y);
    }
  }

  final n = valoresX.length;
  if (n < 3) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['Se necesitan al menos 3 filas con ambas variables completas (hay $n).'],
    );
  }

  // Paso 2: sumas de productos cruzados y de cuadrados.
  final mediaX = calcularMedia(valoresX);
  final mediaY = calcularMedia(valoresY);

  var sumaProductos = 0.0;
  for (var i = 0; i < n; i++) {
    sumaProductos += (valoresX[i] - mediaX) * (valoresY[i] - mediaY);
  }
  final sumaCuadradosX = calcularSumaDeCuadrados(valoresX);
  final sumaCuadradosY = calcularSumaDeCuadrados(valoresY);

  if (sumaCuadradosX == 0 || sumaCuadradosY == 0) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['Una de las variables tiene siempre el mismo valor; no se puede correlacionar.'],
    );
  }

  // Paso 3: r de Pearson.
  final r = sumaProductos / sqrt(sumaCuadradosX * sumaCuadradosY);

  // Paso 4: ¿es significativa? Se convierte r en un t.
  final gl = (n - 2).toDouble();
  final t = r * sqrt(gl) / sqrt(1 - r * r);
  final pValor = pValorT(t, gl);

  final tabla = TablaResultado(
    titulo: 'Correlaciones',
    encabezados: ['', 'Valor'],
    filas: [
      ['r de Pearson', formatear(r)],
      ['r² (varianza compartida)', formatear(r * r)],
      ['p (bilateral)', formatearPValor(pValor)],
      ['N', '$n'],
    ],
  );

  final pasos = [
    PasoSolucion(
      titulo: 'Suma de productos cruzados',
      formula: 'Sxy = Σ(x - x̄)(y - ȳ)',
      sustitucion: 'x̄ = ${formatear(mediaX)}, ȳ = ${formatear(mediaY)}',
      valor: formatear(sumaProductos),
    ),
    PasoSolucion(
      titulo: 'Coeficiente r',
      formula: 'r = Sxy / √(Sxx · Syy)',
      sustitucion:
          'r = ${formatear(sumaProductos)} / √(${formatear(sumaCuadradosX)} · ${formatear(sumaCuadradosY)})',
      valor: formatear(r),
    ),
    PasoSolucion(
      titulo: 'Estadístico t',
      formula: 't = r · √(n - 2) / √(1 - r²)',
      sustitucion: 't = ${formatear(r)} · √$gl / √(1 - ${formatear(r * r)})',
      valor: formatear(t),
    ),
    PasoSolucion(
      titulo: 'p-valor',
      formula: 'p = P(|T| ≥ |t|) con gl = n - 2',
      sustitucion: 'gl = ${gl.toInt()}',
      valor: formatearPValor(pValor),
    ),
  ];

  final interpretacion =
      'Hay una correlación ${_describirFuerza(r)} ${r >= 0 ? 'positiva' : 'negativa'} '
      '(r = ${formatear(r, decimales: 2)}) que ${describirSignificancia(pValor)}.';

  return Resultado(
    titulo: titulo,
    tablas: [tabla],
    pasos: pasos,
    advertencias: [
      if (n < 30) 'Con menos de 30 casos, un solo dato extremo puede cambiar mucho el r. Revisa el diagrama de dispersión.',
    ],
    interpretacion: interpretacion,
    grafica: DatosGrafica(
      tipo: TipoGrafica.dispersion,
      titulo: '${variableX.nombreVisible} vs ${variableY.nombreVisible}',
      tituloEjeX: variableX.nombreVisible,
      tituloEjeY: variableY.nombreVisible,
      valoresX: valoresX,
      valoresY: valoresY,
      recta: calcularRectaDeRegresion(valoresX, valoresY),
    ),
  );
}

/// Escala orientativa de Cohen para el tamaño de r.
String _describirFuerza(double r) {
  final absoluto = r.abs();

  if (absoluto >= 0.5) {
    return 'fuerte';
  }
  if (absoluto >= 0.3) {
    return 'moderada';
  }
  if (absoluto >= 0.1) {
    return 'débil';
  }
  return 'casi nula';
}
