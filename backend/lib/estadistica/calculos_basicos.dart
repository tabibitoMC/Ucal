// Cálculos básicos que usan todos los análisis.
// Cada función hace una sola cosa y recibe una lista de números.

import 'dart:math';

double calcularSuma(List<double> valores) {
  var suma = 0.0;
  for (final valor in valores) {
    suma += valor;
  }
  return suma;
}

double calcularMedia(List<double> valores) {
  return calcularSuma(valores) / valores.length;
}

double calcularMinimo(List<double> valores) {
  return valores.reduce(min);
}

double calcularMaximo(List<double> valores) {
  return valores.reduce(max);
}

/// Suma de cuadrados: Σ(x - media)²
/// Mide cuánto se alejan los datos de su media, en total.
double calcularSumaDeCuadrados(List<double> valores) {
  final media = calcularMedia(valores);
  var suma = 0.0;

  for (final valor in valores) {
    final diferencia = valor - media;
    suma += diferencia * diferencia;
  }
  return suma;
}

/// Suma de productos cruzados: Sxy = Σ(x - x̄)(y - ȳ)
/// Es la "suma de cuadrados" pero de dos variables a la vez: dice si
/// suben juntas (positiva) o una sube cuando la otra baja (negativa).
double calcularSumaDeProductos(List<double> valoresX, List<double> valoresY) {
  final mediaX = calcularMedia(valoresX);
  final mediaY = calcularMedia(valoresY);
  var suma = 0.0;

  for (var i = 0; i < valoresX.length; i++) {
    suma += (valoresX[i] - mediaX) * (valoresY[i] - mediaY);
  }
  return suma;
}

/// Varianza muestral: s² = Σ(x - media)² / (n - 1)
/// Se divide entre n-1 (no entre n) porque son datos de una muestra.
double calcularVarianza(List<double> valores) {
  return calcularSumaDeCuadrados(valores) / (valores.length - 1);
}

double calcularDesviacion(List<double> valores) {
  return sqrt(calcularVarianza(valores));
}

/// Error estándar de la media: s / √n
/// Indica cuánto variaría la media si repitiéramos el muestreo.
double calcularErrorEstandar(List<double> valores) {
  return calcularDesviacion(valores) / sqrt(valores.length);
}

double calcularMediana(List<double> valores) {
  return calcularPercentil(valores, 50);
}

/// Percentil con el método de SPSS ("promedio ponderado en x(n+1)p").
/// Así los cuartiles salen iguales a los de SPSS.
double calcularPercentil(List<double> valores, double percentil) {
  final ordenados = [...valores]..sort();
  final n = ordenados.length;

  // Posición (empezando en 1) donde cae el percentil.
  final posicion = (n + 1) * percentil / 100;

  if (posicion <= 1) {
    return ordenados.first;
  }
  if (posicion >= n) {
    return ordenados.last;
  }

  // Interpolamos entre el valor de abajo y el de arriba.
  final indiceAbajo = posicion.floor();
  final fraccion = posicion - indiceAbajo;
  final valorAbajo = ordenados[indiceAbajo - 1];
  final valorArriba = ordenados[indiceAbajo];

  return valorAbajo + fraccion * (valorArriba - valorAbajo);
}

/// Devuelve la(s) moda(s): los valores que más se repiten.
/// Si todos aparecen una sola vez, no hay moda y devuelve una lista vacía.
List<double> calcularModas(List<double> valores) {
  final conteo = <double, int>{};
  for (final valor in valores) {
    conteo[valor] = (conteo[valor] ?? 0) + 1;
  }

  var mayorRepeticion = 0;
  for (final repeticiones in conteo.values) {
    if (repeticiones > mayorRepeticion) {
      mayorRepeticion = repeticiones;
    }
  }

  if (mayorRepeticion == 1) {
    return [];
  }

  final modas = <double>[];
  conteo.forEach((valor, repeticiones) {
    if (repeticiones == mayorRepeticion) {
      modas.add(valor);
    }
  });
  modas.sort();
  return modas;
}

/// Asimetría (fórmula de SPSS).
/// 0 = simétrica, positiva = cola a la derecha, negativa = cola a la izquierda.
double calcularAsimetria(List<double> valores) {
  final n = valores.length.toDouble();
  final media = calcularMedia(valores);
  final desviacion = calcularDesviacion(valores);

  var sumaCubos = 0.0;
  for (final valor in valores) {
    final z = (valor - media) / desviacion;
    sumaCubos += z * z * z;
  }

  return n / ((n - 1) * (n - 2)) * sumaCubos;
}

/// Curtosis (fórmula de SPSS, ya restado el 3 de la normal).
/// 0 = como la normal, positiva = más puntiaguda, negativa = más plana.
double calcularCurtosis(List<double> valores) {
  final n = valores.length.toDouble();
  final media = calcularMedia(valores);
  final desviacion = calcularDesviacion(valores);

  var sumaCuartas = 0.0;
  for (final valor in valores) {
    final z = (valor - media) / desviacion;
    sumaCuartas += z * z * z * z;
  }

  final parteA = n * (n + 1) / ((n - 1) * (n - 2) * (n - 3)) * sumaCuartas;
  final parteB = 3 * (n - 1) * (n - 1) / ((n - 2) * (n - 3));
  return parteA - parteB;
}

/// Media recortada al 5 % (como "Explorar" de SPSS).
/// Quita el 5 % de los datos más bajos y el 5 % de los más altos; si el 5 %
/// no es un número entero de casos, el caso del borde cuenta solo en parte.
double calcularMediaRecortada(List<double> valores, {double proporcion = 0.05}) {
  final ordenados = [...valores]..sort();
  final n = ordenados.length;
  final aQuitar = n * proporcion;
  final enteros = aQuitar.floor();
  final fraccion = aQuitar - enteros;

  // Los dos casos del borde pesan (1 - fracción).
  var suma = (1 - fraccion) * (ordenados[enteros] + ordenados[n - enteros - 1]);
  for (var i = enteros + 1; i < n - enteros - 1; i++) {
    suma += ordenados[i];
  }
  return suma / (n * (1 - 2 * proporcion));
}

/// Coeficiente de variación en porcentaje: CV = s / x̄ · 100
double calcularCoeficienteDeVariacion(List<double> valores) {
  return calcularDesviacion(valores) / calcularMedia(valores) * 100;
}
