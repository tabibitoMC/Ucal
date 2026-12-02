// Regresión lineal simple: ŷ = a + b·x
// Pregunta que responde: ¿cuánto cambia Y por cada unidad que aumenta X?
// y ¿qué valor de Y se espera para un X dado?
// Las tablas siguen el formato de SPSS (Resumen, ANOVA y Coeficientes).

import 'dart:math';

import '../distribuciones/distribuciones.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'calculos_basicos.dart';
import 'formato.dart';

Resultado regresionLinealSimple(Dataset datos, int columnaX, int columnaY) {
  final nombreX = datos.variables[columnaX].nombreVisible;
  final nombreY = datos.variables[columnaY].nombreVisible;
  final titulo = 'Regresión lineal: $nombreY según $nombreX';

  // Paso 1: solo filas con ambos valores.
  final pares = datos.paresDeNumeros(columnaX, columnaY);
  final xs = pares.x;
  final ys = pares.y;

  final n = xs.length;
  if (n < 3) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['Se necesitan al menos 3 filas con ambas variables (hay $n).'],
    );
  }

  final mediaX = calcularMedia(xs);
  final mediaY = calcularMedia(ys);
  final sxx = calcularSumaDeCuadrados(xs);
  final syy = calcularSumaDeCuadrados(ys);
  if (sxx == 0 || syy == 0) {
    final constante = sxx == 0 ? nombreX : nombreY;
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['$constante tiene siempre el mismo valor; no se puede ajustar una recta.'],
    );
  }

  final sxy = calcularSumaDeProductos(xs, ys);

  // Paso 2: pendiente e intercepto por mínimos cuadrados.
  final b = sxy / sxx;
  final a = mediaY - b * mediaX;

  // Paso 3: descomponer la variación de Y.
  final scTotal = syy;
  final scRegresion = b * sxy;
  final scResiduo = scTotal - scRegresion;
  final glResiduo = n - 2;
  final mcResiduo = scResiduo / glResiduo;
  final r2 = scTotal == 0 ? 0.0 : scRegresion / scTotal;
  final r2Ajustado = 1 - (1 - r2) * (n - 1) / glResiduo;
  final errorEstimacion = sqrt(mcResiduo);
  final f = scRegresion / mcResiduo;
  final pF = pValorF(f, 1, glResiduo.toDouble());

  // Paso 4: errores típicos y pruebas t de los coeficientes.
  final errorB = sqrt(mcResiduo / sxx);
  final errorA = sqrt(mcResiduo * (1 / n + mediaX * mediaX / sxx));
  final tB = b / errorB;
  final tA = a / errorA;
  final pB = pValorT(tB, glResiduo.toDouble());
  final pA = pValorT(tA, glResiduo.toDouble());

  final ecuacion = 'ŷ = ${formatear(a)} ${b < 0 ? '-' : '+'} ${formatear(b.abs())}·x';
  final xEjemplo = mediaX.roundToDouble();
  final yEjemplo = a + b * xEjemplo;

  final tablas = [
    TablaResultado(
      titulo: 'Resumen del modelo',
      encabezados: ['R', 'R²', 'R² ajustado', 'Error estándar de la estimación'],
      filas: [
        [formatear(sqrt(r2)), formatear(r2), formatear(r2Ajustado), formatear(errorEstimacion)],
      ],
    ),
    TablaResultado(
      titulo: 'ANOVA',
      encabezados: ['Fuente', 'Suma de cuadrados', 'gl', 'Media cuadrática', 'F', 'Sig.'],
      filas: [
        ['Regresión', formatear(scRegresion), '1', formatear(scRegresion), formatear(f), formatearPValor(pF)],
        ['Residuo', formatear(scResiduo), '$glResiduo', formatear(mcResiduo), '', ''],
        ['Total', formatear(scTotal), '${n - 1}', '', '', ''],
      ],
    ),
    TablaResultado(
      titulo: 'Coeficientes',
      encabezados: ['', 'B', 'Error típico', 't', 'Sig.'],
      filas: [
        ['(Constante) a', formatear(a), formatear(errorA), formatear(tA), formatearPValor(pA)],
        ['$nombreX (pendiente b)', formatear(b), formatear(errorB), formatear(tB), formatearPValor(pB)],
      ],
    ),
  ];

  final pasos = [
    PasoSolucion(
      titulo: 'Sumas de cuadrados y productos',
      formula: 'Sxx = Σ(x - x̄)²,  Sxy = Σ(x - x̄)(y - ȳ)',
      sustitucion: 'x̄ = ${formatear(mediaX)}, ȳ = ${formatear(mediaY)}',
      valor: 'Sxx = ${formatear(sxx)}, Sxy = ${formatear(sxy)}',
    ),
    PasoSolucion(
      titulo: 'Pendiente',
      formula: 'b = Sxy / Sxx',
      sustitucion: 'b = ${formatear(sxy)} / ${formatear(sxx)}',
      valor: formatear(b),
      explicacion: 'Cuánto cambia Y, en promedio, cuando X aumenta en 1.',
    ),
    PasoSolucion(
      titulo: 'Intercepto',
      formula: 'a = ȳ - b · x̄',
      sustitucion: 'a = ${formatear(mediaY)} - ${formatear(b)} · ${formatear(mediaX)}',
      valor: formatear(a),
      explicacion: 'El valor de Y que predice la recta cuando X = 0.',
    ),
    PasoSolucion(
      titulo: 'Ecuación de regresión',
      formula: 'ŷ = a + b·x',
      sustitucion: 'Ejemplo con x = ${formatearValor(xEjemplo)}: ŷ = ${formatear(a)} + ${formatear(b)} · ${formatearValor(xEjemplo)}',
      valor: ecuacion,
    ),
    PasoSolucion(
      titulo: 'Coeficiente de determinación',
      formula: 'R² = SC regresión / SC total',
      sustitucion: 'R² = ${formatear(scRegresion)} / ${formatear(scTotal)}',
      valor: formatear(r2),
      explicacion: 'Proporción de la variación de Y que explica X.',
    ),
    PasoSolucion(
      titulo: 'Prueba F del modelo',
      formula: 'F = MC regresión / MC residuo',
      sustitucion: 'F = ${formatear(scRegresion)} / ${formatear(mcResiduo)}, gl = 1 y $glResiduo',
      valor: '${formatear(f)} (p ${formatearPValorConSigno(pF)})',
    ),
  ];

  final sentido = b >= 0 ? 'aumenta' : 'disminuye';
  final interpretacion =
      'La ecuación es $ecuacion. Por cada unidad que aumenta $nombreX, $nombreY $sentido en '
      'promedio ${formatear(b.abs(), decimales: 2)}. El modelo explica el '
      '${formatear(r2 * 100, decimales: 1)} % de la variación de $nombreY y ${describirSignificancia(pF)}. '
      'Por ejemplo, para $nombreX = ${formatearValor(xEjemplo)} se espera $nombreY ≈ ${formatear(yEjemplo, decimales: 2)}.';

  return Resultado(
    titulo: titulo,
    tablas: tablas,
    pasos: pasos,
    advertencias: [
      if (scResiduo.abs() < 1e-9 * scTotal)
        'Los puntos caen exactamente sobre la recta (ajuste perfecto): F y t no tienen límite. '
            'Con datos reales esto es muy raro; revisa si una variable se calculó a partir de la otra.',
      if (r2 < 0.3) 'El R² es bajo: la recta predice poco. Revisa el diagrama de dispersión.',
      'No predigas fuera del rango observado de $nombreX '
          '(${formatearValor(calcularMinimo(xs))} a ${formatearValor(calcularMaximo(xs))}).',
    ],
    interpretacion: interpretacion,
    grafica: DatosGrafica(
      tipo: TipoGrafica.dispersion,
      titulo: '$nombreY según $nombreX',
      tituloEjeX: nombreX,
      tituloEjeY: nombreY,
      valoresX: xs,
      valoresY: ys,
      recta: Recta(intercepto: a, pendiente: b),
    ),
  );
}
