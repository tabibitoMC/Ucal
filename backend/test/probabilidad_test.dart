// Calculadoras de probabilidad y conteo. Valores esperados de scipy.stats
// (binom, poisson, norm) y de math.perm / math.comb de Python.

import 'package:backend/backend.dart';
import 'package:test/test.dart';

/// El valor de la tabla "Resultado" como número.
double probabilidadDe(Resultado resultado) {
  return double.parse(resultado.tablas[0].filas[0][1]);
}

void main() {
  group('Binomial', () {
    test('P(X = k) exacta', () {
      expect(probabilidadBinomial(2, 10, 0.05), closeTo(0.0746347985, 1e-9));
    });

    test('P(X = 2), P(X ≤ 3), P(X ≥ 4) y entre', () {
      expect(probabilidadDe(calcularBinomial(10, 0.05, const Consulta(TipoConsulta.igual, 2))), 0.0746);
      expect(probabilidadDe(calcularBinomial(20, 0.3, const Consulta(TipoConsulta.menorOIgual, 3))), 0.1071);
      expect(probabilidadDe(calcularBinomial(20, 0.3, const Consulta(TipoConsulta.mayorOIgual, 4))), 0.8929);
      // n grande: no se desborda gracias a los logaritmos.
      expect(probabilidadDe(calcularBinomial(500, 0.01, const Consulta(TipoConsulta.entre, 2, 5))), 0.5762);
    });

    test('media, gráfica resaltada y tabla de la distribución', () {
      final resultado = calcularBinomial(10, 0.05, const Consulta(TipoConsulta.menorOIgual, 1));
      expect(resultado.tablas[1].filas[0][1], '0.500'); // μ = n·p
      final grafica = resultado.grafica!;
      expect(grafica.resaltadas.sublist(0, 3), [true, true, false]);
      expect(resultado.tablas[2].filas.last[2], '1.0000'); // la acumulada llega a 1
    });

    test('errores claros', () {
      expect(calcularBinomial(10, 1.5, const Consulta(TipoConsulta.igual, 2)).advertencias, isNotEmpty);
      expect(calcularBinomial(10, 0.5, const Consulta(TipoConsulta.igual, 11)).advertencias.first,
          contains('no puede pasar de 10'));
      expect(calcularBinomial(10, 0.5, const Consulta(TipoConsulta.igual, 2.5)).advertencias.first,
          contains('enteros'));
    });
  });

  group('Poisson', () {
    test('P(X = 3), P(X ≥ 5) y P(X ≤ 10)', () {
      expect(probabilidadPoisson(3, 2.5), closeTo(0.2137630172, 1e-9));
      expect(probabilidadDe(calcularPoisson(2.5, const Consulta(TipoConsulta.mayorOIgual, 5))), 0.1088);
      expect(probabilidadDe(calcularPoisson(7, const Consulta(TipoConsulta.menorOIgual, 10))), 0.9015);
    });

    test('el paso del complemento aparece en "X ≥ a"', () {
      final resultado = calcularPoisson(2.5, const Consulta(TipoConsulta.mayorOIgual, 5));
      expect(resultado.pasos.any((paso) => paso.titulo == 'Complemento'), isTrue);
    });
  });

  group('Normal', () {
    test('menor, mayor y entre', () {
      expect(probabilidadDe(calcularNormal(70, 8, const Consulta(TipoConsulta.menorOIgual, 80))), 0.8944);
      expect(probabilidadDe(calcularNormal(70, 8, const Consulta(TipoConsulta.mayorOIgual, 85))), 0.0304);
      expect(probabilidadDe(calcularNormal(70, 8, const Consulta(TipoConsulta.entre, 60, 75))), 0.6284);
    });

    test('P(X = a) en una continua avisa que es 0', () {
      final resultado = calcularNormal(70, 8, const Consulta(TipoConsulta.igual, 70));
      expect(resultado.advertencias.first, contains('siempre es 0'));
    });

    test('la curva marca la zona pedida', () {
      final grafica = calcularNormal(0, 1, const Consulta(TipoConsulta.menorOIgual, 0)).grafica!;
      expect(grafica.curvaContinua, isTrue);
      expect(grafica.resaltadas.first, isTrue);
      expect(grafica.resaltadas.last, isFalse);
    });
  });

  group('Conteo', () {
    test('permutación, combinación y con repetición', () {
      expect(permutaciones(10, 3), BigInt.from(720));
      expect(combinaciones(10, 3), BigInt.from(120));
      expect(combinaciones(52, 5), BigInt.from(2598960));
      expect(calcularConteo(TipoConteo.permutacionConRepeticion, 10, 3).tablas[0].filas[0][1], '1 000');
      expect(calcularConteo(TipoConteo.combinacionConRepeticion, 10, 3).tablas[0].filas[0][1], '220');
      expect(calcularConteo(TipoConteo.permutacionCircular, 6, 0).tablas[0].filas[0][1], '120');
    });

    test('factoriales grandes sin desbordar', () {
      expect(factorial(25).toString(), '15511210043330985984000000');
    });

    test('r mayor que n sin repetición da error', () {
      expect(calcularConteo(TipoConteo.combinacion, 3, 5).advertencias, isNotEmpty);
    });
  });
}
