// La pregunta que se le hace a una distribución: P(X = a), P(X ≤ a),
// P(X ≥ a) o P(a ≤ X ≤ b). La comparten la binomial, la Poisson y la normal.

enum TipoConsulta { igual, menorOIgual, mayorOIgual, entre }

class Consulta {
  final TipoConsulta tipo;
  final double a;

  /// Solo se usa en [TipoConsulta.entre].
  final double b;

  const Consulta(this.tipo, this.a, [this.b = 0]);

  /// La consulta escrita como en el cuaderno, ej: "P(X ≤ 3)".
  String texto(String Function(double) formato) {
    final a = formato(this.a);
    switch (tipo) {
      case TipoConsulta.igual:
        return 'P(X = $a)';
      case TipoConsulta.menorOIgual:
        return 'P(X ≤ $a)';
      case TipoConsulta.mayorOIgual:
        return 'P(X ≥ $a)';
      case TipoConsulta.entre:
        return 'P($a ≤ X ≤ ${formato(b)})';
    }
  }

  /// ¿El valor [x] cae dentro de lo que se pregunta? (para resaltar la gráfica)
  bool incluye(double x) {
    switch (tipo) {
      case TipoConsulta.igual:
        return x == a;
      case TipoConsulta.menorOIgual:
        return x <= a;
      case TipoConsulta.mayorOIgual:
        return x >= a;
      case TipoConsulta.entre:
        return x >= a && x <= b;
    }
  }
}
