// Distribuciones de probabilidad: convierten un estadístico en un p-valor.
//
// Recordatorio rápido:
//   p-valor = probabilidad de obtener un resultado igual o más extremo
//             si en realidad NO hubiera diferencia (hipótesis nula).
//   Si p < 0.05, normalmente se rechaza la hipótesis nula.

import 'dart:math';

import 'funciones_especiales.dart';

/// Probabilidad acumulada de la normal estándar: P(Z <= z).
double probabilidadNormal(double z) {
  // Relación con la gamma incompleta: erf(x) = P(1/2, x²)
  final x = z / sqrt2;
  final erf = gammaIncompletaRegularizada(0.5, x * x);

  if (x >= 0) {
    return 0.5 * (1 + erf);
  }
  return 0.5 * (1 - erf);
}

/// Altura de la campana normal en x (función de densidad).
/// Se usa para dibujar la curva normal encima del histograma.
double densidadNormal(double x, double media, double desviacion) {
  final z = (x - media) / desviacion;
  return exp(-0.5 * z * z) / (desviacion * sqrt(2 * pi));
}

/// Cuantil de la normal estándar: el z tal que P(Z <= z) = p.
/// Ejemplo: cuantilNormal(0.975) ≈ 1.96
/// Método: búsqueda binaria, igual que en valorCriticoT.
double cuantilNormal(double p) {
  var bajo = -10.0;
  var alto = 10.0;

  for (var intento = 0; intento < 100; intento++) {
    final medio = (bajo + alto) / 2;

    if (probabilidadNormal(medio) < p) {
      bajo = medio;
    } else {
      alto = medio;
    }
  }

  return (bajo + alto) / 2;
}

/// p-valor bilateral de la t de Student.
/// Se usa en pruebas t y en la correlación de Pearson.
double pValorT(double t, double gradosLibertad) {
  final x = gradosLibertad / (gradosLibertad + t * t);
  return betaIncompletaRegularizada(x, gradosLibertad / 2, 0.5);
}

/// Valor crítico de t: el t que deja una probabilidad [alfa] repartida en
/// las dos colas. Para alfa = 0.05 da el famoso "t de tabla" del IC 95 %.
///
/// Método: búsqueda binaria. Probamos un t, vemos su p-valor, y vamos
/// acercando el intervalo hasta que el p-valor sea igual a alfa.
double valorCriticoT(double gradosLibertad, {double alfa = 0.05}) {
  var bajo = 0.0;
  var alto = 1000.0;

  for (var intento = 0; intento < 100; intento++) {
    final medio = (bajo + alto) / 2;

    // Si el p-valor todavía es mayor que alfa, el t tiene que ser más grande.
    if (pValorT(medio, gradosLibertad) > alfa) {
      bajo = medio;
    } else {
      alto = medio;
    }
  }

  return (bajo + alto) / 2;
}

/// p-valor (cola derecha) de la F de Fisher.
/// Se usa en ANOVA y en la prueba de Levene.
double pValorF(double f, double glNumerador, double glDenominador) {
  if (f <= 0) {
    return 1;
  }
  final x = glDenominador / (glDenominador + glNumerador * f);
  return betaIncompletaRegularizada(x, glDenominador / 2, glNumerador / 2);
}

/// p-valor (cola derecha) de la chi-cuadrado.
/// Se usa en tablas cruzadas.
double pValorChiCuadrado(double chiCuadrado, double gradosLibertad) {
  if (chiCuadrado <= 0) {
    return 1;
  }
  return 1 - gammaIncompletaRegularizada(gradosLibertad / 2, chiCuadrado / 2);
}
