// Análisis descriptivo de una variable numérica (como "Explorar" en SPSS).

import '../distribuciones/distribuciones.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'calculos_basicos.dart';
import 'formato.dart';

Resultado analizarDescriptivos(Dataset datos, int columna) {
  final variable = datos.variables[columna];
  final valores = datos.columnaComoNumeros(columna);
  final perdidos = datos.cantidadDeFilas - valores.length;
  final titulo = 'Descriptivos: ${variable.nombreVisible}';

  if (valores.length < 4) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: [
        'Se necesitan al menos 4 valores numéricos (hay ${valores.length}).',
      ],
    );
  }

  // Paso 1: calcular cada medida.
  final n = valores.length;
  final suma = calcularSuma(valores);
  final media = calcularMedia(valores);
  final mediana = calcularMediana(valores);
  final modas = calcularModas(valores);
  final varianza = calcularVarianza(valores);
  final desviacion = calcularDesviacion(valores);
  final errorEstandar = calcularErrorEstandar(valores);
  final minimo = calcularMinimo(valores);
  final maximo = calcularMaximo(valores);
  final q1 = calcularPercentil(valores, 25);
  final q3 = calcularPercentil(valores, 75);
  final asimetria = calcularAsimetria(valores);
  final curtosis = calcularCurtosis(valores);
  final mediaRecortada = calcularMediaRecortada(valores);
  final cv = calcularCoeficienteDeVariacion(valores);
  final tCritico = valorCriticoT((n - 1).toDouble());
  final limiteInferior = media - tCritico * errorEstandar;
  final limiteSuperior = media + tCritico * errorEstandar;

  // Paso 2: armar la tabla.
  final tabla = TablaResultado(
    titulo: 'Estadísticos descriptivos',
    encabezados: ['Medida', 'Valor'],
    filas: [
      ['N válido', '$n'],
      ['N perdidos', '$perdidos'],
      ['Media', formatear(media)],
      ['Error estándar de la media', formatear(errorEstandar)],
      ['IC 95 % de la media: límite inferior', formatear(limiteInferior)],
      ['IC 95 % de la media: límite superior', formatear(limiteSuperior)],
      ['Media recortada al 5 %', formatear(mediaRecortada)],
      ['Mediana', formatear(mediana)],
      ['Moda', _textoModas(modas)],
      ['Desviación estándar', formatear(desviacion)],
      ['Varianza', formatear(varianza)],
      ['Coeficiente de variación', '${formatear(cv, decimales: 2)} %'],
      ['Asimetría', formatear(asimetria)],
      ['Curtosis', formatear(curtosis)],
      ['Mínimo', formatearValor(minimo)],
      ['Máximo', formatearValor(maximo)],
      ['Rango', formatearValor(maximo - minimo)],
      ['Cuartil 1 (P25)', formatear(q1)],
      ['Cuartil 3 (P75)', formatear(q3)],
      ['Rango intercuartílico', formatear(q3 - q1)],
    ],
  );

  // Paso 3: la solución paso a paso.
  final sumaDeCuadrados = calcularSumaDeCuadrados(valores);
  final pasos = [
    PasoSolucion(
      titulo: 'Media',
      formula: 'x̄ = Σx / n',
      sustitucion: 'x̄ = ${formatear(suma)} / $n',
      valor: formatear(media),
      explicacion: 'Se suman todos los valores y se divide entre la cantidad.',
    ),
    PasoSolucion(
      titulo: 'Varianza',
      formula: 's² = Σ(x - x̄)² / (n - 1)',
      sustitucion: 's² = ${formatear(sumaDeCuadrados)} / ${n - 1}',
      valor: formatear(varianza),
      explicacion: 'Promedio de las distancias al cuadrado respecto a la media.',
    ),
    PasoSolucion(
      titulo: 'Desviación estándar',
      formula: 's = √s²',
      sustitucion: 's = √${formatear(varianza)}',
      valor: formatear(desviacion),
      explicacion: 'Cuánto se alejan los datos de la media, en las mismas unidades.',
    ),
    PasoSolucion(
      titulo: 'Error estándar',
      formula: 'EE = s / √n',
      sustitucion: 'EE = ${formatear(desviacion)} / √$n',
      valor: formatear(errorEstandar),
    ),
    PasoSolucion(
      titulo: 'Coeficiente de variación',
      formula: 'CV = s / x̄ · 100 %',
      sustitucion: 'CV = ${formatear(desviacion)} / ${formatear(media)} · 100',
      valor: '${formatear(cv, decimales: 2)} %',
      explicacion: 'Dispersión relativa a la media. Sirve para comparar grupos.',
    ),
    PasoSolucion(
      titulo: 'Intervalo de confianza al 95 %',
      formula: 'x̄ ± t(0.975; n-1) · EE',
      sustitucion: '${formatear(media)} ± ${formatear(tCritico)} · ${formatear(errorEstandar)}',
      valor: '[${formatear(limiteInferior)} ; ${formatear(limiteSuperior)}]',
      explicacion: 'Rango donde probablemente está la media de toda la población.',
    ),
  ];

  // Paso 4: advertencias e interpretación.
  final advertencias = <String>[];
  if (asimetria.abs() > 1) {
    advertencias.add(
      'La asimetría es alta (${formatear(asimetria)}): los datos podrían no ser normales. '
      'Considera reportar la mediana además de la media.',
    );
  }

  final interpretacion =
      'La ${variable.nombreVisible} tiene una media de ${formatear(media, decimales: 2)} '
      'con una desviación estándar de ${formatear(desviacion, decimales: 2)}. '
      'El 50 % central de los datos está entre ${formatear(q1, decimales: 2)} '
      'y ${formatear(q3, decimales: 2)}. ${describirCoeficienteDeVariacion(cv)}';

  return Resultado(
    titulo: titulo,
    tablas: [tabla],
    pasos: pasos,
    advertencias: advertencias,
    interpretacion: interpretacion,
    grafica: DatosGrafica(
      tipo: TipoGrafica.histograma,
      titulo: 'Histograma de ${variable.nombreVisible}',
      tituloEjeX: variable.nombreVisible,
      tituloEjeY: 'Frecuencia',
      valores: valores,
      mostrarCurvaNormal: true,
    ),
  );
}

String _textoModas(List<double> modas) {
  if (modas.isEmpty) {
    return 'No hay (ningún valor se repite)';
  }

  final textos = <String>[];
  for (final moda in modas) {
    textos.add(formatearValor(moda));
  }
  return textos.join(', ');
}
