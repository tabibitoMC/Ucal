// Los datos que necesita la interfaz para dibujar una gráfica.
//
// El backend ya deja todo calculado (conteos, cuartiles, recta de regresión,
// puntos de normalidad...). La interfaz solo dibuja: no hace cuentas.

enum TipoGrafica {
  ninguna,
  barras,             // frecuencia de cada categoría
  barrasComparativas, // media de una variable por grupo
  barrasAgrupadas,    // dos variables categóricas cruzadas
  circular,           // pastel
  anillo,             // pastel con hueco
  lineas,             // polígono de frecuencias
  histograma,         // distribución de una variable numérica
  caja,               // diagrama de caja (boxplot)
  dispersion,         // puntos (x, y), opcionalmente por grupos
  qqNormal,           // gráfico Q-Q de normalidad
  ppNormal,           // gráfico P-P de normalidad
  distribucion,       // probabilidades de una distribución, con la zona pedida resaltada
  barras3d,           // recuentos de dos categóricas como barras en 3D (girable)
  dispersion3d,       // puntos (x, y, z) de tres variables numéricas en 3D (girable)
}

/// Una serie de valores con nombre. En barras agrupadas, cada serie es un
/// color (ej: "Hombre", "Mujer") con un valor por categoría del eje X.
class SerieGrafica {
  final String nombre;
  final List<double> valores;

  SerieGrafica(this.nombre, this.valores);
}

/// Los cinco números de un diagrama de caja, más los valores atípicos.
class ResumenCaja {
  final String etiqueta;
  final double bigoteInferior;
  final double q1;
  final double mediana;
  final double q3;
  final double bigoteSuperior;
  final List<double> atipicos;

  ResumenCaja({
    required this.etiqueta,
    required this.bigoteInferior,
    required this.q1,
    required this.mediana,
    required this.q3,
    required this.bigoteSuperior,
    required this.atipicos,
  });
}

/// Una recta y = intercepto + pendiente · x (regresión o línea de referencia).
class Recta {
  final double intercepto;
  final double pendiente;

  Recta({required this.intercepto, required this.pendiente});

  double evaluar(double x) {
    return intercepto + pendiente * x;
  }
}

class DatosGrafica {
  final TipoGrafica tipo;
  final String titulo;
  final String tituloEjeX;
  final String tituloEjeY;

  /// Solo en gráficas 3D: el nombre del eje de profundidad.
  final String tituloEjeZ;

  /// Histograma: los valores crudos (los intervalos se calculan al dibujar).
  final List<double> valores;
  final bool mostrarCurvaNormal;

  /// Barras, circular y líneas: una etiqueta y un valor por categoría.
  final List<String> etiquetas;
  final List<double> alturas;

  /// Barras: si es true, se dibujan pegadas y de un solo color, como un
  /// histograma (se usa para la tabla por intervalos).
  final bool barrasJuntas;

  /// Distribución: qué barras (o qué tramo de la curva) pinta de color fuerte,
  /// porque forman la probabilidad que se pidió. Va en paralelo a [alturas].
  final List<bool> resaltadas;

  /// Distribución: true = curva continua (normal), false = barras (binomial, Poisson).
  final bool curvaContinua;

  /// Barras agrupadas: una serie por color (las etiquetas van en el eje X).
  final List<SerieGrafica> series;

  /// Dispersión, Q-Q y P-P: pares (x, y).
  final List<double> valoresX;
  final List<double> valoresY;

  /// Dispersión 3D: la tercera coordenada de cada punto (en paralelo a X e Y).
  final List<double> valoresZ;

  /// Dispersión por grupos: el grupo de cada punto (misma longitud que valoresX).
  final List<String> gruposDePuntos;

  /// Recta a dibujar encima de los puntos (regresión o referencia y = x).
  final Recta? recta;

  /// Diagrama de caja: una caja por grupo.
  final List<ResumenCaja> cajas;

  DatosGrafica({
    required this.tipo,
    required this.titulo,
    this.tituloEjeX = '',
    this.tituloEjeY = '',
    this.tituloEjeZ = '',
    this.valores = const [],
    this.mostrarCurvaNormal = false,
    this.etiquetas = const [],
    this.alturas = const [],
    this.barrasJuntas = false,
    this.resaltadas = const [],
    this.curvaContinua = false,
    this.series = const [],
    this.valoresX = const [],
    this.valoresY = const [],
    this.valoresZ = const [],
    this.gruposDePuntos = const [],
    this.recta,
    this.cajas = const [],
  });
}
