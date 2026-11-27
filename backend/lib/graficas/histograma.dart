// Prepara los datos de un histograma: divide los valores en intervalos
// y cuenta cuántos caen en cada uno. La interfaz solo dibuja las barras.

import 'dart:math';

class IntervaloHistograma {
  final double desde;
  final double hasta;
  final int cantidad;

  IntervaloHistograma(this.desde, this.hasta, this.cantidad);
}

/// Cantidad de intervalos con la regla de Sturges: k = 1 + log2(n)
int cantidadDeIntervalos(int n) {
  if (n <= 1) {
    return 1;
  }
  return (1 + log(n) / ln2).ceil();
}

List<IntervaloHistograma> calcularIntervalos(List<double> valores) {
  if (valores.isEmpty) {
    return [];
  }

  final minimo = valores.reduce(min);
  final maximo = valores.reduce(max);
  final k = cantidadDeIntervalos(valores.length);

  // Si todos los valores son iguales, un solo intervalo.
  if (minimo == maximo) {
    return [IntervaloHistograma(minimo, maximo, valores.length)];
  }

  final ancho = (maximo - minimo) / k;
  final conteos = List<int>.filled(k, 0);

  for (final valor in valores) {
    var indice = ((valor - minimo) / ancho).floor();

    // El valor máximo cae justo en el borde: lo metemos en el último intervalo.
    if (indice >= k) {
      indice = k - 1;
    }
    conteos[indice]++;
  }

  final intervalos = <IntervaloHistograma>[];
  for (var i = 0; i < k; i++) {
    final desde = minimo + i * ancho;
    intervalos.add(IntervaloHistograma(desde, desde + ancho, conteos[i]));
  }
  return intervalos;
}
