// Intervalos de clase "como en clase": la forma en que se agrupan los datos
// cuantitativos a mano en los cursos de Estadística Descriptiva.
//
//   1. Rango:      R = máximo - mínimo
//   2. Sturges:    k = 1 + 3.322 · log10(n)   (redondeado)
//   3. Amplitud:   A = R / k                  (redondeada HACIA ARRIBA)
//   4. Intervalos: [Li ; Ls) empezando en el mínimo, el último cerrado.
//      Si al redondear A sobran intervalos vacíos al final (pasa con datos
//      enteros como edades), se usan solo los necesarios: k = R / A.
//
// Lo usan la "Tabla de frecuencias por intervalos" y las gráficas de
// polígono y ojiva, así las tres muestran exactamente los mismos intervalos.

import 'dart:math';

class IntervaloDeClase {
  final double limiteInferior;
  final double limiteSuperior;
  final int frecuencia;

  IntervaloDeClase(this.limiteInferior, this.limiteSuperior, this.frecuencia);

  /// Marca de clase: el punto medio del intervalo (xi).
  double get marca => (limiteInferior + limiteSuperior) / 2;
}

class TablaDeIntervalos {
  final int n;
  final double minimo;
  final double maximo;
  final double rango;

  /// k sin redondear, para mostrar la cuenta en el paso a paso.
  final double kExacto;

  /// k que sale de Sturges (redondeado).
  final int kSturges;

  /// k que realmente se usa (puede ser menor si sobraban intervalos vacíos).
  final int k;

  /// R / k sin redondear, también para el paso a paso.
  final double amplitudExacta;
  final double amplitud;

  /// Cuántos decimales tienen los datos (la amplitud se redondea a eso).
  final int decimales;
  final List<IntervaloDeClase> intervalos;

  TablaDeIntervalos({
    required this.n,
    required this.minimo,
    required this.maximo,
    required this.rango,
    required this.kExacto,
    required this.kSturges,
    required this.k,
    required this.amplitudExacta,
    required this.amplitud,
    required this.decimales,
    required this.intervalos,
  });
}

/// Regla de Sturges con logaritmo en base 10 (la que se enseña en clase).
double sturgesExacto(int n) {
  return 1 + 3.322 * log(n) / ln10;
}

/// Cuántos decimales usan los datos (máximo 4). 17 -> 0, 2.5 -> 1, 3.25 -> 2.
int contarDecimales(List<double> valores) {
  var mayor = 0;
  for (final valor in valores) {
    mayor = max(mayor, _decimalesDe(valor));
  }
  return mayor;
}

/// Decimales de un solo número: se multiplica por 10 hasta que sea entero.
int _decimalesDe(double valor) {
  for (var decimales = 0; decimales < 4; decimales++) {
    final escalado = valor * pow(10, decimales);
    if ((escalado - escalado.round()).abs() < 1e-9) {
      return decimales;
    }
  }
  return 4;
}

/// Redondea hacia arriba a la precisión de los datos: 2.14 con 0 decimales -> 3.
double redondearHaciaArriba(double numero, int decimales) {
  final factor = pow(10, decimales).toDouble();
  // El pequeño margen evita que 3.0000000001 (error de coma flotante) suba a 4.
  return (numero * factor - 1e-9).ceil() / factor;
}

TablaDeIntervalos construirIntervalosDeClase(List<double> valores) {
  final n = valores.length;
  final minimo = valores.reduce(min);
  final maximo = valores.reduce(max);
  final rango = maximo - minimo;
  final decimales = contarDecimales(valores);

  // Paso 1: cantidad de intervalos.
  final kExacto = sturgesExacto(n);
  var kSturges = kExacto.round();
  if (kSturges < 1) {
    kSturges = 1;
  }

  // Paso 2: amplitud. Si todos los datos son iguales, un intervalo de ancho 1.
  final amplitudExacta = rango / kSturges;
  var amplitud = redondearHaciaArriba(amplitudExacta, decimales);
  if (amplitud <= 0) {
    amplitud = 1 / pow(10, decimales);
  }

  // Paso 2b: con la amplitud redondeada, ¿cuántos intervalos hacen falta
  // para llegar al máximo? Así no quedan intervalos vacíos al final.
  var k = (rango / amplitud - 1e-9).ceil();
  if (k < 1) {
    k = 1;
  }
  if (k > kSturges) {
    k = kSturges;
  }

  // Paso 3: contar cuántos datos caen en cada intervalo.
  final frecuencias = List<int>.filled(k, 0);
  for (final valor in valores) {
    var indice = ((valor - minimo) / amplitud + 1e-9).floor();
    if (indice >= k) {
      indice = k - 1; // el máximo va en el último intervalo (cerrado)
    }
    frecuencias[indice]++;
  }

  final intervalos = <IntervaloDeClase>[];
  for (var i = 0; i < k; i++) {
    final desde = _redondear(minimo + i * amplitud, decimales);
    final hasta = _redondear(desde + amplitud, decimales);
    intervalos.add(IntervaloDeClase(desde, hasta, frecuencias[i]));
  }

  return TablaDeIntervalos(
    n: n,
    minimo: minimo,
    maximo: maximo,
    rango: rango,
    kExacto: kExacto,
    kSturges: kSturges,
    k: k,
    amplitudExacta: amplitudExacta,
    amplitud: amplitud,
    decimales: decimales,
    intervalos: intervalos,
  );
}

/// Quita el "ruido" de la coma flotante: 17.000000000001 -> 17.
double _redondear(double numero, int decimales) {
  final factor = pow(10, decimales).toDouble();
  return (numero * factor).round() / factor;
}

// --- Medidas para datos agrupados ---

/// Media agrupada: x̄ = Σ xi·fi / n
double mediaAgrupada(TablaDeIntervalos tabla) {
  var suma = 0.0;
  for (final intervalo in tabla.intervalos) {
    suma += intervalo.marca * intervalo.frecuencia;
  }
  return suma / tabla.n;
}

/// Varianza agrupada (muestral): s² = Σ fi·(xi - x̄)² / (n - 1)
double varianzaAgrupada(TablaDeIntervalos tabla) {
  final media = mediaAgrupada(tabla);
  var suma = 0.0;

  for (final intervalo in tabla.intervalos) {
    final diferencia = intervalo.marca - media;
    suma += intervalo.frecuencia * diferencia * diferencia;
  }
  return suma / (tabla.n - 1);
}

/// Índice del intervalo donde la frecuencia acumulada alcanza [posicion].
/// Se usa para la mediana (n/2) y para cuartiles agrupados.
int indiceDeClasePorPosicion(TablaDeIntervalos tabla, double posicion) {
  var acumulada = 0;

  for (var i = 0; i < tabla.intervalos.length; i++) {
    acumulada += tabla.intervalos[i].frecuencia;
    if (acumulada >= posicion) {
      return i;
    }
  }
  return tabla.intervalos.length - 1;
}

/// Frecuencia acumulada ANTES del intervalo [indice] (Fi-1).
int acumuladaAnterior(TablaDeIntervalos tabla, int indice) {
  var acumulada = 0;
  for (var i = 0; i < indice; i++) {
    acumulada += tabla.intervalos[i].frecuencia;
  }
  return acumulada;
}

/// Mediana agrupada: Me = Li + A · (n/2 - Fi-1) / fi
double medianaAgrupada(TablaDeIntervalos tabla) {
  final mitad = tabla.n / 2;
  final i = indiceDeClasePorPosicion(tabla, mitad);
  final clase = tabla.intervalos[i];

  return clase.limiteInferior +
      tabla.amplitud * (mitad - acumuladaAnterior(tabla, i)) / clase.frecuencia;
}

/// Índice de la clase modal (la de mayor frecuencia; si empatan, la primera).
int indiceDeClaseModal(TablaDeIntervalos tabla) {
  var mejor = 0;
  for (var i = 1; i < tabla.intervalos.length; i++) {
    if (tabla.intervalos[i].frecuencia > tabla.intervalos[mejor].frecuencia) {
      mejor = i;
    }
  }
  return mejor;
}

/// Moda agrupada: Mo = Li + A · d1 / (d1 + d2)
///   d1 = fi - f(anterior),  d2 = fi - f(siguiente)
double modaAgrupada(TablaDeIntervalos tabla) {
  final i = indiceDeClaseModal(tabla);
  final clase = tabla.intervalos[i];
  final d1 = clase.frecuencia - _frecuenciaEn(tabla, i - 1);
  final d2 = clase.frecuencia - _frecuenciaEn(tabla, i + 1);

  if (d1 + d2 == 0) {
    return clase.marca;
  }
  return clase.limiteInferior + tabla.amplitud * d1 / (d1 + d2);
}

/// La frecuencia del intervalo [indice], o 0 si está fuera de la tabla.
int _frecuenciaEn(TablaDeIntervalos tabla, int indice) {
  if (indice < 0 || indice >= tabla.intervalos.length) {
    return 0;
  }
  return tabla.intervalos[indice].frecuencia;
}
