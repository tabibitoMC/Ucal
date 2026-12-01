// Medidas de posición: cuartiles, deciles y percentiles.
// Responden "¿qué valor deja por debajo al X % de los datos?".
// Se usa el método de SPSS: posición = (n + 1) · p / 100, con interpolación.

import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'calculos_basicos.dart';
import 'formato.dart';

/// Los percentiles que se muestran en la tabla "Percentiles".
const _percentilesComunes = [5, 10, 25, 50, 75, 90, 95];

Resultado analizarMedidasDePosicion(Dataset datos, int columna) {
  final variable = datos.variables[columna];
  final nombre = variable.nombreVisible;
  final valores = datos.columnaComoNumeros(columna);
  final titulo = 'Cuartiles, deciles y percentiles: $nombre';

  if (valores.length < 4) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['Se necesitan al menos 4 valores numéricos (hay ${valores.length}).'],
    );
  }

  final n = valores.length;

  // Paso 1: cuartiles (Q1, Q2 = mediana, Q3) con su interpretación.
  final filasCuartiles = <List<String>>[];
  for (var q = 1; q <= 3; q++) {
    final valor = calcularPercentil(valores, q * 25);
    filasCuartiles.add([
      'Q$q',
      'P${q * 25}',
      formatear((n + 1) * q / 4, decimales: 2),
      formatear(valor),
      'El ${q * 25} % tiene $nombre ≤ ${formatear(valor, decimales: 2)}',
    ]);
  }

  // Paso 2: deciles D1 a D9.
  final filasDeciles = <List<String>>[];
  for (var dec = 1; dec <= 9; dec++) {
    final valor = calcularPercentil(valores, dec * 10);
    filasDeciles.add([
      'D$dec',
      'P${dec * 10}',
      formatear((n + 1) * dec / 10, decimales: 2),
      formatear(valor),
      'El ${dec * 10} % tiene $nombre ≤ ${formatear(valor, decimales: 2)}',
    ]);
  }

  // Paso 3: percentiles habituales (como la tabla de SPSS).
  final filasPercentiles = <List<String>>[];
  for (final p in _percentilesComunes) {
    final valor = calcularPercentil(valores, p.toDouble());
    filasPercentiles.add([
      'P$p',
      formatear((n + 1) * p / 100, decimales: 2),
      formatear(valor),
    ]);
  }

  final q1 = calcularPercentil(valores, 25);
  final q2 = calcularPercentil(valores, 50);
  final q3 = calcularPercentil(valores, 75);
  final rangoIntercuartil = q3 - q1;

  return Resultado(
    titulo: titulo,
    tablas: [
      TablaResultado(
        titulo: 'Cuartiles',
        encabezados: ['Medida', 'Equivale a', 'Posición', 'Valor', 'Interpretación'],
        filas: filasCuartiles,
      ),
      TablaResultado(
        titulo: 'Deciles',
        encabezados: ['Medida', 'Equivale a', 'Posición', 'Valor', 'Interpretación'],
        filas: filasDeciles,
      ),
      TablaResultado(
        titulo: 'Percentiles',
        encabezados: ['Percentil', 'Posición', 'Valor'],
        filas: filasPercentiles,
      ),
      TablaResultado(
        titulo: 'Resumen',
        encabezados: ['Medida', 'Valor'],
        filas: [
          ['N', '$n'],
          ['Rango intercuartílico (Q3 - Q1)', formatear(rangoIntercuartil)],
        ],
      ),
    ],
    pasos: _pasosDelPrimerCuartil(valores, q1),
    interpretacion:
        'La mitad de los casos tiene $nombre de ${formatear(q2, decimales: 2)} o menos (mediana). '
        'El 50 % central de los datos está entre ${formatear(q1, decimales: 2)} y '
        '${formatear(q3, decimales: 2)}, un rango intercuartílico de '
        '${formatear(rangoIntercuartil, decimales: 2)}.',
    grafica: DatosGrafica(
      tipo: TipoGrafica.lineas,
      titulo: 'Deciles de $nombre',
      tituloEjeX: 'Decil',
      tituloEjeY: nombre,
      etiquetas: [for (var dec = 1; dec <= 9; dec++) 'D$dec'],
      alturas: [for (var dec = 1; dec <= 9; dec++) calcularPercentil(valores, dec * 10)],
    ),
  );
}

/// El cálculo del Q1 explicado paso a paso (los demás se hacen igual).
List<PasoSolucion> _pasosDelPrimerCuartil(List<double> valores, double q1) {
  final ordenados = [...valores]..sort();
  final n = ordenados.length;
  final posicion = (n + 1) * 25 / 100;
  final entero = posicion.floor();
  final fraccion = posicion - entero;

  final pasos = [
    PasoSolucion(
      titulo: 'Ordenar los datos',
      formula: 'x(1) ≤ x(2) ≤ … ≤ x(n)',
      sustitucion: 'n = $n datos ordenados de menor a mayor',
      valor: 'Mín = ${formatearValor(ordenados.first)}, Máx = ${formatearValor(ordenados.last)}',
    ),
    PasoSolucion(
      titulo: 'Posición del Q1',
      formula: 'posición = (n + 1) · k / 4',
      sustitucion: 'posición = ($n + 1) · 1 / 4',
      valor: formatear(posicion, decimales: 2),
      explicacion: 'Para un decil se divide entre 10 y para un percentil entre 100.',
    ),
  ];

  if (entero >= 1 && entero < n) {
    final abajo = ordenados[entero - 1];
    final arriba = ordenados[entero];
    pasos.add(PasoSolucion(
      titulo: 'Interpolar',
      formula: 'Q1 = x(e) + f · (x(e+1) - x(e))',
      sustitucion: 'Q1 = ${formatearValor(abajo)} + ${formatear(fraccion, decimales: 2)} · '
          '(${formatearValor(arriba)} - ${formatearValor(abajo)})',
      valor: formatear(q1),
      explicacion: 'e es la parte entera de la posición y f la parte decimal.',
    ));
  }
  return pasos;
}
