// Prepara los datos de un histograma: divide los valores en intervalos
// y cuenta cuántos caen en cada uno. La interfaz solo dibuja las barras.

import 'dart:math';

import '../distribuciones/distribuciones.dart';
import '../estadistica/calculos_basicos.dart';

/// Un punto (x, y) de una curva.
class PuntoCurva {
  final double x;
  final double y;

  PuntoCurva(this.x, this.y);
}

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

/// La curva normal que se dibuja encima del histograma (como en SPSS).
///
/// La campana normal mide "probabilidad por unidad". Para que tenga la misma
/// escala que las barras (que cuentan casos), se multiplica por
/// n × ancho del intervalo.
List<PuntoCurva> curvaNormalParaHistograma(List<double> valores) {
  if (valores.length < 3) {
    return [];
  }

  final media = calcularMedia(valores);
  final desviacion = calcularDesviacion(valores);
  if (desviacion == 0) {
    return [];
  }

  final intervalos = calcularIntervalos(valores);
  final anchoIntervalo = intervalos.first.hasta - intervalos.first.desde;
  final escala = valores.length * anchoIntervalo;

  // La curva va un poco más allá de los datos (± 3 desviaciones o el rango).
  final desde = min(intervalos.first.desde, media - 3 * desviacion);
  final hasta = max(intervalos.last.hasta, media + 3 * desviacion);

  const cantidadDePuntos = 80;
  final paso = (hasta - desde) / cantidadDePuntos;

  final puntos = <PuntoCurva>[];
  for (var i = 0; i <= cantidadDePuntos; i++) {
    final x = desde + i * paso;
    final y = densidadNormal(x, media, desviacion) * escala;
    puntos.add(PuntoCurva(x, y));
  }
  return puntos;
}
