// Funciones especiales de matemática.
//
// Esta es la parte "pesada" del proyecto, y la única que no se puede hacer con
// sumas y divisiones normales. Las necesitamos para convertir un estadístico
// (t, F, chi²) en un p-valor.
//
// Los algoritmos son los clásicos del libro "Numerical Recipes" (Press et al.),
// que es lo que usan por dentro casi todos los programas de estadística.
// No hace falta entender cada línea para usar Ucal: lo importante es que están
// probados contra tablas estadísticas en backend/test/distribuciones_test.dart.

import 'dart:math';

const _iteracionesMaximas = 300;
const _precision = 1e-14;
const _numeroMuyPequeno = 1e-300;

/// Logaritmo de la función Gamma: ln Γ(x).
/// Γ(x) generaliza el factorial: Γ(n) = (n-1)!
/// Usamos el logaritmo porque Γ crece tan rápido que se desborda.
/// Método: aproximación de Lanczos.
double logGamma(double x) {
  const coeficientes = [
    76.18009172947146,
    -86.50532032941677,
    24.01409824083091,
    -1.231739572450155,
    0.1208650973866179e-2,
    -0.5395239384953e-5,
  ];

  var y = x;
  var temporal = x + 5.5;
  temporal -= (x + 0.5) * log(temporal);

  var serie = 1.000000000190015;
  for (final coeficiente in coeficientes) {
    y += 1;
    serie += coeficiente / y;
  }

  return -temporal + log(2.5066282746310005 * serie / x);
}

// -----------------------------------------------------------------------------
// Beta incompleta regularizada  I_x(a, b)
// La usan la distribución t de Student y la distribución F.
// -----------------------------------------------------------------------------

/// Calcula I_x(a, b), un valor entre 0 y 1.
double betaIncompletaRegularizada(double x, double a, double b) {
  if (x <= 0) {
    return 0;
  }
  if (x >= 1) {
    return 1;
  }

  // Factor que va delante de la fracción continua.
  final logFactor = logGamma(a + b) -
      logGamma(a) -
      logGamma(b) +
      a * log(x) +
      b * log(1 - x);
  final factor = exp(logFactor);

  // La fracción continua converge rápido solo en una mitad del rango.
  // Si estamos en la otra mitad, usamos la simetría I_x(a,b) = 1 - I_(1-x)(b,a).
  final usarSimetria = x >= (a + 1) / (a + b + 2);

  if (usarSimetria) {
    return 1 - factor * _fraccionContinuaBeta(1 - x, b, a) / b;
  }
  return factor * _fraccionContinuaBeta(x, a, b) / a;
}

/// Fracción continua de la beta incompleta (método de Lentz).
double _fraccionContinuaBeta(double x, double a, double b) {
  final aMasB = a + b;
  final aMasUno = a + 1;
  final aMenosUno = a - 1;

  var c = 1.0;
  var d = 1 - aMasB * x / aMasUno;
  if (d.abs() < _numeroMuyPequeno) {
    d = _numeroMuyPequeno;
  }
  d = 1 / d;
  var resultado = d;

  for (var m = 1; m <= _iteracionesMaximas; m++) {
    final m2 = 2 * m;

    // Paso par de la fracción.
    var coeficiente = m * (b - m) * x / ((aMenosUno + m2) * (a + m2));
    d = 1 + coeficiente * d;
    if (d.abs() < _numeroMuyPequeno) {
      d = _numeroMuyPequeno;
    }
    c = 1 + coeficiente / c;
    if (c.abs() < _numeroMuyPequeno) {
      c = _numeroMuyPequeno;
    }
    d = 1 / d;
    resultado *= d * c;

    // Paso impar de la fracción.
    coeficiente = -(a + m) * (aMasB + m) * x / ((a + m2) * (aMasUno + m2));
    d = 1 + coeficiente * d;
    if (d.abs() < _numeroMuyPequeno) {
      d = _numeroMuyPequeno;
    }
    c = 1 + coeficiente / c;
    if (c.abs() < _numeroMuyPequeno) {
      c = _numeroMuyPequeno;
    }
    d = 1 / d;
    final cambio = d * c;
    resultado *= cambio;

    // Si el cambio ya es casi 1, la fracción convergió.
    if ((cambio - 1).abs() < _precision) {
      break;
    }
  }

  return resultado;
}

// -----------------------------------------------------------------------------
// Gamma incompleta regularizada  P(a, x)
// La usan la distribución chi-cuadrado y la normal.
// -----------------------------------------------------------------------------

/// Calcula P(a, x), un valor entre 0 y 1.
double gammaIncompletaRegularizada(double a, double x) {
  if (x <= 0) {
    return 0;
  }

  // Para x pequeño la serie converge rápido; para x grande, la fracción continua.
  if (x < a + 1) {
    return _serieGamma(a, x);
  }
  return 1 - _fraccionContinuaGamma(a, x);
}

double _serieGamma(double a, double x) {
  var termino = 1 / a;
  var suma = termino;
  var denominador = a;

  for (var n = 1; n <= _iteracionesMaximas; n++) {
    denominador += 1;
    termino *= x / denominador;
    suma += termino;

    if (termino.abs() < suma.abs() * _precision) {
      break;
    }
  }

  return suma * exp(-x + a * log(x) - logGamma(a));
}

double _fraccionContinuaGamma(double a, double x) {
  var b = x + 1 - a;
  var c = 1 / _numeroMuyPequeno;
  var d = 1 / b;
  var resultado = d;

  for (var i = 1; i <= _iteracionesMaximas; i++) {
    final coeficiente = -i * (i - a);
    b += 2;

    d = coeficiente * d + b;
    if (d.abs() < _numeroMuyPequeno) {
      d = _numeroMuyPequeno;
    }
    c = b + coeficiente / c;
    if (c.abs() < _numeroMuyPequeno) {
      c = _numeroMuyPequeno;
    }
    d = 1 / d;
    final cambio = d * c;
    resultado *= cambio;

    if ((cambio - 1).abs() < _precision) {
      break;
    }
  }

  return exp(-x + a * log(x) - logGamma(a)) * resultado;
}
